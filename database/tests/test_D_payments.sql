-- test_D: Tests for Module D (Assignments and payments)
USE AIFreelanceDB;
GO

-- 1. View: payment position of every assignment
SELECT * FROM vw_AssignmentPaymentSummary ORDER BY AssignmentID;

-- 2. View: spending of every client
SELECT * FROM vw_ClientSpending ORDER BY TotalPaid DESC;

-- 3. Functions for assignment 7 (agreed 1500, 750 paid)
SELECT dbo.fn_TotalPaid(7) AS TotalPaid, dbo.fn_OutstandingAmount(7) AS Outstanding;

-- 4. Procedure sp_RecordPayment (rolled back afterwards)
BEGIN TRANSACTION;
DECLARE @PayID INT;
EXEC sp_RecordPayment @AssignmentID = 7, @Amount = 300, @PaymentMethod = 'Credit Card',
     @TransactionRef = 'TXN-TEST-001', @NewPaymentID = @PayID OUTPUT;
SELECT * FROM Payment WHERE PaymentID = @PayID;
SELECT dbo.fn_TotalPaid(7) AS TotalPaid, dbo.fn_OutstandingAmount(7) AS Outstanding;
ROLLBACK TRANSACTION;

-- 5. Procedure sp_UpdatePaymentStatus: payment 15 is Pending (rolled back afterwards)
BEGIN TRANSACTION;
SELECT PaymentID, PaymentStatus FROM Payment WHERE PaymentID = 15;
EXEC sp_UpdatePaymentStatus @PaymentID = 15, @PaymentStatus = 'Paid';
SELECT PaymentID, PaymentStatus FROM Payment WHERE PaymentID = 15;
ROLLBACK TRANSACTION;

-- 6. Procedure sp_CompleteAssignment: assignment 7 (rolled back afterwards)
BEGIN TRANSACTION;
EXEC sp_CompleteAssignment @AssignmentID = 7;
SELECT AssignmentID, AssignmentStatus, EndDate FROM Assignment WHERE AssignmentID = 7;
SELECT ProjectID, ProjectStatus FROM Project WHERE ProjectID = 7;
ROLLBACK TRANSACTION;

-- 7. Trigger trg_Payment_PreventOverpayment. EXPECTED ERROR (50006): 5000 is more than the 750 still owed
DECLARE @Z INT;
BEGIN TRY
    EXEC sp_RecordPayment @AssignmentID = 7, @Amount = 5000,
         @PaymentMethod = 'Credit Card', @TransactionRef = 'TXN-TEST-002', @NewPaymentID = @Z OUTPUT;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ExpectedError;
END CATCH;