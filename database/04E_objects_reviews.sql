-- 04E: Views, functions, procedures and trigger for Module E (run after all 03 files). Owner: Yeshika. 



-- 04E: Views, functions, procedures and triggers for Module E (Reviews, complaints and reports). Owner: Yeshika.
USE AIFreelanceDB;
GO

-- FUNCTION
-- Average of the ratings that clients gave a freelancer (NULL when there are no reviews yet).
CREATE OR ALTER FUNCTION fn_FreelancerAverageRating (@FreelancerID INT)
RETURNS DECIMAL(3,2)
AS
BEGIN
    DECLARE @Average DECIMAL(3,2);

    SELECT @Average = AVG(CAST(r.Rating AS DECIMAL(5,2)))
    FROM Review r
    JOIN Assignment a ON a.AssignmentID = r.AssignmentID
    JOIN Proposal pr ON pr.ProposalID = a.ProposalID
    WHERE pr.FreelancerID = @FreelancerID
      AND r.ReviewerRole = 'Client';

    RETURN @Average;
END;
GO

-- VIEWS
-- Every freelancer with the number of client reviews and their average rating.
CREATE OR ALTER VIEW vw_FreelancerRatings
AS
SELECT
    f.FreelancerID,
    f.FirstName + N' ' + f.LastName AS FreelancerName,
    f.Country,
    (
        SELECT COUNT(*)
        FROM Review r
        JOIN Assignment a ON a.AssignmentID = r.AssignmentID
        JOIN Proposal pr ON pr.ProposalID = a.ProposalID
        WHERE pr.FreelancerID = f.FreelancerID
          AND r.ReviewerRole = 'Client'
    ) AS ReviewCount,
    dbo.fn_FreelancerAverageRating(f.FreelancerID) AS AverageRating
FROM Freelancer f;
GO

-- Money received each month, from payments marked Paid (for the revenue trend chart).
CREATE OR ALTER VIEW vw_MonthlyRevenue
AS
SELECT
    YEAR(PaymentDate) AS PaymentYear,
    MONTH(PaymentDate) AS PaymentMonth,
    SUM(Amount) AS TotalRevenue,
    COUNT(*) AS PaymentCount
FROM Payment
WHERE PaymentStatus = 'Paid'
GROUP BY YEAR(PaymentDate), MONTH(PaymentDate);
GO

-- PROCEDURES
-- Adds a review. The trigger below only allows it once the assignment is Completed, and
-- the UNIQUE constraint allows one review per party per assignment.
CREATE OR ALTER PROCEDURE sp_AddReview
    @AssignmentID INT,
    @ReviewerRole VARCHAR(10),
    @Rating TINYINT,
    @Comment NVARCHAR(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        INSERT INTO Review (AssignmentID, ReviewerRole, Rating, Comment)
        VALUES (@AssignmentID, @ReviewerRole, @Rating, @Comment);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- A client or freelancer raises a complaint about an assignment. It starts as Open with
-- no staff member.
CREATE OR ALTER PROCEDURE sp_RaiseComplaint
    @AssignmentID INT,
    @RaisedByRole VARCHAR(10),
    @Description NVARCHAR(1000),
    @NewComplaintID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        INSERT INTO Complaint (AssignmentID, RaisedByRole, Description)
        VALUES (@AssignmentID, @RaisedByRole, @Description);

        SET @NewComplaintID = SCOPE_IDENTITY();
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- Staff take a complaint and change its status. Resolved and Closed complaints get a
-- DateResolved.
CREATE OR ALTER PROCEDURE sp_UpdateComplaintStatus
    @ComplaintID INT,
    @StaffID INT,
    @ComplaintStatus VARCHAR(15)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        UPDATE Complaint
        SET
            StaffID = @StaffID,
            ComplaintStatus = @ComplaintStatus,
            DateResolved = CASE
                WHEN @ComplaintStatus IN ('Resolved', 'Closed') THEN CAST(GETDATE() AS DATE)
                ELSE NULL
            END
        WHERE ComplaintID = @ComplaintID;

        IF @@ROWCOUNT = 0
        BEGIN
            THROW 50040, 'That complaint does not exist.', 1;
        END
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- TRIGGER
-- A review can only be written for an assignment that is Completed.
CREATE OR ALTER TRIGGER trg_Review_AssignmentMustBeCompleted
ON Review
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN Assignment a ON a.AssignmentID = i.AssignmentID
        WHERE a.AssignmentStatus <> 'Completed'
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50007, 'A review can only be written after the assignment is Completed.', 1;
    END
END;
GO


