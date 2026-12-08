from decimal import Decimal, InvalidOperation
from flask import abort, flash, redirect, render_template, request, session, url_for
from app.db import query_all, query_one, execute, call_proc, DatabaseError
from app.routing import add_route

ASSIGN = """
SELECT
    s.*,
    a.StartDate,
    a.EndDate,
    p.ClientID,
    r.FreelancerID,
    p.PostedDate,
    p.ProjectStatus,
    r.ProposedAmount,
    r.EstimatedDays,
    f.Country AS FreelancerCountry,
    dbo.fn_ProposalCount(p.ProjectID) AS ProposalCount
FROM vw_AssignmentPaymentSummary s
JOIN Assignment a
    ON a.AssignmentID = s.AssignmentID
JOIN Proposal r
    ON r.ProposalID = a.ProposalID
JOIN Project p
    ON p.ProjectID = r.ProjectID
JOIN Freelancer f
    ON f.FreelancerID = r.FreelancerID
"""
PAY = """
SELECT pay.*, p.Title AS ProjectTitle,
       p.ClientID, r.FreelancerID
FROM Payment pay
JOIN Assignment a ON a.AssignmentID = pay.AssignmentID
JOIN Proposal r ON r.ProposalID = a.ProposalID
JOIN Project p ON p.ProjectID = r.ProjectID
"""


def scope():
    role = session["role"]
    key = "client_id" if role == "Client" else "freelancer_id"
    if not session.get(key):
        abort(403)
    return ("p.ClientID" if role == "Client" else "r.FreelancerID", session[key])


def assignments():
    col, uid = scope()
    return query_all(
        ASSIGN + " WHERE " + col + "=? ORDER BY a.AssignmentID DESC", (uid,)
    )


def payments():
    col, uid = scope()
    return query_all(PAY + " WHERE " + col + "=? ORDER BY pay.PaymentID DESC", (uid,))


def owned_assignment(aid):
    col, uid = scope()
    row = query_one(ASSIGN + " WHERE a.AssignmentID=? AND " + col + "=?", (aid, uid))
    if not row:
        abort(404)
    return row


def projects():
    return query_all(
        """
        SELECT
            p.*,
            s.ServiceName,
            dbo.fn_ProposalCount(p.ProjectID) AS ProposalCount,

            (SELECT COUNT(*)
             FROM Proposal r
             WHERE r.ProjectID = p.ProjectID
               AND r.ProposalStatus = 'Pending'
            ) AS PendingCount,

            (SELECT TOP 1 a.AssignmentID
             FROM Assignment a
             JOIN Proposal r
                 ON r.ProposalID = a.ProposalID
             WHERE r.ProjectID = p.ProjectID
             ORDER BY a.AssignmentID DESC
            ) AS AssignmentID

        FROM Project p
        JOIN AIService s
            ON s.ServiceID = p.ServiceID

        WHERE p.ClientID = ?
        ORDER BY p.ProjectID DESC
    """,
        (scope()[1],),
    )


def freelancer_assignments():
    return render_template("freelancer_assignments.html", rows=assignments())


def freelancer_payments():
    return render_template("freelancer_payments.html", rows=payments())


def complaints():
    col, uid = scope()
    rows = query_all(
        """
        SELECT a.AssignmentID, p.Title AS ProjectTitle
        FROM Assignment a
        JOIN Proposal r ON r.ProposalID = a.ProposalID
        JOIN Project p ON p.ProjectID = r.ProjectID
        WHERE """
        + col
        + """ = ?
        ORDER BY a.AssignmentID DESC
    """,
        (uid,),
    )

    if request.method == "POST":
        try:
            assignment_id = int(request.form.get("assignment_id", ""))
            owned_assignment(assignment_id)

            desc = request.form.get("description", "").strip()
            if not 1 <= len(desc) <= 1000:
                raise ValueError("Enter a complaint of 1 to 1000 characters.")

            execute(
                "DECLARE @id INT; EXEC sp_RaiseComplaint "
                "@AssignmentID=?, @RaisedByRole=?, "
                "@Description=?, @NewComplaintID=@id OUTPUT;",
                (assignment_id, session["role"], desc),
            )
            flash("Complaint submitted successfully.", "success")

        except (DatabaseError, ValueError, InvalidOperation) as e:
            flash(str(e) or "Invalid complaint details.", "error")

        return redirect(
            url_for(
                "client_complaints"
                if session["role"] == "Client"
                else "freelancer_complaints"
            )
        )

    template = (
        "client_complaints.html"
        if session["role"] == "Client"
        else "freelancer_complaints.html"
    )
    return render_template(template, rows=rows)


def client_payments():
    rows = payments()
    aa = assignments()

    return render_template(
        "client_payments.html",
        rows=rows,
        paid=sum(r["TotalPaid"] for r in aa),
        outstanding=sum(
            r["OutstandingAmount"] for r in aa if r["AssignmentStatus"] == "Active"
        ),
    )


def client_dashboard():
    rows = projects()
    aa = assignments()

    latest_proposals = query_all(
        """
        SELECT TOP 5
            r.ProposalID,
            r.ProjectID,
            r.ProposedAmount,
            r.EstimatedDays,
            r.ProposalStatus,
            p.Title AS ProjectTitle,
            f.FirstName + ' ' + f.LastName AS FreelancerName
        FROM Proposal r
        JOIN Project p ON p.ProjectID = r.ProjectID
        JOIN Freelancer f ON f.FreelancerID = r.FreelancerID
        WHERE p.ClientID = ?
          AND r.ProposalStatus = 'Pending'
          AND p.ProjectStatus = 'Open'
        ORDER BY r.SubmittedDate DESC, r.ProposalID DESC
    """,
        (scope()[1],),
    )

    return render_template(
        "client_dashboard.html",
        rows=rows,
        count=len(rows),
        pending=sum(r["PendingCount"] for r in rows if r["ProjectStatus"] == "Open"),
        paid=sum(r["TotalPaid"] for r in aa),
        outstanding=sum(
            r["OutstandingAmount"] for r in aa if r["AssignmentStatus"] == "Active"
        ),
        latest_proposals=latest_proposals,
    )


def client_my_projects():
    return render_template("client_my_projects.html", rows=projects())


def client_project_proposals(project_id=None):
    if project_id is None:
        return redirect(url_for("client_my_projects"))
    project = query_one(
        "SELECT * FROM Project WHERE ProjectID=? AND ClientID=?",
        (project_id, scope()[1]),
    )
    if not project:
        abort(404)
    rows = query_all(
        """SELECT r.*, f.FirstName+' '+f.LastName AS FreelancerName
    FROM Proposal r JOIN Freelancer f ON f.FreelancerID=r.FreelancerID
    WHERE r.ProjectID=? ORDER BY r.ProposalID DESC""",
        (project_id,),
    )
    return render_template("client_project_proposals.html", project=project, rows=rows)


def accept(proposal_id):
    row = query_one(
        "SELECT r.ProjectID FROM Proposal r JOIN Project p ON p.ProjectID=r.ProjectID WHERE r.ProposalID=? AND p.ClientID=?",
        (proposal_id, scope()[1]),
    )
    if not row:
        abort(404)
    try:
        result = query_one(
            "DECLARE @id INT; EXEC sp_AcceptProposal @ProposalID=?, @NewAssignmentID=@id OUTPUT; SELECT @id AS ID;",
            (proposal_id,),
        )
        flash("Proposal accepted.", "success")
        return redirect(url_for("assignment_tracking", assignment_id=result["ID"]))
    except DatabaseError as e:
        flash(str(e), "error")
    return redirect(url_for("client_project_proposals", project_id=row["ProjectID"]))


def cancel(project_id):
    if not query_one(
        "SELECT ProjectID FROM Project WHERE ProjectID=? AND ClientID=?",
        (project_id, scope()[1]),
    ):
        abort(404)
    try:
        execute(
            """SET XACT_ABORT ON; BEGIN TRANSACTION;
        UPDATE Project SET ProjectStatus='Cancelled' WHERE ProjectID=? AND ClientID=? AND ProjectStatus='Open';
        IF @@ROWCOUNT=0 THROW 50060, 'Only open projects can be cancelled.', 1;
        UPDATE Proposal SET ProposalStatus='Rejected' WHERE ProjectID=? AND ProposalStatus='Pending';
        COMMIT TRANSACTION;""",
            (project_id, scope()[1], project_id),
        )
        flash("Project cancelled.", "success")
    except DatabaseError as e:
        flash(str(e), "error")
    return redirect(url_for("client_my_projects"))


def tracking(assignment_id=None):
    if assignment_id is None:
        rows = assignments()
        return render_template(
            "assignment_tracking.html", row=None, rows=rows, payments=[]
        )
    row = owned_assignment(assignment_id)
    if request.method == "POST":
        try:
            action = request.form.get("form_name")
            if action == "record_payment":
                if session["role"] != "Client":
                    abort(403)
                amount = Decimal(request.form.get("amount", ""))
                method = request.form.get("payment_method", "")
                ref = request.form.get("transaction_ref", "").strip() or None
                if (
                    not amount.is_finite()
                    or amount <= 0
                    or amount > Decimal("99999999.99")
                    or amount != amount.quantize(Decimal(".01"))
                ):
                    raise ValueError(
                        "Enter a positive amount with at most two decimal places."
                    )
                if method not in ("Credit Card", "Bank Transfer", "Online Wallet") or (
                    ref and len(ref) > 50
                ):
                    raise ValueError("Invalid payment method or reference.")
                execute(
                    "DECLARE @id INT; EXEC sp_RecordPayment @AssignmentID=?, @Amount=?, @PaymentMethod=?, @TransactionRef=?, @NewPaymentID=@id OUTPUT;",
                    (assignment_id, amount, method, ref),
                )
                flash("Demo payment recorded.", "success")
            elif action == "raise_complaint":
                desc = request.form.get("description", "").strip()
                if not 1 <= len(desc) <= 1000:
                    raise ValueError("Enter a complaint of 1 to 1000 characters.")
                execute(
                    "DECLARE @id INT; EXEC sp_RaiseComplaint @AssignmentID=?, @RaisedByRole=?, @Description=?, @NewComplaintID=@id OUTPUT;",
                    (assignment_id, session["role"], desc),
                )
                flash("Complaint submitted.", "success")
            else:
                abort(400)
        except (DatabaseError, ValueError, InvalidOperation) as e:
            flash(str(e) or "Invalid amount.", "error")
        return redirect(url_for("assignment_tracking", assignment_id=assignment_id))
    return render_template(
        "assignment_tracking.html",
        row=row,
        rows=[],
        payments=query_all(
            PAY + " WHERE a.AssignmentID=? ORDER BY pay.PaymentID DESC",
            (assignment_id,),
        ),
    )


def complete(assignment_id):
    owned_assignment(assignment_id)
    try:
        call_proc("sp_CompleteAssignment", {"AssignmentID": assignment_id})
        flash("Assignment completed.", "success")
    except DatabaseError as e:
        flash(str(e), "error")
    return redirect(url_for("assignment_tracking", assignment_id=assignment_id))


def admin_payments():
    rows = query_all("""
        SELECT
            pay.*,
            p.Title AS ProjectTitle,
            s.ClientName,
            s.FreelancerName
        FROM Payment pay
        JOIN Assignment a
            ON a.AssignmentID = pay.AssignmentID
        JOIN Proposal r
            ON r.ProposalID = a.ProposalID
        JOIN Project p
            ON p.ProjectID = r.ProjectID
        JOIN vw_AssignmentPaymentSummary s
            ON s.AssignmentID = a.AssignmentID
        ORDER BY pay.PaymentID DESC
    """)

    return render_template("admin_payments.html", rows=rows)


def update_payment(payment_id):
    status = request.form.get("status", "")
    if status not in ("Pending", "Paid", "Failed", "Refunded"):
        abort(400)
    try:
        call_proc(
            "sp_UpdatePaymentStatus", {"PaymentID": payment_id, "PaymentStatus": status}
        )
        flash("Payment status updated.", "success")
    except DatabaseError as e:
        flash(str(e), "error")
    return redirect(url_for("admin_payments"))


def admin_complaints():
    rows = query_all("""
        SELECT ComplaintID, RaisedByRole, Description,
               ComplaintStatus, DateRaised, AssignmentID, StaffID
        FROM Complaint
        ORDER BY ComplaintID DESC
    """)
    return render_template("admin_complaints.html", rows=rows)


def update_complaint(complaint_id):
    status = request.form.get("status", "")
    if status not in ("Open", "Under Review", "Resolved", "Closed"):
        abort(400)

    row = query_one(
        "SELECT ComplaintID FROM Complaint WHERE ComplaintID=?", (complaint_id,)
    )
    if not row:
        abort(404)

    try:
        execute(
            """
            UPDATE Complaint
            SET ComplaintStatus=?,
                DateResolved=CASE
                    WHEN ? IN ('Resolved', 'Closed') THEN CAST(GETDATE() AS DATE)
                    ELSE NULL
                END
            WHERE ComplaintID=?
        """,
            (status, status, complaint_id),
        )
        flash("Complaint status updated.", "success")
    except DatabaseError as e:
        flash(str(e), "error")

    return redirect(url_for("admin_complaints"))


def client_post_project():
    if request.method == "GET":
        return render_template("client_post_project.html")

    client_id = session.get("client_id")
    if not client_id:
        abort(403)

    title = request.form.get("title", "").strip()
    description = request.form.get("description", "").strip()
    service_id = request.form.get("service_id", "").strip()
    budget_text = request.form.get("budget", "").strip()
    deadline = request.form.get("deadline", "").strip()

    try:
        budget = Decimal(budget_text)
        service_id = int(service_id)

        if not title or len(title) > 150:
            raise ValueError("Enter a valid project title.")
        if not description or len(description) > 2000:
            raise ValueError("Enter a valid description.")
        if budget <= 0:
            raise ValueError("Budget must be greater than zero.")
        if not deadline:
            raise ValueError("Please select a deadline.")

        if not query_one(
            "SELECT ServiceID FROM AIService WHERE ServiceID = ?", (service_id,)
        ):
            raise ValueError("Please select a valid service.")

        skill_ids = request.form.getlist("req_skill_id[]")
        levels = request.form.getlist("req_min_proficiency[]")

        if len(skill_ids) != len(levels):
            raise ValueError("Please check your required skills.")

        result = query_one(
            """
            SET NOCOUNT ON;
            DECLARE @NewProjectID INT;
            EXEC dbo.sp_PostProject
                @ClientID = ?,
                @ServiceID = ?,
                @Title = ?,
                @Description = ?,
                @Budget = ?,
                @Deadline = ?,
                @NewProjectID = @NewProjectID OUTPUT;
            SELECT @NewProjectID AS ProjectID;
        """,
            (client_id, service_id, title, description, budget, deadline),
        )

        if not result or not result.get("ProjectID"):
            raise DatabaseError("Project ID was not returned.")

        project_id = result["ProjectID"]

        for skill_id, level in zip(skill_ids, levels):
            skill_id = int(skill_id)
            if level not in ("Beginner", "Intermediate", "Advanced", "Expert"):
                raise ValueError("Invalid proficiency level.")

            call_proc(
                "dbo.sp_AddProjectRequirement",
                {
                    "ProjectID": project_id,
                    "SkillID": skill_id,
                    "MinProficiency": level,
                    "Details": None,
                },
            )

        flash("Project posted successfully!", "success")
        return redirect(url_for("client_my_projects"))

    except (ValueError, InvalidOperation) as e:
        flash(str(e), "error")
    except DatabaseError as e:
        flash(str(e), "error")

    return render_template("client_post_project.html")


def register(app):
    from app.endpoints import PAGES, ACTIONS

    views = {
        "freelancer_assignments": freelancer_assignments,
        "freelancer_payments": freelancer_payments,
        "client_dashboard": client_dashboard,
        "client_my_projects": client_my_projects,
        "client_project_proposals": client_project_proposals,
        "client_payments": client_payments,
        "assignment_tracking": tracking,
        "admin_payments": admin_payments,
    }
    actions = {
        "client_accept_proposal": accept,
        "client_cancel_project": cancel,
        "assignment_complete": complete,
        "admin_update_payment": update_payment,
    }
    for name, rule, roles, idarg in PAGES:
        if name in views:
            add_route(
                app,
                name,
                rule,
                views[name],
                roles=roles,
                idarg=idarg,
                methods=(
                    ("GET", "POST")
                    if name
                    in (
                        "client_post_project",
                        "assignment_tracking",
                        "client_complaints",
                        "freelancer_complaints",
                    )
                    else ("GET",)
                ),
            )
    for name, rule, roles in ACTIONS:
        if name in actions:
            add_route(app, name, rule, actions[name], roles=roles, methods=("POST",))
