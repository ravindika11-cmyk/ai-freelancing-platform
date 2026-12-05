-- 04D: Views, functions, procedures and triggers for Module D (Assignments and payments)
USE AIFreelanceDB;
GO

-- FUNCTIONS
CREATE OR ALTER FUNCTION fn_TotalPaid (@AssignmentID INT)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @Total DECIMAL(10,2);
    SELECT @Total = ISNULL(SUM(Amount), 0)
    FROM Payment
    WHERE AssignmentID = @AssignmentID AND PaymentStatus = 'Paid';
    RETURN @Total;
END;
GO

CREATE OR ALTER FUNCTION fn_OutstandingAmount (@AssignmentID INT)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @Agreed DECIMAL(10,2);
    SELECT @Agreed = AgreedAmount FROM Assignment WHERE AssignmentID = @AssignmentID;
    RETURN @Agreed - dbo.fn_TotalPaid(@AssignmentID);
END;
GO

-- VIEWS
CREATE OR ALTER VIEW vw_AssignmentPaymentSummary AS
SELECT a.AssignmentID, pj.ProjectID, pj.Title AS ProjectTitle,
       f.FirstName + ' ' + f.LastName AS FreelancerName,
       COALESCE(c.OrganizationName, c.ContactName) AS ClientName,
       a.AssignmentStatus, a.AgreedAmount,
       dbo.fn_TotalPaid(a.AssignmentID) AS TotalPaid,
       dbo.fn_OutstandingAmount(a.AssignmentID) AS OutstandingAmount
FROM Assignment a
JOIN Proposal pr ON pr.ProposalID = a.ProposalID
JOIN Project pj ON pj.ProjectID = pr.ProjectID
JOIN Freelancer f ON f.FreelancerID = pr.FreelancerID
JOIN Client c ON c.ClientID = pj.ClientID;
GO

CREATE OR ALTER VIEW vw_ClientSpending AS
SELECT c.ClientID, COALESCE(c.OrganizationName, c.ContactName) AS ClientName,
       COUNT(DISTINCT pj.ProjectID) AS ProjectCount,
       ISNULL(SUM(pay.Amount), 0) AS TotalPaid
FROM Client c
LEFT JOIN Project pj ON pj.ClientID = c.ClientID
LEFT JOIN Proposal pr ON pr.ProjectID = pj.ProjectID AND pr.ProposalStatus = 'Accepted'
LEFT JOIN Assignment a ON a.ProposalID = pr.ProposalID
LEFT JOIN Payment pay ON pay.AssignmentID = a.AssignmentID AND pay.PaymentStatus = 'Paid'
GROUP BY c.ClientID, COALESCE(c.OrganizationName, c.ContactName);
GO

-- PROCEDURES
CREATE OR ALTER PROCEDURE sp_RecordPayment
    @AssignmentID INT,
    @Amount DECIMAL(10,2),
    @PaymentMethod VARCHAR(20),
    @TransactionRef VARCHAR(50) = NULL,
    @NewPaymentID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Assignment WHERE AssignmentID = @AssignmentID AND AssignmentStatus = 'Active')
        BEGIN
            THROW 50030, 'Payments can only be recorded for an active assignment.', 1;
        END

        INSERT INTO Payment (AssignmentID, Amount, PaymentMethod, PaymentStatus, TransactionRef)
        VALUES (@AssignmentID, @Amount, @PaymentMethod, 'Paid', @TransactionRef);
        SET @NewPaymentID = SCOPE_IDENTITY();
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_UpdatePaymentStatus
    @PaymentID INT,
    @PaymentStatus VARCHAR(15)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        UPDATE Payment SET PaymentStatus = @PaymentStatus WHERE PaymentID = @PaymentID;
        IF @@ROWCOUNT = 0
        BEGIN
            THROW 50031, 'That payment does not exist.', 1;
        END
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_CompleteAssignment
    @AssignmentID INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        IF NOT EXISTS (SELECT 1 FROM Assignment WHERE AssignmentID = @AssignmentID AND AssignmentStatus = 'Active')
        BEGIN
            THROW 50032, 'Only an active assignment can be completed.', 1;
        END

        UPDATE Assignment
        SET AssignmentStatus = 'Completed', EndDate = CAST(GETDATE() AS DATE)
        WHERE AssignmentID = @AssignmentID;

        UPDATE Project
        SET ProjectStatus = 'Completed'
        WHERE ProjectID = (SELECT pr.ProjectID
                           FROM Assignment a JOIN Proposal pr ON pr.ProposalID = a.ProposalID
                           WHERE a.AssignmentID = @AssignmentID);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- TRIGGER
CREATE OR ALTER TRIGGER trg_Payment_PreventOverpayment
ON Payment
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1
               FROM Assignment a
               WHERE a.AssignmentID IN (SELECT AssignmentID FROM inserted)
                 AND (SELECT ISNULL(SUM(p.Amount), 0)
                      FROM Payment p
                      WHERE p.AssignmentID = a.AssignmentID AND p.PaymentStatus = 'Paid') > a.AgreedAmount)
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50006, 'Total payments cannot be more than the agreed amount of the assignment.', 1;
    END
END;
GO