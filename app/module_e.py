from flask import flash, redirect, render_template, request, session, url_for
from app.db import DatabaseError, query_all, query_one, run
from app.routing import add_route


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


def client_reviews(**kwargs):
    cid = _client_id()
    if request.method == "POST":
        assignment_id = request.form.get("assignment_id", type=int)
        rating = request.form.get("rating", type=int)
        comment = request.form.get("comment", "").strip() or None
        if not assignment_id or not rating:
            flash("Please select a completed assignment and a star rating.", "error")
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
    if request.method == "POST":
        assignment_id = request.form.get("assignment_id", type=int)
        rating = request.form.get("rating", type=int)
        comment = request.form.get("comment", "").strip() or None
        if not assignment_id or not rating:
            flash("Please select a completed assignment and a star rating.", "error")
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
    if request.method == "POST":
        assignment_id = request.form.get("assignment_id", type=int)
        description = request.form.get("description", "").strip()
        if not assignment_id or not description:
            flash("Please select an assignment and enter a description.", "error")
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
    if request.method == "POST":
        assignment_id = request.form.get("assignment_id", type=int)
        description = request.form.get("description", "").strip()
        if not assignment_id or not description:
            flash("Please select an assignment and enter a description.", "error")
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
    sid = _staff_id()
    if request.method == "POST":
        complaint_id = request.form.get("complaint_id", type=int)
        status = request.form.get("status", "").strip()
        if not complaint_id or status not in ("Open", "Under Review", "Resolved", "Closed"):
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


def register_module_e(app):
    add_route(app, "client_reviews", "/client/reviews", client_reviews, roles="Client", methods=("GET", "POST"))
    add_route(app, "freelancer_reviews", "/freelancer/reviews", freelancer_reviews, roles="Freelancer", methods=("GET", "POST"))
    add_route(app, "client_complaints", "/client/complaints", client_complaints, roles="Client", methods=("GET", "POST"))
    add_route(app, "freelancer_complaints", "/freelancer/complaints", freelancer_complaints, roles="Freelancer", methods=("GET", "POST"))
    add_route(app, "admin_complaints", "/admin/complaints", admin_complaints, roles="Admin,Manager", methods=("GET", "POST"))
    add_route(app, "manager_reports", "/manager/reports", manager_reports, roles="Manager,Admin", methods=("GET",))
