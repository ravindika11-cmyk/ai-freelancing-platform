-- 04A: Views, functions, procedures and trigger for Module A. Owner: Wathsarani.

USE AIFreelanceDB;
GO

-- ============================ VIEW ============================
-- One row per user with their display name and country, whatever their role.
CREATE OR ALTER VIEW vw_UserDirectory AS
SELECT u.UserID, u.Username, u.Email, u.Role, u.AccountStatus, u.CreatedDate,
 u.LastLogin,
 COALESCE(f.FirstName + N' ' + f.LastName, c.ContactName, s.FullName) AS DisplayName,
 COALESCE(f.Country, c.Country) AS Country
FROM UserAccount u
 LEFT JOIN Freelancer f ON f.UserID = u.UserID
 LEFT JOIN Client c ON c.UserID = u.UserID
 LEFT JOIN Staff s ON s.UserID = u.UserID;
GO

-- ============================ FUNCTION ============================
-- Returns the name to show for an account (freelancer name, client contact name
-- or staff name).
CREATE OR ALTER FUNCTION fn_GetDisplayName (@UserID INT)
RETURNS NVARCHAR(150)
AS
BEGIN
 DECLARE @Name NVARCHAR(150);
 SELECT @Name = DisplayName FROM vw_UserDirectory WHERE UserID = @UserID;
 RETURN @Name;
END;
GO

-- ============================ PROCEDURES ============================
-- Registers a new user and creates the matching profile row in ONE transaction.
-- Freelancer : @FirstName + @LastName + @Country are required
-- Client : @FirstName is the contact name; @Country is required;
-- set @ClientType / @OrganizationName
-- Admin/Manager : @FirstName is the full name
-- The web app hashes the password first and passes @PasswordHash. It also checks
-- the staff sign-up code before it allows the roles Admin or Manager.
CREATE OR ALTER PROCEDURE sp_RegisterUser
 @Username NVARCHAR(50),
 @Email NVARCHAR(100),
 @PasswordHash VARCHAR(255),
 @Role VARCHAR(15),
 @FirstName NVARCHAR(100),
 @LastName NVARCHAR(50) = NULL,
 @Country NVARCHAR(60) = NULL,
 @ClientType VARCHAR(15) = 'Individual',
 @OrganizationName NVARCHAR(100) = NULL,
 @NewUserID INT OUTPUT
AS
BEGIN
 SET NOCOUNT ON;
 BEGIN TRY
 BEGIN TRANSACTION;
 INSERT INTO UserAccount (Username, Email, PasswordHash, Role)
 VALUES (@Username, @Email, @PasswordHash, @Role);
 SET @NewUserID = SCOPE_IDENTITY();
 IF @Role = 'Freelancer'
 BEGIN
 IF @LastName IS NULL OR @Country IS NULL
 BEGIN
 THROW 50001, 'A freelancer needs a last name and a country.', 1;
 END
 -- HourlyRate starts at a placeholder value; the freelancer edits it
 -- on their profile page.
 INSERT INTO Freelancer (FirstName, LastName, Country, HourlyRate, UserID)
 VALUES (@FirstName, @LastName, @Country, 10.00, @NewUserID);
 END
 ELSE IF @Role = 'Client'
 BEGIN
 IF @Country IS NULL
 BEGIN
 THROW 50002, 'A client needs a country.', 1;
 END
 INSERT INTO Client (OrganizationName, ContactName, ClientType, Country, UserID)
 VALUES (@OrganizationName, @FirstName, @ClientType, @Country, @NewUserID);
 END
 ELSE
 BEGIN
 INSERT INTO Staff (FullName, UserID) VALUES (@FirstName, @NewUserID);
 END
 COMMIT TRANSACTION;
 END TRY
 BEGIN CATCH
 IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
 THROW;
 END CATCH
END;
GO

-- Returns what the web app needs to check a login (the app compares the password
-- with the stored hash).
CREATE OR ALTER PROCEDURE sp_GetLoginInfo
 @Username NVARCHAR(50)
AS
BEGIN
 SET NOCOUNT ON;
 SELECT UserID, Username, PasswordHash, Role, AccountStatus
 FROM UserAccount
 WHERE Username = @Username;
 END;
GO

-- Stores the time of a successful login.
CREATE OR ALTER PROCEDURE sp_RecordLogin
 @UserID INT
AS
BEGIN
 SET NOCOUNT ON;
 UPDATE UserAccount SET LastLogin = GETDATE() WHERE UserID = @UserID;
END;
GO

-- ============================ TRIGGER ============================
-- A staff profile may only belong to an account whose role is Admin or Manager.
CREATE OR ALTER TRIGGER trg_Staff_CheckAccountRole
ON Staff
AFTER INSERT, UPDATE
AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS (SELECT 1
 FROM inserted i
 JOIN UserAccount u ON u.UserID = i.UserID
 WHERE u.Role NOT IN ('Admin','Manager'))
 BEGIN
 DECLARE @Msg NVARCHAR(200) =
 N'A staff member must have an account with the role Admin or Manager.';
 ROLLBACK TRANSACTION;
 THROW 50003, @Msg, 1;
 END
END; 
GO