-- test A: Tests for Module A (run block by block). Owner: Wathsarani.

USE AIFreelanceDB;
GO

-- 1. View: every user with a display name
SELECT * FROM vw_UserDirectory ORDER BY UserID;

-- 2. Function: display names for a freelancer, a client and an admin
SELECT dbo.fn_GetDisplayName(1) AS Freelancer1,
 dbo.fn_GetDisplayName(11) AS Client1,
 dbo.fn_GetDisplayName(21) AS Admin1;

-- 3. Procedure sp_RegisterUser: register a new freelancer (rolled back afterwards)
BEGIN TRANSACTION;
DECLARE @NewID INT;
EXEC sp_RegisterUser @Username = N'test.freelancer',
 @Email = N'test.freelancer@example.com', @PasswordHash = 'demo-hash',
 @Role = 'Freelancer', @FirstName = N'Test',
 @LastName = N'Freelancer', @Country = N'Sri Lanka',
 @NewUserID = @NewID OUTPUT;
SELECT @NewID AS NewUserID;
SELECT * FROM vw_UserDirectory WHERE UserID = @NewID;
SELECT * FROM Freelancer WHERE UserID = @NewID;
ROLLBACK TRANSACTION;

-- 4. EXPECTED ERROR: registering a username that already exists
BEGIN TRY
 DECLARE @Dup INT;
 EXEC sp_RegisterUser @Username = N'nethmi.perera', @Email = N'another@example.com',
 @PasswordHash = 'x',
 @Role = 'Freelancer', @FirstName = N'Dup', @LastName = N'User',
 @Country = N'Sri Lanka',
 @NewUserID = @Dup OUTPUT;
END TRY
BEGIN CATCH
 SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ExpectedError;
END CATCH;

-- 5. Procedure sp_GetLoginInfo
EXEC sp_GetLoginInfo @Username = N'nethmi.perera';

-- 6. Procedure sp_RecordLogin
EXEC sp_RecordLogin @UserID = 1;
SELECT UserID, Username, LastLogin FROM UserAccount WHERE UserID = 1;

-- 7. Trigger trg_Staff_CheckAccountRole. EXPECTED ERROR (50003): account 1 is a
-- Freelancer, not Admin or Manager
BEGIN TRY
 INSERT INTO Staff (FullName, UserID) VALUES (N'Wrong Role', 1);
END TRY
BEGIN CATCH
 SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ExpectedError; END CATCH;