-- test E: Tests for Module E (Reviews, complaints and reports)
USE AIFreelanceDB;
GO

-- 1. View: freelancer ratings
SELECT * FROM vw_FreelancerRatings ORDER BY AverageRating DESC, ReviewCount DESC;

-- 2. View: monthly revenue (data for the dashboard chart)
SELECT * FROM vw_MonthlyRevenue ORDER BY PaymentYear DESC, PaymentMonth DESC;

-- 3. Function: average rating of freelancer 2
SELECT dbo.fn_FreelancerAverageRating(2) AS AverageRating;

-- 4. Procedure sp_AddReview: complete assignment 7 first, then review it (rolled back afterwards)
BEGIN TRANSACTION;
EXEC sp_CompleteAssignment @AssignmentID = 7;
EXEC sp_AddReview @AssignmentID = 7, @ReviewerRole = 'Client', @Rating = 5, @Comment = N'Test review';
SELECT * FROM Review WHERE AssignmentID = 7;
SELECT dbo.fn_FreelancerAverageRating(6) AS AverageRatingOfFreelancer6;
ROLLBACK TRANSACTION;

-- 5. Procedures sp_RaiseComplaint and sp_UpdateComplaintStatus (rolled back afterwards)
BEGIN TRANSACTION;
DECLARE @C INT;
EXEC sp_RaiseComplaint @AssignmentID = 9, @RaisedByRole = 'Client', @Description = N'Test complaint', @NewComplaintID = @C OUTPUT;
SELECT * FROM Complaint WHERE ComplaintID = @C;
EXEC sp_UpdateComplaintStatus @ComplaintID = @C, @StaffID = 1, @ComplaintStatus = 'Resolved';
SELECT * FROM Complaint WHERE ComplaintID = @C;
ROLLBACK TRANSACTION;
