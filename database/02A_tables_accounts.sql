-- 02A: Tables for Module A, Accounts. Owner: Wathsarani. 

USE AIFreelanceDB;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE UserAccount (
 UserID INT IDENTITY(1,1) NOT NULL,
 Username NVARCHAR(50) NOT NULL,
 Email NVARCHAR(100) NOT NULL,
 PasswordHash VARCHAR(255) NOT NULL,
 Role VARCHAR(15) NOT NULL,
 AccountStatus VARCHAR(15) NOT NULL CONSTRAINT DF_UserAccount_Status
 DEFAULT 'Active',
 CreatedDate DATETIME NOT NULL CONSTRAINT DF_UserAccount_Created
 DEFAULT GETDATE(),
 LastLogin DATETIME NULL,
 CONSTRAINT PK_UserAccount PRIMARY KEY (UserID),
 CONSTRAINT UQ_UserAccount_Username UNIQUE (Username),
 CONSTRAINT UQ_UserAccount_Email UNIQUE (Email),
 CONSTRAINT CK_UserAccount_Email CHECK (Email LIKE '%_@_%._%'),
 CONSTRAINT CK_UserAccount_Role
 CHECK (Role IN ('Freelancer','Client','Admin','Manager')),
 CONSTRAINT CK_UserAccount_Status
 CHECK (AccountStatus IN ('Active','Suspended','Deactivated'))
);
GO

CREATE TABLE Freelancer (
 FreelancerID INT IDENTITY(1,1) NOT NULL,
 FirstName NVARCHAR(50) NOT NULL,
 LastName NVARCHAR(50) NOT NULL,
 Phone VARCHAR(20) NULL,
 Country NVARCHAR(60) NOT NULL,
 Bio NVARCHAR(1000) NULL,
 HourlyRate DECIMAL(8,2) NOT NULL,
 RegistrationDate DATE NOT NULL CONSTRAINT DF_Freelancer_Registered
 DEFAULT GETDATE(),
 UserID INT NOT NULL,
 CONSTRAINT PK_Freelancer PRIMARY KEY (FreelancerID),
 CONSTRAINT UQ_Freelancer_User UNIQUE (UserID),
 CONSTRAINT CK_Freelancer_Rate CHECK (HourlyRate > 0),
 CONSTRAINT FK_Freelancer_User FOREIGN KEY (UserID) REFERENCES UserAccount (UserID)
 ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

CREATE TABLE Client (
 ClientID INT IDENTITY(1,1) NOT NULL,
 OrganizationName NVARCHAR(100) NULL,
 ContactName NVARCHAR(100) NOT NULL,
 ClientType VARCHAR(15) NOT NULL,
 Phone VARCHAR(20) NULL,
 Country NVARCHAR(60) NOT NULL,
 RegistrationDate DATE NOT NULL CONSTRAINT DF_Client_Registered
 DEFAULT GETDATE(),
 UserID INT NOT NULL,
 CONSTRAINT PK_Client PRIMARY KEY (ClientID),
 CONSTRAINT UQ_Client_User UNIQUE (UserID),
 CONSTRAINT CK_Client_Type CHECK (ClientType IN ('Individual','Organization')),
 CONSTRAINT CK_Client_Org CHECK (ClientType = 'Individual' OR
 OrganizationName IS NOT NULL),
 CONSTRAINT FK_Client_User FOREIGN KEY (UserID) REFERENCES UserAccount (UserID)
 ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

CREATE TABLE Staff (
 StaffID INT IDENTITY(1,1) NOT NULL,
 FullName NVARCHAR(100) NOT NULL,
 UserID INT NOT NULL,
 CONSTRAINT PK_Staff PRIMARY KEY (StaffID),
 CONSTRAINT UQ_Staff_User UNIQUE (UserID),
 CONSTRAINT FK_Staff_User FOREIGN KEY (UserID) REFERENCES UserAccount (UserID)
 ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO