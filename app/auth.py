"""Login, sign-up, logout, and the role checks every route uses.

from app.auth import login_required, roles_required, current_user

"""

import hmac
from functools import wraps

from werkzeug.security import check_password_hash, generate_password_hash
from flask import abort, flash, redirect, render_template, request, session, url_for

from app.db import DatabaseError, call_proc, query_one, run
from app.endpoints import LANDING

try:
    import config
except ImportError:
    config = None

ROLES = ("Freelancer", "Client", "Admin", "Manager")


# ---------------------------------------------------------------- helpers for every route
def current_user():
    """The logged-in user as a dict, or None. Keys: user_id, username, role, full_name,
    freelancer_id (Freelancers only), client_id (Clients only), staff_id (Admin/Manager only).
    """
    if "user_id" not in session:
        return None
    return {
        k: session.get(k)
        for k in (
            "user_id",
            "username",
            "role",
            "full_name",
            "freelancer_id",
            "client_id",
            "staff_id",
        )
    }


def roles_required(*roles):
    """Decorator: the user must be logged in and have one of these roles, otherwise 403."""

    def decorator(view):
        @wraps(view)
        def wrapped(*args, **kwargs):
            if "user_id" not in session:
                flash("Please log in first.", "error")
                return redirect(url_for("login"))
            if roles and session.get("role") not in roles:
                abort(403)
            return view(*args, **kwargs)

        return wrapped

    return decorator


def login_required(view):
    return roles_required()(view)


def _initials(name):
    letters = [w[0] for w in (name or "").split() if w]
    return "".join(letters[:2]).upper() or "U"


def _start_session(login_row):
    """Fill the Flask session after a correct password."""
    uid = login_row["UserID"]
    role = login_row["Role"]
    name_row = query_one("SELECT dbo.fn_GetDisplayName(?) AS Name", (uid,))
    full_name = (name_row or {}).get("Name") or login_row["Username"]
    session.clear()
    session.update(
        user_id=uid,
        username=login_row["Username"],
        role=role,
        full_name=full_name,
        initials=_initials(full_name),
    )
    if role == "Freelancer":
        row = query_one("SELECT FreelancerID FROM Freelancer WHERE UserID = ?", (uid,))
        session["freelancer_id"] = row["FreelancerID"] if row else None
    elif role == "Client":
        row = query_one("SELECT ClientID FROM Client WHERE UserID = ?", (uid,))
        session["client_id"] = row["ClientID"] if row else None
    else:
        row = query_one("SELECT StaffID FROM Staff WHERE UserID = ?", (uid,))
        session["staff_id"] = row["StaffID"] if row else None


# ---------------------------------------------------------------- the routes
def home():
    if "user_id" in session:
        return redirect(url_for(LANDING[session["role"]]))
    return redirect(url_for("login"))


def login():
    if request.method == "POST":
        username = request.form.get("username", "").strip()
        password = request.form.get("password", "")
        try:
            rows = (
                call_proc("sp_GetLoginInfo", {"Username": username}) if username else []
            )
            user = rows[0] if rows else None
            if not user or not check_password_hash(user["PasswordHash"], password):
                flash("Wrong username or password.", "error")
            elif user["AccountStatus"] != "Active":
                flash(
                    "This account is %s. Please contact an administrator."
                    % user["AccountStatus"].lower(),
                    "error",
                )
            else:
                _start_session(user)
                call_proc("sp_RecordLogin", {"UserID": user["UserID"]})
                return redirect(url_for(LANDING[user["Role"]]))
        except DatabaseError as e:
            flash(str(e), "error")
    return render_template("login.html")


def signup():
    if request.method == "POST":
        f = request.form
        role = f.get("role", "Freelancer")
        first = f.get("first_name", "").strip()
        last = f.get("last_name", "").strip()
        username = f.get("username", "").strip()
        email = f.get("email", "").strip()
        password = f.get("password", "")
        country = f.get("country", "").strip()
        error = None
        if role not in ROLES:
            error = "Please choose a role."
        elif not (first and last and username and email):
            error = "Please fill in all the required fields."
        elif len(password) < 8:
            error = "The password must have at least 8 characters."
        elif role in ("Admin", "Manager"):
            code = getattr(config, "STAFF_CODE", "") or ""
            if not code or not hmac.compare_digest(
                f.get("staff_code", "").encode(), code.encode()
            ):
                error = "The staff code is not correct."
        elif (
            role == "Client"
            and f.get("client_type") == "Organization"
            and not f.get("organisation_name", "").strip()
        ):
            error = "Please enter the organisation name."
        if error:
            flash(error, "error")
            return render_template("signup.html")

        # What goes into the procedure depends on the role (see sp_RegisterUser in 04A)
        args = {
            "Username": username,
            "Email": email,
            "PasswordHash": generate_password_hash(password, method="pbkdf2:sha256"),
            "Role": role,
            "FirstName": first,
            "LastName": last,
            "Country": country,
        }
        if role == "Client":
            args["FirstName"] = first + " " + last  # a client has one contact name
            args["LastName"] = None
            args["ClientType"] = f.get("client_type", "Individual")
            args["OrganizationName"] = f.get("organisation_name", "").strip() or None
        elif role in ("Admin", "Manager"):
            args["FirstName"] = first + " " + last  # staff have one full name
            args["LastName"] = None
            args["Country"] = None
        try:
            sql = (
                "SET NOCOUNT ON; DECLARE @NewID INT; EXEC sp_RegisterUser "
                + ", ".join("@%s=?" % k for k in args)
                + ", @NewUserID=@NewID OUTPUT; SELECT @NewID AS NewUserID;"
            )
            run(sql, tuple(args.values()))
            flash("Account created. You can log in now.", "success")
            return redirect(url_for("login"))
        except DatabaseError as e:
            msg = str(e)
            if "duplicate key value" in msg:
                msg = (
                    "That username is already taken."
                    if username.lower() in msg.lower()
                    else "That email address is already registered."
                )
            flash(msg, "error")
    return render_template("signup.html")


def logout():
    session.clear()
    return redirect(url_for("login"))
