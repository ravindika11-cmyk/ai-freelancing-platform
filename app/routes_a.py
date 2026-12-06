
# Developed with AI assistance (ChatGPT).

from decimal import Decimal, InvalidOperation
from secrets import token_urlsafe, compare_digest

from flask import (
    abort,
    render_template,
    session,
    request,
    redirect,
    url_for,
    flash
)

from app.db import (
    query_one,
    query_all,
    execute,
    DatabaseError
)

from app.routing import add_route


# ==========================================
# SECURITY HELPERS
# ==========================================

def csrf_token():

    if "csrf_a" not in session:
        session["csrf_a"] = token_urlsafe(32)

    return session["csrf_a"]


def check_csrf():

    submitted = request.form.get("csrf_token", "")
    expected = session.get("csrf_a", "")

    if not expected or not compare_digest(
        submitted.encode(),
        expected.encode()
    ):
        abort(403)


def update_session_name(name):

    session["full_name"] = name

    session["initials"] = "".join(
        word[0] for word in name.split()[:2]
    ).upper() or "U"


# ==========================================
# FREELANCER PROFILE
# ==========================================

def freelancer_profile(freelancer_id=None):

    user_id = session["user_id"]

    p = query_one(
        "SELECT * FROM Freelancer WHERE UserID = ?",
        (user_id,)
    )

    if not p:
        abort(404)

    if freelancer_id is not None:
        if freelancer_id != p["FreelancerID"]:
            abort(403)

    fid = p["FreelancerID"]

    skills = query_all(
        """
        SELECT
            s.SkillName,
            fs.ProficiencyLevel,
            fs.YearsExperience
        FROM FreelancerSkill fs
        INNER JOIN AISkill s
            ON fs.SkillID = s.SkillID
        WHERE fs.FreelancerID = ?
        ORDER BY s.SkillName
        """,
        (fid,)
    )

    services = query_all(
        """
        SELECT
            s.ServiceName,
            fs.ServiceRate,
            fs.Availability
        FROM FreelancerService fs
        INNER JOIN AIService s
            ON fs.ServiceID = s.ServiceID
        WHERE fs.FreelancerID = ?
        ORDER BY s.ServiceName
        """,
        (fid,)
    )

    rating = query_one(
        """
        SELECT *
        FROM vw_FreelancerRatings
        WHERE FreelancerID = ?
        """,
        (fid,)
    )

    reviews = query_all(
        """
        SELECT TOP 5
            r.*,
            c.ContactName,
            c.OrganizationName
        FROM Review r
        INNER JOIN Assignment a
            ON r.AssignmentID = a.AssignmentID
        INNER JOIN Proposal pr
            ON a.ProposalID = pr.ProposalID
        INNER JOIN Project pj
            ON pr.ProjectID = pj.ProjectID
        INNER JOIN Client c
            ON pj.ClientID = c.ClientID
        WHERE pr.FreelancerID = ?
            AND r.ReviewerRole = 'Client'
        ORDER BY r.ReviewDate DESC, r.ReviewID DESC
        """,
        (fid,)
    )

    return render_template(
        "freelancer_profile.html",
        p=p,
        skills=skills,
        services=services,
        rating=rating,
        reviews=reviews
    )


# ==========================================
# EDIT FREELANCER PROFILE
# ==========================================

def freelancer_edit_profile():

    user_id = session["user_id"]

    p = query_one(
        "SELECT * FROM Freelancer WHERE UserID = ?",
        (user_id,)
    )

    if not p:
        abort(404)

    if request.method == "POST":

        check_csrf()

        first_name = request.form.get(
            "first_name", ""
        ).strip()

        last_name = request.form.get(
            "last_name", ""
        ).strip()

        phone = request.form.get(
            "phone", ""
        ).strip()

        country = request.form.get(
            "country", ""
        ).strip()

        bio = request.form.get(
            "bio", ""
        ).strip()

        hourly_rate_text = request.form.get(
            "hourly_rate", ""
        ).strip()

        p.update({
            "FirstName": first_name,
            "LastName": last_name,
            "Phone": phone,
            "Country": country,
            "Bio": bio,
            "HourlyRate": hourly_rate_text
        })

        error = None

        if not first_name or not last_name:
            error = "First name and last name are required."

        elif len(first_name) > 50:
            error = "First name must not exceed 50 characters."

        elif len(last_name) > 50:
            error = "Last name must not exceed 50 characters."

        elif len(phone) > 20:
            error = "Phone number must not exceed 20 characters."

        elif not country:
            error = "Country is required."

        elif len(country) > 60:
            error = "Country must not exceed 60 characters."

        elif len(bio) > 1000:
            error = "Biography must not exceed 1000 characters."

        if error is None:

            try:

                hourly_rate = Decimal(hourly_rate_text)

                if not hourly_rate.is_finite():
                    error = "Please enter a valid hourly rate."

                elif hourly_rate <= 0:
                    error = "Hourly rate must be greater than zero."

                elif hourly_rate > Decimal("999999.99"):
                    error = "Hourly rate is too large."

                elif hourly_rate != hourly_rate.quantize(
                    Decimal("0.01")
                ):
                    error = "Use a maximum of two decimal places."

            except (InvalidOperation, ValueError):

                error = "Please enter a valid hourly rate."

        if error:

            flash(error, "error")

            return render_template(
                "freelancer_edit_profile.html",
                p=p,
                csrf_token=csrf_token()
            )

        try:

            execute(
                """
                UPDATE Freelancer
                SET
                    FirstName = ?,
                    LastName = ?,
                    Phone = ?,
                    Country = ?,
                    Bio = ?,
                    HourlyRate = ?
                WHERE UserID = ?
                """,
                (
                    first_name,
                    last_name,
                    phone or None,
                    country,
                    bio or None,
                    hourly_rate,
                    user_id
                )
            )

            update_session_name(
                first_name + " " + last_name
            )

            flash(
                "Your profile has been updated successfully.",
                "success"
            )

            return redirect(
                url_for("freelancer_profile")
            )

        except DatabaseError as e:

            flash(str(e), "error")

    return render_template(
        "freelancer_edit_profile.html",
        p=p,
        csrf_token=csrf_token()
    )


# ==========================================
# CLIENT PROFILE
# ==========================================

def client_profile():

    user_id = session["user_id"]

    p = query_one(
        "SELECT * FROM Client WHERE UserID = ?",
        (user_id,)
    )

    if not p:
        abort(404)

    if request.method == "POST":

        check_csrf()

        organization_name = request.form.get(
            "organisation_name", ""
        ).strip()

        contact_name = request.form.get(
            "contact_name", ""
        ).strip()

        phone = request.form.get(
            "phone", ""
        ).strip()

        country = request.form.get(
            "country", ""
        ).strip()

        client_type = p["ClientType"]

        if client_type != "Organization":
            organization_name = ""

        p.update({
            "OrganizationName": organization_name,
            "ContactName": contact_name,
            "Phone": phone,
            "Country": country
        })

        error = None

        if client_type == "Organization" and not organization_name:

            error = "Organisation name is required."

        elif len(organization_name) > 100:

            error = "Organisation name must not exceed 100 characters."

        elif not contact_name:

            error = "Contact person name is required."

        elif len(contact_name) > 100:

            error = "Contact name must not exceed 100 characters."

        elif len(phone) > 20:

            error = "Phone number must not exceed 20 characters."

        elif not country:

            error = "Country is required."

        elif len(country) > 60:

            error = "Country must not exceed 60 characters."

        if error:

            flash(error, "error")

            return render_template(
                "client_profile.html",
                p=p,
                csrf_token=csrf_token()
            )

        try:

            execute(
                """
                UPDATE Client
                SET
                    OrganizationName = ?,
                    ContactName = ?,
                    Phone = ?,
                    Country = ?
                WHERE UserID = ?
                """,
                (
                    organization_name or None,
                    contact_name,
                    phone or None,
                    country,
                    user_id
                )
            )

            name_row = query_one(
                "SELECT dbo.fn_GetDisplayName(?) AS Name",
                (user_id,)
            )

            display_name = (
                (name_row or {}).get("Name")
                or organization_name
                or contact_name
            )

            update_session_name(display_name)

            flash(
                "Client profile updated successfully.",
                "success"
            )

            return redirect(
                url_for("client_profile")
            )

        except DatabaseError as e:

            flash(str(e), "error")

    return render_template(
        "client_profile.html",
        p=p,
        csrf_token=csrf_token()
    )


# ==========================================
# REGISTER MODULE A ROUTES
# ==========================================


# ==========================================
# ADMIN ACCOUNTS MANAGEMENT
# Developed with AI assistance (ChatGPT).
# ==========================================

def admin_accounts():

    rows = query_all(
        """
        SELECT *
        FROM vw_UserDirectory
        ORDER BY UserID
        """
    )

    counts = {
        "Freelancer": 0,
        "Client": 0,
        "Admin": 0,
        "Manager": 0
    }

    for row in rows:
        role = row["Role"]
        if role in counts:
            counts[role] += 1

    return render_template(
        "admin_accounts.html",
        rows=rows,
        counts=counts,
        csrf_token=csrf_token()
    )


def admin_toggle_account(user_id):

    check_csrf()

    if user_id == int(session["user_id"]):
        flash("You cannot suspend your own account.", "error")
        return redirect(url_for("admin_accounts"))

    try:

        row = query_one(
            """
            UPDATE UserAccount
            SET AccountStatus =
                CASE
                    WHEN AccountStatus = 'Active'
                    THEN 'Suspended'
                    ELSE 'Active'
                END
            OUTPUT inserted.AccountStatus
            WHERE UserID = ?
              AND AccountStatus IN ('Active', 'Suspended')
            """,
            (user_id,)
        )

        if not row:
            flash(
                "Account not found or status cannot be changed.",
                "error"
            )
        else:
            flash(
                "Account status changed to "
                + row["AccountStatus"] + ".",
                "success"
            )

    except DatabaseError:
        flash("Unable to update account status.", "error")

    return redirect(url_for("admin_accounts"))

# ==========================================
# ACTIVE SESSION SECURITY
# Developed with AI assistance (ChatGPT).
# ==========================================

def verify_active_session():

    if request.endpoint in ("static", "login", "signup", "logout"):
        return

    user_id = session.get("user_id")

    if user_id is None:
        return

    try:
        account = query_one(
            """
            SELECT AccountStatus, Role
            FROM UserAccount
            WHERE UserID = ?
            """,
            (user_id,)
        )

    except DatabaseError:
        abort(500)

    if (
        not account
        or account["AccountStatus"] != "Active"
        or account["Role"] != session.get("role")
    ):
        session.clear()

        flash(
            "Your account is inactive or your access has changed. Please contact an administrator.",
            "error"
        )

        return redirect(url_for("login"))

def register(app):
    app.before_request(verify_active_session)

    add_route(
        app,
        "freelancer_profile",
        "/freelancer/profile",
        freelancer_profile,
        roles="Freelancer",
        idarg="freelancer_id"
    )

    add_route(
        app,
        "freelancer_edit_profile",
        "/freelancer/profile/edit",
        freelancer_edit_profile,
        roles="Freelancer",
        methods=("GET", "POST")
    )

    add_route(
        app,
        "client_profile",
        "/client/profile",
        client_profile,
        roles="Client",
        methods=("GET", "POST")
    )

    add_route(
        app,
        "admin_accounts",
        "/admin/accounts",
        admin_accounts,
        roles="Admin,Manager"
    )

    add_route(
        app,
        "admin_toggle_account",
        "/admin/accounts/<int:user_id>/toggle",
        admin_toggle_account,
        roles="Admin",
        methods=("POST",)
    )
