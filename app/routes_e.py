from flask import abort, flash, redirect, render_template, request, session, url_for

from app.db import DatabaseError, query_all, query_one, run
from app.routing import add_route

VALID_COMPLAINT_STATUSES = ("Open", "Under Review", "Resolved", "Closed")


def _client_id():
    if session.get("client_id"):
        return session["client_id"]
    row = query_one("SELECT ClientID FROM Client WHERE UserID = ?", (session.get("user_id"),))
    return row["ClientID"] if row else None


def _freelancer_id():
    if session.get("freelancer_id"):
        return session["freelancer_id"]
    row = query_one("SELECT FreelancerID FROM Freelancer WHERE UserID = ?", (session.get("user_id"),))
    return row["FreelancerID"] if row else None


def _staff_id():
    if session.get("staff_id"):
        return session["staff_id"]
    row = query_one("SELECT StaffID FROM Staff WHERE UserID = ?", (session.get("user_id"),))
    return row["StaffID"] if row else None


def _client_owns_assignment(assignment_id, client_id, require_completed=False):
    if not assignment_id or not client_id:
        return False
    sql = """
        SELECT a.AssignmentID, a.AssignmentStatus
        FROM Assignment a
        JOIN Proposal pr ON pr.ProposalID = a.ProposalID
        JOIN Project p ON p.ProjectID = pr.ProjectID
        WHERE a.AssignmentID = ? AND p.ClientID = ?
    """
    row = query_one(sql, (assignment_id, client_id))
    if not row:
        return False
    if require_completed and row.get("AssignmentStatus") != "Completed":
        return False
    return True


def _freelancer_owns_assignment(assignment_id, freelancer_id, require_completed=False):
    if not assignment_id or not freelancer_id:
        return False
    sql = """
        SELECT a.AssignmentID, a.AssignmentStatus
        FROM Assignment a
        JOIN Proposal pr ON pr.ProposalID = a.ProposalID
        JOIN Project p ON p.ProjectID = pr.ProjectID
        WHERE a.AssignmentID = ? AND pr.FreelancerID = ?
    """
    row = query_one(sql, (assignment_id, freelancer_id))
    if not row:
        return False
    if require_completed and row.get("AssignmentStatus") != "Completed":
        return False
    return True


def _already_reviewed(assignment_id, reviewer_role):
    row = query_one(
        "SELECT 1 AS ExistsFlag FROM Review WHERE AssignmentID = ? AND ReviewerRole = ?",
        (assignment_id, reviewer_role),
    )
    return bool(row)


def client_reviews(**kwargs):
    cid = _client_id()
    if not cid:
        abort(403)

    if request.method == "POST":
        assignment_id = request.form.get("assignment_id", type=int)
        rating = request.form.get("rating", type=int)
        raw_comment = request.form.get("comment", "")
        comment = raw_comment.strip() or None

        if not assignment_id:
            flash("Please select a completed assignment.", "error")
        elif not _client_owns_assignment(assignment_id, cid, require_completed=False):
            abort(403)
        elif not rating or rating < 1 or rating > 5:
            flash("Rating must be between 1 and 5.", "error")
        elif comment and len(comment) > 1000:
            flash("Comment must be 1000 characters or fewer.", "error")
        elif _already_reviewed(assignment_id, "Client"):
            flash("You have already submitted a review for this assignment.", "error")
        else:
            try:
                run(
                    "EXEC sp_AddReview @AssignmentID=?, @ReviewerRole=?, @Rating=?, @Comment=?",
                    (assignment_id, "Client", rating, comment),
                )
                flash("Review submitted successfully.", "success")
                return redirect(url_for("client_reviews"))
            except DatabaseError as e:
                flash(str(e), "error")

    pending_assignments = query_all(
        """
        SELECT a.AssignmentID,
               p.Title AS ProjectTitle,
               f.FirstName + N' ' + f.LastName AS FreelancerName,
               a.AssignmentStatus
        FROM Assignment a
        JOIN Proposal pr ON pr.ProposalID = a.ProposalID
        JOIN Project p ON p.ProjectID = pr.ProjectID
        JOIN Freelancer f ON f.FreelancerID = pr.FreelancerID
        WHERE p.ClientID = ?
          AND a.AssignmentStatus = 'Completed'
          AND NOT EXISTS (
              SELECT 1 FROM Review r
              WHERE r.AssignmentID = a.AssignmentID AND r.ReviewerRole = 'Client'
          )
        """,
        (cid,),
    )
    reviews_written = query_all(
        """
        SELECT r.ReviewID, r.AssignmentID, r.Rating, r.Comment, r.ReviewDate,
               p.Title AS ProjectTitle,
               f.FirstName + N' ' + f.LastName AS FreelancerName
        FROM Review r
        JOIN Assignment a ON a.AssignmentID = r.AssignmentID
        JOIN Proposal pr ON pr.ProposalID = a.ProposalID
        JOIN Project p ON p.ProjectID = pr.ProjectID
        JOIN Freelancer f ON f.FreelancerID = pr.FreelancerID
        WHERE p.ClientID = ? AND r.ReviewerRole = 'Client'
        ORDER BY r.ReviewID DESC
        """,
        (cid,),
    )
    reviews_about_me = query_all(
        """
        SELECT r.ReviewID, r.AssignmentID, r.Rating, r.Comment, r.ReviewDate,
               p.Title AS ProjectTitle,
               f.FirstName + N' ' + f.LastName AS ReviewerName
        FROM Review r
        JOIN Assignment a ON a.AssignmentID = r.AssignmentID
        JOIN Proposal pr ON pr.ProposalID = a.ProposalID
        JOIN Project p ON p.ProjectID = pr.ProjectID
        JOIN Freelancer f ON f.FreelancerID = pr.FreelancerID
        WHERE p.ClientID = ? AND r.ReviewerRole = 'Freelancer'
        ORDER BY r.ReviewID DESC
        """,
        (cid,),
    )
    return render_template(
        "client_reviews.html",
        pending_assignments=pending_assignments,
        reviews_written=reviews_written,
        reviews_about_me=reviews_about_me,
    )


def freelancer_reviews(**kwargs):
    fid = _freelancer_id()
    if not fid:
        abort(403)

    if request.method == "POST":
        assignment_id = request.form.get("assignment_id", type=int)
        rating = request.form.get("rating", type=int)
        raw_comment = request.form.get("comment", "")
        comment = raw_comment.strip() or None

        if not assignment_id:
            flash("Please select a completed assignment.", "error")
        elif not _freelancer_owns_assignment(assignment_id, fid, require_completed=False):
            abort(403)
        elif not rating or rating < 1 or rating > 5:
            flash("Rating must be between 1 and 5.", "error")
        elif comment and len(comment) > 1000:
            flash("Comment must be 1000 characters or fewer.", "error")
        elif _already_reviewed(assignment_id, "Freelancer"):
            flash("You have already submitted a review for this assignment.", "error")
        else:
            try:
                run(
                    "EXEC sp_AddReview @AssignmentID=?, @ReviewerRole=?, @Rating=?, @Comment=?",
                    (assignment_id, "Freelancer", rating, comment),
                )
                flash("Review submitted successfully.", "success")
                return redirect(url_for("freelancer_reviews"))
            except DatabaseError as e:
                flash(str(e), "error")

    rating_summary = query_one(
        """
        SELECT FreelancerID, FreelancerName, Country, ReviewCount, AverageRating,
               dbo.fn_FreelancerAverageRating(FreelancerID) AS FnAverageRating
        FROM vw_FreelancerRatings
        WHERE FreelancerID = ?
        """,
        (fid,),
    )
    pending_assignments = query_all(
        """
        SELECT a.AssignmentID,
               p.Title AS ProjectTitle,
               c.ContactName AS ClientName,
               c.OrganizationName
        FROM Assignment a
        JOIN Proposal pr ON pr.ProposalID = a.ProposalID
        JOIN Project p ON p.ProjectID = pr.ProjectID
        JOIN Client c ON c.ClientID = p.ClientID
        WHERE pr.FreelancerID = ?
          AND a.AssignmentStatus = 'Completed'
          AND NOT EXISTS (
              SELECT 1 FROM Review r
              WHERE r.AssignmentID = a.AssignmentID AND r.ReviewerRole = 'Freelancer'
          )
        """,
        (fid,),
    )
    reviews_received = query_all(
        """
        SELECT r.ReviewID, r.Rating, r.Comment, r.ReviewDate,
               p.Title AS ProjectTitle,
               c.ContactName AS ClientName,
               c.OrganizationName
        FROM Review r
        JOIN Assignment a ON a.AssignmentID = r.AssignmentID
        JOIN Proposal pr ON pr.ProposalID = a.ProposalID
        JOIN Project p ON p.ProjectID = pr.ProjectID
        JOIN Client c ON c.ClientID = p.ClientID
        WHERE pr.FreelancerID = ? AND r.ReviewerRole = 'Client'
        ORDER BY r.ReviewID DESC
        """,
        (fid,),
    )
    return render_template(
        "freelancer_reviews.html",
        rating_summary=rating_summary,
        pending_assignments=pending_assignments,
        reviews_received=reviews_received,
    )


def client_complaints(**kwargs):
    cid = _client_id()
    if not cid:
        abort(403)

    if request.method == "POST":
        assignment_id = request.form.get("assignment_id", type=int)
        description = request.form.get("description", "").strip()

        if not assignment_id:
            flash("Please select an assignment.", "error")
        elif not _client_owns_assignment(assignment_id, cid):
            abort(403)
        elif not description or len(description) > 1000:
            flash("Description must be between 1 and 1000 characters.", "error")
        else:
            try:
                row = query_one(
                    """
                    SET NOCOUNT ON;
                    DECLARE @NewID INT;
                    EXEC sp_RaiseComplaint
                        @AssignmentID=?,
                        @RaisedByRole=?,
                        @Description=?,
                        @NewComplaintID=@NewID OUTPUT;
                    SELECT @NewID AS NewComplaintID;
                    """,
                    (assignment_id, "Client", description),
                )
                flash(f"Complaint #{row['NewComplaintID']} submitted.", "success")
                return redirect(url_for("client_complaints"))
            except DatabaseError as e:
                flash(str(e), "error")

    assignments = query_all(
        """
        SELECT a.AssignmentID, p.Title AS ProjectTitle, a.AssignmentStatus
        FROM Assignment a
        JOIN Proposal pr ON pr.ProposalID = a.ProposalID
        JOIN Project p ON p.ProjectID = pr.ProjectID
        WHERE p.ClientID = ?
        ORDER BY a.AssignmentID DESC
        """,
        (cid,),
    )
    complaints = query_all(
        """
        SELECT cp.ComplaintID, cp.AssignmentID, cp.RaisedByRole, cp.Description,
               cp.ComplaintStatus, cp.DateRaised, cp.DateResolved,
               p.Title AS ProjectTitle
        FROM Complaint cp
        JOIN Assignment a ON a.AssignmentID = cp.AssignmentID
        JOIN Proposal pr ON pr.ProposalID = a.ProposalID
        JOIN Project p ON p.ProjectID = pr.ProjectID
        WHERE p.ClientID = ?
        ORDER BY cp.ComplaintID DESC
        """,
        (cid,),
    )
    return render_template("client_complaints.html", assignments=assignments, complaints=complaints)


def freelancer_complaints(**kwargs):
    fid = _freelancer_id()
    if not fid:
        abort(403)

    if request.method == "POST":
        assignment_id = request.form.get("assignment_id", type=int)
        description = request.form.get("description", "").strip()

        if not assignment_id:
            flash("Please select an assignment.", "error")
        elif not _freelancer_owns_assignment(assignment_id, fid):
            abort(403)
        elif not description or len(description) > 1000:
            flash("Description must be between 1 and 1000 characters.", "error")
        else:
            try:
                row = query_one(
                    """
                    SET NOCOUNT ON;
                    DECLARE @NewID INT;
                    EXEC sp_RaiseComplaint
                        @AssignmentID=?,
                        @RaisedByRole=?,
                        @Description=?,
                        @NewComplaintID=@NewID OUTPUT;
                    SELECT @NewID AS NewComplaintID;
                    """,
                    (assignment_id, "Freelancer", description),
                )
                flash(f"Complaint #{row['NewComplaintID']} submitted.", "success")
                return redirect(url_for("freelancer_complaints"))
            except DatabaseError as e:
                flash(str(e), "error")

    assignments = query_all(
        """
        SELECT a.AssignmentID, p.Title AS ProjectTitle, a.AssignmentStatus
        FROM Assignment a
        JOIN Proposal pr ON pr.ProposalID = a.ProposalID
        JOIN Project p ON p.ProjectID = pr.ProjectID
        WHERE pr.FreelancerID = ?
        ORDER BY a.AssignmentID DESC
        """,
        (fid,),
    )
    complaints = query_all(
        """
        SELECT cp.ComplaintID, cp.AssignmentID, cp.RaisedByRole, cp.Description,
               cp.ComplaintStatus, cp.DateRaised, cp.DateResolved,
               p.Title AS ProjectTitle
        FROM Complaint cp
        JOIN Assignment a ON a.AssignmentID = cp.AssignmentID
        JOIN Proposal pr ON pr.ProposalID = a.ProposalID
        JOIN Project p ON p.ProjectID = pr.ProjectID
        WHERE pr.FreelancerID = ?
        ORDER BY cp.ComplaintID DESC
        """,
        (fid,),
    )
    return render_template("freelancer_complaints.html", assignments=assignments, complaints=complaints)


def admin_complaints(**kwargs):
    if request.method == "POST":
        if session.get("role") != "Admin":
            abort(403)
        sid = _staff_id()
        if not sid:
            abort(403)
        complaint_id = request.form.get("complaint_id", type=int)
        status = request.form.get("status", "").strip()
        if not complaint_id or status not in VALID_COMPLAINT_STATUSES:
            flash("Invalid complaint ID or status.", "error")
        else:
            try:
                run(
                    "EXEC sp_UpdateComplaintStatus @ComplaintID=?, @StaffID=?, @ComplaintStatus=?",
                    (complaint_id, sid, status),
                )
                flash(f"Complaint #{complaint_id} updated to {status}.", "success")
                return redirect(url_for("admin_complaints"))
            except DatabaseError as e:
                flash(str(e), "error")

    complaints = query_all(
        """
        SELECT cp.ComplaintID, cp.AssignmentID, cp.RaisedByRole, cp.Description,
               cp.ComplaintStatus, cp.DateRaised, cp.DateResolved, cp.StaffID,
               p.Title AS ProjectTitle
        FROM Complaint cp
        JOIN Assignment a ON a.AssignmentID = cp.AssignmentID
        JOIN Proposal pr ON pr.ProposalID = a.ProposalID
        JOIN Project p ON p.ProjectID = pr.ProjectID
        ORDER BY cp.ComplaintID DESC
        """
    )
    return render_template("admin_complaints.html", complaints=complaints)


def manager_reports(**kwargs):
    monthly_revenue = query_all(
        """
        SELECT PaymentYear, PaymentMonth, TotalRevenue, PaymentCount
        FROM vw_MonthlyRevenue
        ORDER BY PaymentYear DESC, PaymentMonth DESC
        """
    )
    freelancer_ratings = query_all(
        """
        SELECT FreelancerID, FreelancerName, Country, ReviewCount, AverageRating
        FROM vw_FreelancerRatings
        ORDER BY AverageRating DESC, ReviewCount DESC
        """
    )
    return render_template(
        "manager_reports.html",
        monthly_revenue=monthly_revenue,
        freelancer_ratings=freelancer_ratings,
    )

def manager_dashboard(**kwargs):
    revenue = query_one("""
        SELECT COALESCE(SUM(Amount), 0) AS Total
        FROM Payment
        WHERE PaymentStatus = 'Paid'
    """)

    active = query_one("""
        SELECT COUNT(*) AS Total
        FROM Project
        WHERE ProjectStatus IN ('Assigned', 'In Progress')
    """)

    pending = query_one("""
        SELECT COUNT(*) AS Total
        FROM Proposal
        WHERE ProposalStatus = 'Pending'
    """)

    rating = query_one("""
        SELECT AVG(CAST(Rating AS DECIMAL(10,2))) AS Average
        FROM Review
        WHERE ReviewerRole = 'Client'
    """)

    monthly = query_all("""
        SELECT TOP 6
            PaymentYear,
            PaymentMonth,
            TotalRevenue
        FROM vw_MonthlyRevenue
        ORDER BY PaymentYear DESC, PaymentMonth DESC
    """)

    monthly.reverse()

    statuses = query_all("""
        SELECT ProjectStatus, COUNT(*) AS Total
        FROM Project
        GROUP BY ProjectStatus
        ORDER BY ProjectStatus
    """)

    top = query_all("""
        SELECT TOP 5
            FreelancerName,
            AverageRating,
            ReviewCount
        FROM vw_FreelancerRatings
        WHERE ReviewCount > 0
        ORDER BY AverageRating DESC, ReviewCount DESC
    """)

    complaints = query_all("""
        SELECT TOP 5
            cp.ComplaintID,
            p.Title AS ProjectTitle,
            cp.ComplaintStatus
        FROM Complaint cp
        JOIN Assignment a
            ON a.AssignmentID = cp.AssignmentID
        JOIN Proposal pr
            ON pr.ProposalID = a.ProposalID
        JOIN Project p
            ON p.ProjectID = pr.ProjectID
        WHERE cp.ComplaintStatus IN ('Open', 'Under Review')
        ORDER BY cp.ComplaintID DESC
    """)

    return render_template(
        "manager_dashboard.html",
        total_revenue=revenue["Total"],
        active_projects=active["Total"],
        pending_proposals=pending["Total"],
        average_rating=rating["Average"] or 0,
        rev_labels=[
            f"{r['PaymentYear']}-{int(r['PaymentMonth']):02d}"
            for r in monthly
        ],
        rev_values=[
            float(r["TotalRevenue"]) for r in monthly
        ],
        status_labels=[
            r["ProjectStatus"] for r in statuses
        ],
        status_counts=[
            r["Total"] for r in statuses
        ],
        top_names=[
            r["FreelancerName"] for r in top
        ],
        top_ratings=[
            float(r["AverageRating"]) for r in top
        ],
        top_freelancers=top,
        open_complaints=complaints
    )

def register(app):
    add_route(app, "client_reviews", "/client/reviews", client_reviews, roles="Client", methods=("GET", "POST"))
    add_route(app, "freelancer_reviews", "/freelancer/reviews", freelancer_reviews, roles="Freelancer", methods=("GET", "POST"))
    add_route(app, "client_complaints", "/client/complaints", client_complaints, roles="Client", methods=("GET", "POST"))
    add_route(app, "freelancer_complaints", "/freelancer/complaints", freelancer_complaints, roles="Freelancer", methods=("GET", "POST"))
    add_route(
        app,
        "admin_complaints",
        "/admin/complaints",
        admin_complaints,
        roles="Admin,Manager",
        post_roles="Admin",
        methods=("GET", "POST"),
    )
    add_route(app, "manager_reports", "/manager/reports", manager_reports, roles="Manager,Admin", methods=("GET",))
    add_route(app, "manager_dashboard", "/manager/dashboard", manager_dashboard, roles="Manager,Admin", methods=("GET",))
