-- AIFreelanceDB full build: all scripts in run order.

-- ==== FILE: 01_create_database.sql ====
-- 01: Create the database (run this first)
IF DB_ID('AIFreelanceDB') IS NULL
    CREATE DATABASE AIFreelanceDB;
GO
-- ==== FILE: 02A_tables_accounts.sql ====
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
-- ==== FILE: 02B_tables_catalogue.sql ====
-- 02B: Tables for Module B (Catalogue and skills)
USE AIFreelanceDB;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE AICategory (
CategoryID INT IDENTITY(1,1) NOT NULL,
CategoryName NVARCHAR(60) NOT NULL,
Description NVARCHAR(300) NULL,
CONSTRAINT PK_AICategory PRIMARY KEY (CategoryID),
CONSTRAINT UQ_AICategory_Name UNIQUE (CategoryName)
);
GO
CREATE TABLE AISkill (
SkillID INT IDENTITY(1,1) NOT NULL,
SkillName NVARCHAR(80) NOT NULL,
Description NVARCHAR(300) NULL,
CategoryID INT NOT NULL,
CONSTRAINT PK_AISkill PRIMARY KEY (SkillID),
CONSTRAINT UQ_AISkill_Name UNIQUE (SkillName),
CONSTRAINT FK_AISkill_Category FOREIGN KEY (CategoryID)
REFERENCES AICategory (CategoryID) ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO
CREATE TABLE AIService (
ServiceID INT IDENTITY(1,1) NOT NULL,
ServiceName NVARCHAR(100) NOT NULL,
Description NVARCHAR(500) NULL,
BaseFee DECIMAL(10,2) NOT NULL,
CategoryID INT NOT NULL,
CONSTRAINT PK_AIService PRIMARY KEY (ServiceID),
CONSTRAINT UQ_AIService_Name UNIQUE (ServiceName),
CONSTRAINT CK_AIService_Fee CHECK (BaseFee > 0),
CONSTRAINT FK_AIService_Category FOREIGN KEY (CategoryID)                            REFERENCES AICategory (CategoryID) ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO
CREATE TABLE FreelancerSkill (
FreelancerID INT NOT NULL,
SkillID INT NOT NULL,
ProficiencyLevel VARCHAR(15) NOT NULL,
YearsExperience DECIMAL(4,1) NOT NULL CONSTRAINT DF_FreelancerSkill_Years DEFAULT 0,
CONSTRAINT PK_FreelancerSkill PRIMARY KEY (FreelancerID, SkillID),
CONSTRAINT CK_FreelancerSkill_Level
CHECK (ProficiencyLevel IN ('Beginner','Intermediate','Advanced','Expert')),
CONSTRAINT CK_FreelancerSkill_Years CHECK (YearsExperience BETWEEN 0 AND 60),
CONSTRAINT FK_FreelancerSkill_Freelancer FOREIGN KEY (FreelancerID)
REFERENCES Freelancer (FreelancerID) ON DELETE NO ACTION ON UPDATE NO ACTION,
CONSTRAINT FK_FreelancerSkill_Skill FOREIGN KEY (SkillID)
REFERENCES AISkill (SkillID) ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO
CREATE TABLE FreelancerService (
FreelancerID INT NOT NULL,
ServiceID INT NOT NULL,
ServiceRate DECIMAL(10,2) NOT NULL,
Availability VARCHAR(15) NOT NULL CONSTRAINT DF_FreelancerService_Avail
DEFAULT 'Available',
CONSTRAINT PK_FreelancerService PRIMARY KEY (FreelancerID, ServiceID),
CONSTRAINT CK_FreelancerService_Rate CHECK (ServiceRate > 0),
CONSTRAINT CK_FreelancerService_Avail
CHECK (Availability IN ('Available','Busy','Unavailable')),
CONSTRAINT FK_FreelancerService_Freelancer FOREIGN KEY (FreelancerID)
REFERENCES Freelancer (FreelancerID) ON DELETE NO ACTION ON UPDATE NO ACTION,
CONSTRAINT FK_FreelancerService_Service FOREIGN KEY (ServiceID)
REFERENCES AIService (ServiceID) ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO
-- ==== FILE: 02C_tables_projects.sql ====
-- 02C: Tables for Module C (Projects and proposals)
USE AIFreelanceDB;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE Project (
    ProjectID     INT IDENTITY(1,1) NOT NULL,
    Title         NVARCHAR(150)     NOT NULL,
    Description   NVARCHAR(2000)    NOT NULL,
    Budget        DECIMAL(10,2)     NOT NULL,
    Deadline      DATE              NOT NULL,
    PostedDate    DATE              NOT NULL CONSTRAINT DF_Project_Posted DEFAULT GETDATE(),
    ProjectStatus VARCHAR(15)       NOT NULL CONSTRAINT DF_Project_Status DEFAULT 'Open',
    ClientID      INT               NOT NULL,
    ServiceID     INT               NOT NULL,
    CONSTRAINT PK_Project PRIMARY KEY (ProjectID),
    CONSTRAINT CK_Project_Budget CHECK (Budget > 0),
    CONSTRAINT CK_Project_Deadline CHECK (Deadline >= PostedDate),
    CONSTRAINT CK_Project_Status CHECK (ProjectStatus IN ('Open', 'Assigned', 'In Progress', 'Completed', 'Cancelled')),
    CONSTRAINT FK_Project_Client FOREIGN KEY (ClientID)
        REFERENCES Client (ClientID) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_Project_Service FOREIGN KEY (ServiceID)
        REFERENCES AIService (ServiceID) ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

CREATE TABLE ProjectRequirement (
    ProjectID      INT           NOT NULL,
    SkillID        INT           NOT NULL,
    MinProficiency VARCHAR(15)   NOT NULL,
    Details        NVARCHAR(300) NULL,
    CONSTRAINT PK_ProjectRequirement PRIMARY KEY (ProjectID, SkillID),
    CONSTRAINT CK_ProjectRequirement_Level CHECK (MinProficiency IN ('Beginner', 'Intermediate', 'Advanced', 'Expert')),
    CONSTRAINT FK_ProjectRequirement_Project FOREIGN KEY (ProjectID)
        REFERENCES Project (ProjectID) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_ProjectRequirement_Skill FOREIGN KEY (SkillID)
        REFERENCES AISkill (SkillID) ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

CREATE TABLE Proposal (
    ProposalID     INT IDENTITY(1,1) NOT NULL,
    ProposedAmount DECIMAL(10,2)     NOT NULL,
    EstimatedDays  INT               NOT NULL,
    CoverLetter    NVARCHAR(2000)    NULL,
    SubmittedDate  DATE              NOT NULL CONSTRAINT DF_Proposal_Submitted DEFAULT GETDATE(),
    ProposalStatus VARCHAR(15)       NOT NULL CONSTRAINT DF_Proposal_Status DEFAULT 'Pending',
    ProjectID      INT               NOT NULL,
    FreelancerID   INT               NOT NULL,
    CONSTRAINT PK_Proposal PRIMARY KEY (ProposalID),
    CONSTRAINT UQ_Proposal_Freelancer UNIQUE (ProjectID, FreelancerID),
    CONSTRAINT CK_Proposal_Amount CHECK (ProposedAmount > 0),
    CONSTRAINT CK_Proposal_Days CHECK (EstimatedDays > 0),
    CONSTRAINT CK_Proposal_Status CHECK (ProposalStatus IN ('Pending', 'Accepted', 'Rejected', 'Withdrawn')),
    CONSTRAINT FK_Proposal_Project FOREIGN KEY (ProjectID)
        REFERENCES Project (ProjectID) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_Proposal_Freelancer FOREIGN KEY (FreelancerID)
        REFERENCES Freelancer (FreelancerID) ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

-- ==== FILE: 02D_tables_payments.sql ====
-- 02D: Tables for Module D (Assignments and payments)
USE AIFreelanceDB;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE Assignment (
    AssignmentID     INT IDENTITY(1,1) NOT NULL,
    StartDate        DATE              NOT NULL,
    EndDate          DATE              NULL,
    AgreedAmount     DECIMAL(10,2)     NOT NULL,
    AssignmentStatus VARCHAR(15)       NOT NULL CONSTRAINT DF_Assignment_Status DEFAULT 'Active',
    ProposalID       INT               NOT NULL,
    CONSTRAINT PK_Assignment PRIMARY KEY (AssignmentID),
    CONSTRAINT UQ_Assignment_Proposal UNIQUE (ProposalID),
    CONSTRAINT CK_Assignment_Amount CHECK (AgreedAmount > 0),
    CONSTRAINT CK_Assignment_Dates CHECK (EndDate IS NULL OR EndDate >= StartDate),
    CONSTRAINT CK_Assignment_Status CHECK (AssignmentStatus IN ('Active', 'Completed', 'Cancelled')),
    CONSTRAINT FK_Assignment_Proposal FOREIGN KEY (ProposalID)
        REFERENCES Proposal (ProposalID) ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

CREATE TABLE Payment (
    PaymentID      INT IDENTITY(1,1) NOT NULL,
    Amount         DECIMAL(10,2)     NOT NULL,
    PaymentDate    DATE              NOT NULL CONSTRAINT DF_Payment_Date DEFAULT GETDATE(),
    PaymentMethod  VARCHAR(20)       NOT NULL,
    PaymentStatus  VARCHAR(15)       NOT NULL CONSTRAINT DF_Payment_Status DEFAULT 'Pending',
    TransactionRef VARCHAR(50)       NULL,
    AssignmentID   INT               NOT NULL,
    CONSTRAINT PK_Payment PRIMARY KEY (PaymentID),
    CONSTRAINT CK_Payment_Amount CHECK (Amount > 0),
    CONSTRAINT CK_Payment_Method CHECK (PaymentMethod IN ('Credit Card', 'Bank Transfer', 'Online Wallet')),
    CONSTRAINT CK_Payment_Status CHECK (PaymentStatus IN ('Pending', 'Paid', 'Failed', 'Refunded')),
    CONSTRAINT FK_Payment_Assignment FOREIGN KEY (AssignmentID)
        REFERENCES Assignment (AssignmentID) ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

-- TransactionRef must be unique, but only when it has a value.
CREATE UNIQUE INDEX UX_Payment_TransactionRef
    ON Payment (TransactionRef)
    WHERE TransactionRef IS NOT NULL;
GO
-- ==== FILE: 02E_tables_reviews.sql ====
-- 02E: Tables for Module E, Reviews and complaints (run after 02D). Owner: Yeshika. 
USE AIFreelanceDB;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE Review (
    ReviewID INT IDENTITY(1,1) NOT NULL,
    ReviewerRole VARCHAR(10) NOT NULL,
    Rating TINYINT NOT NULL,
    Comment NVARCHAR(1000) NULL,
    ReviewDate DATE NOT NULL CONSTRAINT DF_Review_Date DEFAULT GETDATE(),
    AssignmentID INT NOT NULL,
    CONSTRAINT PK_Review PRIMARY KEY (ReviewID),
    CONSTRAINT UQ_Review_Party UNIQUE (AssignmentID, ReviewerRole),
    CONSTRAINT CK_Review_Role CHECK (ReviewerRole IN ('Client', 'Freelancer')),
    CONSTRAINT CK_Review_Rating CHECK (Rating BETWEEN 1 AND 5),
    CONSTRAINT FK_Review_Assignment FOREIGN KEY (AssignmentID)
        REFERENCES Assignment (AssignmentID) ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

CREATE TABLE Complaint (
    ComplaintID INT IDENTITY(1,1) NOT NULL,
    RaisedByRole VARCHAR(10) NOT NULL,
    Description NVARCHAR(1000) NOT NULL,
    ComplaintStatus VARCHAR(15) NOT NULL CONSTRAINT DF_Complaint_Status DEFAULT 'Open',
    DateRaised DATE NOT NULL CONSTRAINT DF_Complaint_Raised DEFAULT GETDATE(),
    DateResolved DATE NULL,
    AssignmentID INT NOT NULL,
    StaffID INT NULL,
    CONSTRAINT PK_Complaint PRIMARY KEY (ComplaintID),
    CONSTRAINT CK_Complaint_Role CHECK (RaisedByRole IN ('Client', 'Freelancer')),
    CONSTRAINT CK_Complaint_Status CHECK (ComplaintStatus IN ('Open', 'Under Review', 'Resolved', 'Closed')),
    CONSTRAINT CK_Complaint_Dates CHECK (DateResolved IS NULL OR DateResolved >= DateRaised),
    CONSTRAINT FK_Complaint_Assignment FOREIGN KEY (AssignmentID)
        REFERENCES Assignment (AssignmentID) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT FK_Complaint_Staff FOREIGN KEY (StaffID)
        REFERENCES Staff (StaffID) ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO
-- ==== FILE: 03A_sample_accounts.sql ====
-- 03A: Sample data for Module A. Owner: Wathsarani. 
-- 03A: Sample data for Module A (Accounts)
USE AIFreelanceDB;
GO

SET NOCOUNT ON;
GO

-- The demo password hash (password: Demo@1234) is kept in a variable, written in short
-- pieces.
DECLARE @DemoHash VARCHAR(255) =
 'scrypt:32768:8:1$ycZMmGalVduNgm9H$d72c5f1b215d14'
 + '6dd625607e51564c7e862b60112d135d2be9c58eed3e7329'
 + '96030bf87e66437d0e94357ab7a33eded1dc719cd000ca26'
 + '7f0b1b49db48ed47f2';

-- UserAccount: users 1-10 freelancers, 11-20 clients, 21-26 admins, 27-30 managers
INSERT INTO UserAccount (Username, Email, PasswordHash, Role, AccountStatus, CreatedDate,
 LastLogin)
VALUES
 (N'nethmi.perera', N'nethmi.perera@example.com', @DemoHash, 'Freelancer', 'Active',
 '2026-01-12T09:00:00', '2026-11-20T10:15:00'),
 (N'kavindu.silva', N'kavindu.silva@example.com', @DemoHash, 'Freelancer', 'Active',
 '2026-01-15T09:00:00', '2026-11-21T10:15:00'),
 (N'aisha.rahman', N'aisha.rahman@example.com', @DemoHash, 'Freelancer', 'Active',
 '2026-01-20T09:00:00', '2026-11-22T10:15:00'),
 (N'rohan.mehta', N'rohan.mehta@example.com', @DemoHash, 'Freelancer', 'Active',
 '2026-01-22T09:00:00', '2026-11-23T10:15:00'),
 (N'sofia.alvarez', N'sofia.alvarez@example.com', @DemoHash, 'Freelancer', 'Active',
 '2026-02-01T09:00:00', '2026-11-24T10:15:00'),
 (N'daniel.okafor', N'daniel.okafor@example.com', @DemoHash, 'Freelancer', 'Active',
 '2026-02-04T09:00:00', '2026-11-25T10:15:00'),
 (N'meilin.tan', N'meilin.tan@example.com', @DemoHash, 'Freelancer', 'Active',
 '2026-02-10T09:00:00', '2026-11-26T10:15:00'),
 (N'lucas.meyer', N'lucas.meyer@example.com', @DemoHash, 'Freelancer', 'Active',
 '2026-02-14T09:00:00', '2026-11-27T10:15:00'),
 (N'priya.nair', N'priya.nair@example.com', @DemoHash, 'Freelancer', 'Active',
 '2026-02-20T09:00:00', '2026-11-20T10:15:00'),
 (N'tharindu.fernando', N'tharindu.fernando@example.com', @DemoHash, 'Freelancer',
 'Suspended', '2026-03-01T09:00:00', '2026-11-21T10:15:00'),
 (N'technova', N'technova@example.com', @DemoHash, 'Client', 'Active',
 '2026-01-08T09:30:00', '2026-11-10T14:40:00'),
 (N'greenleaf', N'greenleaf@example.com', @DemoHash, 'Client', 'Active',
 '2026-01-11T09:30:00', '2026-11-11T14:40:00'),
 (N'sarah.collins', N'sarah.collins@example.com', @DemoHash, 'Client', 'Active',
 '2026-01-18T09:30:00', '2026-11-12T14:40:00'),
 (N'medicare', N'medicare@example.com', @DemoHash, 'Client', 'Active',
 '2026-01-25T09:30:00', '2026-11-13T14:40:00'),
 (N'urbanretail', N'urbanretail@example.com', @DemoHash, 'Client', 'Active',
 '2026-02-02T09:30:00', '2026-11-14T14:40:00'),
 (N'pasindu.a', N'pasindu.a@example.com', @DemoHash, 'Client', 'Active',
 '2026-02-09T09:30:00', '2026-11-15T14:40:00'),
 (N'eduspark', N'eduspark@example.com', @DemoHash, 'Client', 'Active',
 '2026-02-16T09:30:00', '2026-11-16T14:40:00'),
 (N'fintrack', N'fintrack@example.com', @DemoHash, 'Client', 'Active',
 '2026-02-23T09:30:00', '2026-11-17T14:40:00'),
 (N'chenlogistics', N'chenlogistics@example.com', @DemoHash, 'Client', 'Active',
 '2026-03-03T09:30:00', '2026-11-18T14:40:00'),
 (N'anil.kapoor', N'anil.kapoor@example.com', @DemoHash, 'Client', 'Active',
 '2026-03-10T09:30:00', '2026-11-10T14:40:00'),
 (N'admin.malsha', N'admin.malsha@example.com', @DemoHash, 'Admin', 'Active',
 '2026-01-05T08:00:00', '2026-11-20T08:50:00'),
 (N'admin.ruwan', N'admin.ruwan@example.com', @DemoHash, 'Admin', 'Active',
 '2026-01-05T08:00:00', '2026-11-21T08:50:00'),
 (N'admin.sithara', N'admin.sithara@example.com', @DemoHash, 'Admin', 'Active',
 '2026-01-05T08:00:00', '2026-11-22T08:50:00'),
 (N'admin.dilan', N'admin.dilan@example.com', @DemoHash, 'Admin', 'Active',
 '2026-01-05T08:00:00', '2026-11-23T08:50:00'),
 (N'admin.nadeesha', N'admin.nadeesha@example.com', @DemoHash, 'Admin', 'Active',
 '2026-01-05T08:00:00', '2026-11-24T08:50:00'),
 (N'admin.kasun', N'admin.kasun@example.com', @DemoHash, 'Admin', 'Active',
 '2026-01-05T08:00:00', '2026-11-25T08:50:00'),
 (N'mgr.chamari', N'mgr.chamari@example.com', @DemoHash, 'Manager', 'Active',
 '2026-01-05T08:00:00', '2026-11-26T08:50:00'),
 (N'mgr.suresh', N'mgr.suresh@example.com', @DemoHash, 'Manager', 'Active',
 '2026-01-05T08:00:00', '2026-11-27T08:50:00'),
 (N'mgr.imesha', N'mgr.imesha@example.com', @DemoHash, 'Manager', 'Active',
 '2026-01-05T08:00:00', '2026-11-20T08:50:00'),
 (N'mgr.harsha', N'mgr.harsha@example.com', @DemoHash, 'Manager', 'Active',
 '2026-01-05T08:00:00', '2026-11-21T08:50:00');
GO

-- Freelancer (UserID 1-10)
INSERT INTO Freelancer (FirstName, LastName, Phone, Country, Bio, HourlyRate,
 RegistrationDate, UserID)
VALUES
 (N'Nethmi', N'Perera', '+94 77 210 4411', N'Sri Lanka',
 N'Machine learning engineer focused on predictive models '
 + N'for small businesses.', 45.0, '2026-01-12', 1),
 (N'Kavindu', N'Silva', '+94 71 305 9922', N'Sri Lanka',
 N'NLP specialist building chatbots and text ' + N'classification tools.', 40.0,
 '2026-01-15', 2),
 (N'Aisha', N'Rahman', '+880 17 4455 6677', N'Bangladesh',
 N'Computer vision developer with a focus on agriculture '
 + N'and medical images.', 38.0, '2026-01-20', 3),
 (N'Rohan', N'Mehta', '+91 98 7654 3210', N'India',
 N'Data scientist with eight years of experience in risk '
 + N'and forecasting models.', 70.0, '2026-01-22', 4),
 (N'Sofia', N'Alvarez', '+34 612 345 678', N'Spain',
 N'Generative AI consultant working with prompt design and '
 + N'content automation.', 65.0, '2026-02-01', 5),
 (N'Daniel', N'Okafor', '+234 803 555 0142', N'Nigeria',
 N'Speech recognition engineer and audio data specialist.', 35.0, '2026-02-04', 6),
 (N'Mei Lin', N'Tan', '+65 8123 4567', N'Singapore',
 N'Computer vision researcher building detection systems ' + N'for logistics.',
 75.0, '2026-02-10', 7),
 (N'Lucas', N'Meyer', '+49 151 2345 6789', N'Germany',
 N'LLM engineer experienced in fine-tuning and evaluating ' + N'language models.',
 85.0, '2026-02-14', 8),
 (N'Priya', N'Nair', '+91 99 1122 3344', N'India',
 N'Analytics and MLOps engineer who deploys models to the ' + N'cloud.', 55.0,
 '2026-02-20', 9),
 (N'Tharindu', N'Fernando', '+94 76 889 1200', N'Sri Lanka',
 N'Junior data analyst building dashboards and learning ' + N'MLOps.', 15.0,
 '2026-03-01', 10);
GO

-- Client (UserID 11-20)
INSERT INTO Client (OrganizationName, ContactName, ClientType, Phone, Country,
 RegistrationDate, UserID)
VALUES
 (N'TechNova Solutions', N'Ishara Jayasuriya', 'Organization', '+94 11 234 5678',
 N'Sri Lanka', '2026-01-08', 11),
 (N'GreenLeaf Agritech', N'Amal Wijesinghe', 'Organization', '+94 81 222 3344',
 N'Sri Lanka', '2026-01-11', 12),
 (NULL, N'Dr. Sarah Collins', 'Individual', '+44 7700 900123', N'United Kingdom',
 '2026-01-18', 13),
 (N'MediCare Analytics', N'James Walker', 'Organization', '+1 415 555 0134',
 N'United States', '2026-01-25', 14),
 (N'Urban Retail Co', N'Fatima Khan', 'Organization', '+971 50 123 4567',
 N'United Arab Emirates', '2026-02-02', 15),
 (NULL, N'Pasindu Abeysekara', 'Individual', '+94 70 456 7788', N'Sri Lanka',
 '2026-02-09', 16),
 (N'EduSpark Labs', N'Maria Gomez', 'Organization', '+34 911 223 344', N'Spain',
 '2026-02-16', 17),
 (N'FinTrack Ltd', N'Oliver Brown', 'Organization', '+44 20 7946 0958',
 N'United Kingdom', '2026-02-23', 18),
 (N'Chen Logistics', N'Wei Chen', 'Organization', '+65 6123 4567', N'Singapore',
 '2026-03-03', 19),
 (NULL, N'Anil Kapoor', 'Individual', '+91 98 1234 5678', N'India', '2026-03-10', 20);
GO

-- Staff (UserID 21-30)
INSERT INTO Staff (FullName, UserID)
VALUES
 (N'Malsha Gunawardena', 21),
 (N'Ruwan Pathirana', 22),
 (N'Sithara Lakmal', 23),
 (N'Dilan Rajapaksa', 24),
 (N'Nadeesha Herath', 25),
 (N'Kasun Bandara', 26),
 (N'Chamari Dissanayake', 27),
 (N'Suresh Kumar', 28),
 (N'Imesha Weerasinghe', 29),
 (N'Harsha Jayawardena', 30);
GO
-- ==== FILE: 03B_sample_catalogue.sql ====
-- 03B: Sample data for Module B (run after 03A). Owner: Onadi. 
-- 03B: Sample data for Module B (Catalogue and skills)
USE AIFreelanceDB;
GO
SET NOCOUNT ON;
GO
INSERT INTO AICategory (CategoryName, Description)
VALUES
(N'Machine Learning', N'Models that learn patterns from data to predict or '
+ N'classify.'),
(N'Deep Learning', N'Neural network methods for complex data such as images, '
+ N'text and audio.'),
(N'Natural Language Processing', N'Understanding and generating human language.'),
(N'Computer Vision', N'Extracting meaning from images and video.'),
(N'Generative AI', N'Systems that create text, images or other content.'),
(N'Data Analytics', N'Turning data into insight through analysis and visualisation.'),
(N'Speech and Audio AI', N'Speech recognition, synthesis and audio analysis.'),
(N'Robotics and Automation', N'AI for robots and automated processes.'),
(N'AI Ethics and Governance', N'Fairness, privacy and risk review of AI systems.'),
(N'MLOps and Deployment', N'Deploying, monitoring and maintaining models in '
+ N'production.');
GO
INSERT INTO AISkill (SkillName, Description, CategoryID)
VALUES
(N'Supervised Learning', N'Skill in supervised learning.', 1),
(N'Feature Engineering', N'Skill in feature engineering.', 1),
(N'Convolutional Neural Networks', N'Skill in convolutional neural networks.', 2),
(N'Transformer Models', N'Skill in transformer models.', 2),
(N'Text Classification', N'Skill in text classification.', 3),
(N'Named Entity Recognition', N'Skill in named entity recognition.', 3),
(N'Image Segmentation', N'Skill in image segmentation.', 4),
(N'Object Detection', N'Skill in object detection.', 4),
(N'Prompt Engineering', N'Skill in prompt engineering.', 5),
(N'LLM Fine-Tuning', N'Skill in llm fine-tuning.', 5),
(N'Data Visualization', N'Skill in data visualization.', 6),
(N'Predictive Analytics', N'Skill in predictive analytics.', 6),
(N'Speech Recognition', N'Skill in speech recognition.', 7),
(N'Model Deployment', N'Skill in model deployment.', 10);
GO
INSERT INTO AIService (ServiceName, Description, BaseFee, CategoryID)
VALUES
(N'Custom ML Model Development',
N'Design, train and validate a machine learning model for '
+ N'a business problem.', 500, 1),
(N'Neural Network Training', N'Train and tune a deep learning model on client data.',
800, 2),
(N'Chatbot Development', N'Build a conversational assistant for support or sales.',
600, 3),
(N'Sentiment Analysis Solution',
N'Classify opinions in reviews, surveys or social posts.', 400, 3),
(N'Image Classification System', N'Train a model that labels images into categories.',
700, 4),
(N'Object Detection Pipeline',
N'Detect and locate objects in images or video streams.', 900, 4),
(N'Generative AI Content Tool', N'Create a tool that generates text or images for a '
+ N'workflow.', 1000, 5),                                                                                                                           (N'LLM Fine-Tuning Service', N'Adapt a language model to a specialised domain.', 1200,
5),
(N'Business Dashboard and Analytics',
N'Build analytics dashboards and trend reports.', 450, 6),
(N'Speech-to-Text Integration',
N'Add accurate speech transcription to an application.', 550, 7),
(N'ML Model Deployment and Monitoring',
N'Deploy a model to the cloud and monitor its performance.', 650, 10),
(N'AI Ethics Audit', N'Review an AI system for bias, privacy and compliance '
+ N'risks.', 350, 9);
GO
-- FreelancerSkill: (FreelancerID, SkillID, ProficiencyLevel, YearsExperience)
INSERT INTO FreelancerSkill (FreelancerID, SkillID, ProficiencyLevel, YearsExperience)
VALUES
(1, 1, 'Advanced', 5),
(1, 2, 'Advanced', 4),
(1, 12, 'Intermediate', 3),
(1, 5, 'Advanced', 3),
(1, 6, 'Intermediate', 2),
(2, 5, 'Expert', 6),
(2, 6, 'Advanced', 4),
(2, 9, 'Intermediate', 2),
(3, 3, 'Advanced', 4),
(3, 7, 'Advanced', 3),
(3, 8, 'Intermediate', 2),
(4, 1, 'Expert', 8),
(4, 12, 'Advanced', 6),
(4, 11, 'Advanced', 5),
(4, 2, 'Advanced', 6),
(5, 9, 'Expert', 3),
(5, 10, 'Advanced', 2),
(6, 13, 'Advanced', 4),
(6, 4, 'Intermediate', 2),
(6, 5, 'Intermediate', 2),
(7, 7, 'Expert', 5),
(7, 8, 'Advanced', 4),
(7, 3, 'Intermediate', 2),
(8, 10, 'Expert', 4),
(8, 4, 'Advanced', 4),
(8, 9, 'Advanced', 3),
(9, 11, 'Advanced', 4),
(9, 14, 'Advanced', 3),
(9, 12, 'Intermediate', 3),
(10, 11, 'Intermediate', 2),
(10, 14, 'Beginner', 1);
GO
-- FreelancerService: rate must be at least 50% of the service BaseFee (see
-- trg_FreelancerService_CheckRate)
INSERT INTO FreelancerService (FreelancerID, ServiceID, ServiceRate, Availability)
VALUES
(1, 1, 650, 'Available'),
(1, 4, 480, 'Busy'),
(2, 3, 720, 'Available'),
(2, 4, 520, 'Available'),
(3, 5, 880, 'Available'),
(3, 6, 1050, 'Busy'),
(4, 1, 780, 'Available'),
(4, 9, 560, 'Available'),
(5, 7, 1300, 'Available'),
(5, 8, 1500, 'Busy'),
(6, 10, 700, 'Available'),
(6, 3, 650, 'Available'),
(7, 5, 840, 'Available'),
(7, 6, 1100, 'Available'),
(8, 8, 1600, 'Available'),
(8, 7, 1250, 'Available'),
(9, 11, 800, 'Available'),
(9, 9, 520, 'Unavailable'),
(10, 9, 480, 'Available'),
(10, 11, 600, 'Available');
GO 
-- ==== FILE: 03C_sample_projects.sql ====
-- 03C: Sample data for Module C (Projects and proposals)
USE AIFreelanceDB;
GO

SET NOCOUNT ON;
GO

-- Project: Projects 1-6 completed, 7-8 in progress, 9-10 assigned, 11-13 open, 14 cancelled
INSERT INTO Project (ClientID, ServiceID, Title, Description, Budget, Deadline, PostedDate, ProjectStatus)
VALUES
(1, 3,  N'Customer Support Chatbot for Retail App', N'A chatbot that answers order and delivery questions inside our mobile app.', 1800, '2026-04-30', '2026-03-02', 'Completed'),
(2, 5,  N'Crop Disease Image Classifier',           N'Classify photos of leaves to identify common crop diseases.', 2500, '2026-05-15', '2026-03-10', 'Completed'),
(4, 4,  N'Patient Feedback Sentiment Analysis',     N'Analyse patient survey comments and report satisfaction themes.', 1200, '2026-05-30', '2026-04-01', 'Completed'),
(5, 9,  N'Sales Analytics Dashboard',               N'A dashboard showing sales trends by store, product and month.', 1500, '2026-06-10', '2026-04-12', 'Completed'),
(7, 7,  N'AI Lesson Plan Generator',                N'A tool that drafts lesson plans from a topic and grade level.', 3200, '2026-07-15', '2026-05-03', 'Completed'),
(8, 1,  N'Credit Risk Prediction Model',            N'A model that estimates the risk of default for small loans.', 4000, '2026-08-01', '2026-05-20', 'Completed'),
(3, 10, N'Lecture Transcription Tool',              N'Transcribe recorded lectures into searchable text.', 1600, '2026-12-15', '2026-08-05', 'In Progress'),
(9, 6,  N'Warehouse Package Detection',             N'Detect and count packages on warehouse shelves from camera images.', 3800, '2027-01-20', '2026-08-18', 'In Progress'),
(6, 8,  N'Fine-Tuned Legal Summariser',             N'Fine-tune a language model to summarise legal documents.', 5000, '2027-02-28', '2026-10-20', 'Assigned'),
(10, 11, N'Model Deployment on Cloud',              N'Deploy an existing forecasting model to the cloud with monitoring.', 2200, '2027-01-31', '2026-11-02', 'Assigned'),
(1, 2,  N'Defect Detection Neural Network',         N'Train a neural network to detect defects on product photos.', 3000, '2027-03-15', '2026-11-10', 'Open'),
(2, 12, N'AI Ethics Review for Crop Advisory',      N'Review our advisory model for bias and data privacy risks.', 900, '2027-01-10', '2026-11-15', 'Open'),
(4, 1,  N'Hospital Readmission Predictor',          N'Predict which patients are likely to be readmitted within 30 days.', 4500, '2027-04-05', '2026-11-18', 'Open'),
(6, 3,  N'Study Buddy Chatbot',                     N'A chatbot that helps students revise for exams.', 1100, '2026-10-31', '2026-09-01', 'Cancelled');
GO

INSERT INTO ProjectRequirement (ProjectID, SkillID, MinProficiency, Details)
VALUES
(1, 5,  'Intermediate', N'Intent detection for support questions'),
(1, 9,  'Intermediate', N'Prompt design for friendly replies'),
(2, 3,  'Advanced',     N'CNN trained on leaf photographs'),
(2, 7,  'Intermediate', N'Segment leaf from background'),
(3, 5,  'Advanced',     N'Positive, neutral and negative classes'),
(3, 6,  'Intermediate', N'Extract named departments and doctors'),
(4, 11, 'Advanced',     N'Interactive charts per store'),
(4, 12, 'Intermediate', N'Simple monthly sales forecast'),
(5, 9,  'Advanced',     N'Prompt templates for lesson plans'),
(5, 10, 'Intermediate', N'Adapt tone to grade level'),
(6, 1,  'Expert',       N'Gradient boosting or similar'),
(6, 2,  'Advanced',     N'Credit history features'),
(6, 12, 'Intermediate', N'Risk score reporting'),
(7, 13, 'Advanced',     N'Accent-tolerant transcription'),
(7, 4,  'Intermediate', N'Transformer-based model preferred'),
(8, 8,  'Advanced',     N'Detect boxes on shelves'),
(8, 3,  'Intermediate', N'Use pretrained CNN backbone'),
(9, 10, 'Expert',       N'Domain adaptation on legal text'),
(9, 4,  'Advanced',     N'Long-document handling'),
(9, 9,  'Advanced',     N'Evaluation prompts'),
(10, 14, 'Advanced',    N'Cloud deployment with monitoring'),
(11, 3, 'Advanced',     N'Small defect detection'),
(11, 4, 'Intermediate', N'Optional attention-based model'),
(12, 1, 'Intermediate', N'Understanding of bias in tabular models'),
(13, 1, 'Advanced',     N'Tabular health data'),
(13, 12, 'Advanced',    N'Calibrated probabilities'),
(14, 9, 'Beginner',     N'Conversation flow design');
GO

-- Proposal: Exactly one Accepted proposal for each of projects 1-10
INSERT INTO Proposal (ProjectID, FreelancerID, ProposedAmount, EstimatedDays, CoverLetter, SubmittedDate, ProposalStatus)
VALUES
(1, 2,  1700, 30,  N'I have built several support chatbots and can deliver in a month.', '2026-03-05', 'Accepted'),
(1, 1,  1900, 35,  N'I can build the intent model and test it with your data.', '2026-03-04', 'Rejected'),
(2, 3,  2400, 45,  N'Plant imaging is my specialty and I have a suitable dataset.', '2026-03-14', 'Accepted'),
(2, 7,  2600, 40,  N'I can deliver a segmentation plus classification pipeline.', '2026-03-15', 'Rejected'),
(3, 1,  1100, 28,  N'I will train and validate a sentiment model on your survey data.', '2026-04-03', 'Accepted'),
(3, 9,  1250, 30,  N'I can build the classifier and a short report.', '2026-04-05', 'Rejected'),
(4, 4,  1400, 35,  N'I will deliver an interactive dashboard with forecasting.', '2026-04-15', 'Accepted'),
(4, 10, 1550, 40,  N'I can build the dashboard with simple charts.', '2026-04-16', 'Rejected'),
(5, 5,  3000, 60,  N'I have shipped similar generative tools for education.', '2026-05-06', 'Accepted'),
(5, 8,  3300, 55,  N'I can fine-tune a model for lesson plan structure.', '2026-05-08', 'Rejected'),
(6, 4,  3900, 70,  N'I have built credit risk models for two banks.', '2026-05-23', 'Accepted'),
(6, 9,  4200, 75,  N'I can build and deploy the scoring model.', '2026-05-24', 'Rejected'),
(7, 6,  1500, 50,  N'Speech recognition for varied accents is my main work.', '2026-08-08', 'Accepted'),
(7, 2,  1700, 55,  N'I can combine transcription with search indexing.', '2026-08-09', 'Rejected'),
(8, 7,  3700, 90,  N'I built a shelf detection system for a logistics firm.', '2026-08-22', 'Accepted'),
(8, 3,  3900, 85,  N'I can adapt a detection model to your camera setup.', '2026-08-23', 'Rejected'),
(9, 8,  4800, 100, N'I have fine-tuned models on legal and financial text.', '2026-10-24', 'Accepted'),
(9, 5,  5200, 110, N'I can design the evaluation prompts and tuning plan.', '2026-10-25', 'Rejected'),
(10, 9, 2100, 45,  N'I deploy models to the cloud with monitoring as standard.', '2026-11-05', 'Accepted'),
(10, 6, 2300, 50,  N'I can containerise and deploy your model.', '2026-11-06', 'Rejected'),
(11, 3, 2900, 80,  N'I can train a defect detector on your product photos.', '2026-11-12', 'Pending'),
(11, 7, 3100, 75,  N'I will build and evaluate a detection network.', '2026-11-13', 'Pending'),
(12, 8, 850,  20,  N'I will review your model for bias and privacy risks.', '2026-11-16', 'Pending'),
(13, 4, 4400, 95,  N'I have worked with hospital data and calibrated risk models.', '2026-11-20', 'Pending'),
(13, 1, 4300, 90,  N'I can build the predictor and document its limits.', '2026-11-19', 'Withdrawn'),
(14, 2, 1050, 30,  N'I can build a revision chatbot for students.', '2026-09-03', 'Rejected'),
(13, 9, 4600, 100, N'I can build the model and deploy it for your team.', '2026-11-21', 'Pending');
GO
-- ==== FILE: 03D_sample_payments.sql ====
-- 03D: Sample data for Module D (Assignments and payments)
USE AIFreelanceDB;
GO

SET NOCOUNT ON;
GO

-- Assignment: Assignments 1-6 completed and fully paid, 7-10 active
INSERT INTO Assignment (ProposalID, StartDate, EndDate, AgreedAmount, AssignmentStatus)
VALUES
(1,  '2026-03-08', '2026-04-20', 1700, 'Completed'),
(3,  '2026-03-18', '2026-05-10', 2400, 'Completed'),
(5,  '2026-04-06', '2026-05-25', 1100, 'Completed'),
(7,  '2026-04-18', '2026-06-05', 1400, 'Completed'),
(9,  '2026-05-10', '2026-07-10', 3000, 'Completed'),
(11, '2026-05-27', '2026-07-28', 3900, 'Completed'),
(13, '2026-08-12', NULL,         1500, 'Active'),
(15, '2026-08-25', NULL,         3700, 'Active'),
(17, '2026-10-28', NULL,         4800, 'Active'),
(19, '2026-11-08', NULL,         2100, 'Active');
GO

-- Payment: only rows with PaymentStatus 'Paid' count towards the amount paid
INSERT INTO Payment (AssignmentID, Amount, PaymentDate, PaymentMethod, PaymentStatus, TransactionRef)
VALUES
(1,  850,  '2026-03-10', 'Credit Card',   'Paid',     'TXN-A01-001'),
(1,  850,  '2026-04-22', 'Credit Card',   'Paid',     'TXN-A01-002'),
(2,  1200, '2026-03-20', 'Bank Transfer', 'Paid',     'TXN-A02-001'),
(2,  1200, '2026-05-12', 'Bank Transfer', 'Paid',     'TXN-A02-002'),
(3,  1100, '2026-05-27', 'Online Wallet', 'Paid',     'TXN-A03-001'),
(4,  700,  '2026-04-20', 'Credit Card',   'Paid',     'TXN-A04-001'),
(4,  700,  '2026-06-07', 'Credit Card',   'Paid',     'TXN-A04-002'),
(5,  1500, '2026-05-12', 'Bank Transfer', 'Paid',     'TXN-A05-001'),
(5,  1500, '2026-07-12', 'Bank Transfer', 'Paid',     'TXN-A05-002'),
(6,  2000, '2026-05-30', 'Bank Transfer', 'Paid',     'TXN-A06-001'),
(6,  1900, '2026-07-30', 'Bank Transfer', 'Paid',     'TXN-A06-002'),
(7,  750,  '2026-08-14', 'Online Wallet', 'Paid',     'TXN-A07-001'),
(8,  1850, '2026-08-28', 'Bank Transfer', 'Paid',     'TXN-A08-001'),
(9,  2400, '2026-11-01', 'Credit Card',   'Paid',     'TXN-A09-001'),
(10, 1050, '2026-11-12', 'Credit Card',   'Pending',  'TXN-A10-001'),
(7,  750,  '2026-11-10', 'Online Wallet', 'Failed',   'TXN-A07-002'),
(3,  150,  '2026-05-26', 'Credit Card',   'Refunded', 'TXN-A03-R01');
GO
-- ==== FILE: 03E_sample_reviews.sql ====
-- 03E: Sample data for Module E (run after 03D). Owner: Yeshika.

USE AIFreelanceDB;
GO
SET QUOTED_IDENTIFIER ON;
GO

-- Sample Reviews (12 rows)
-- ReviewerRole: 'Client' or 'Freelancer' | Rating: 1..5 | Unique (AssignmentID, ReviewerRole)
INSERT INTO Review (ReviewerRole, Rating, Comment, ReviewDate, AssignmentID)
VALUES
    ('Client',     5, 'Delivered an accurate ML forecasting model ahead of schedule.',      '2025-02-10', 1),
    ('Freelancer', 5, 'Clear project scope, prompt feedback, and smooth milestone sign-off.', '2025-02-11', 1),
    ('Client',     4, 'Clean UI components and responsive layout; minor tweaks needed.',      '2025-02-15', 2),
    ('Freelancer', 4, 'Helpful client with clear requirements throughout the build.',           '2025-02-16', 2),
    ('Client',     5, 'Strong NLP pipeline and well-documented evaluation notebook.',        '2025-02-20', 3),
    ('Freelancer', 5, 'Great communication and realistic timelines from day one.',            '2025-02-21', 3),
    ('Client',     3, 'Automated reporting script works well; documentation was brief.',      '2025-02-25', 4),
    ('Freelancer', 4, 'Collaborated smoothly and clarified edge cases quickly.',              '2025-02-26', 4),
    ('Client',     5, 'High-quality computer vision prototype with solid test coverage.',     '2025-03-02', 5),
    ('Freelancer', 5, 'Very organized feedback and timely approvals on deliverables.',        '2025-03-03', 5),
    ('Client',     4, 'Reliable API integration and clear deployment instructions.',          '2025-03-08', 6),
    ('Freelancer', 4, 'Constructive reviews and easy working relationship.',                  '2025-03-09', 6);
GO

-- Sample Complaints (10 rows)
-- RaisedByRole: 'Client' or 'Freelancer'
-- ComplaintStatus: 'Open', 'Under Review', 'Resolved', 'Closed'
-- DateResolved: NULL or >= DateRaised
INSERT INTO Complaint (RaisedByRole, Description, ComplaintStatus, DateRaised, DateResolved, AssignmentID, StaffID)
VALUES
    ('Client',     'Initial model weights missed the agreed accuracy benchmark.',             'Resolved',     '2025-02-05', '2025-02-09', 1, 1),
    ('Freelancer', 'Extra dashboard revisions requested beyond the original brief.',         'Closed',       '2025-02-12', '2025-02-14', 2, 2),
    ('Client',     'Dataset preprocessing script threw an error on missing values.',      'Resolved',     '2025-02-18', '2025-02-20', 3, 1),
    ('Freelancer', 'Delayed response on sample test data needed for verification.',         'Under Review', '2025-02-22', NULL,         4, 3),
    ('Client',     'Staging demo link was temporarily unavailable during review.',          'Resolved',     '2025-02-27', '2025-02-28', 5, 2),
    ('Freelancer', 'Scope change added two extra endpoints without timeline adjustment.',   'Open',         '2025-03-01', NULL,         6, NULL),
    ('Client',     'Latency spike observed under concurrent test requests.',               'Under Review', '2025-03-04', NULL,         7, 4),
    ('Freelancer', 'Unclear acceptance criteria for edge-case validation.',               'Open',         '2025-03-06', NULL,         8, NULL),
    ('Client',     'Missing setup notes for running the local evaluation container.',       'Closed',       '2025-03-10', '2025-03-12', 9, 3),
    ('Freelancer', 'Repeated requests for minor formatting changes after sign-off.',       'Open',         '2025-03-11', NULL,         10, NULL);
GO




-- ==== FILE: 04A_objects_accounts.sql ====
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
-- ==== FILE: 04B_objects_catalogue.sql ====
-- 04B: Views, functions, procedures and trigger for Module B (run after all 03 files). Owner: Onadi. 

-- 04B: Views, functions, procedures and trigger for Module B
USE AIFreelanceDB;
GO

-- ============================ VIEWS ============================

CREATE OR ALTER VIEW vw_FreelancerSkills AS
SELECT f.FreelancerID, f.FirstName + N' ' + f.LastName AS FreelancerName,
       k.SkillID, k.SkillName, c.CategoryName, fs.ProficiencyLevel, fs.YearsExperience
FROM FreelancerSkill fs
JOIN Freelancer f ON f.FreelancerID = fs.FreelancerID
JOIN AISkill k ON k.SkillID = fs.SkillID
JOIN AICategory c ON c.CategoryID = k.CategoryID;
GO

CREATE OR ALTER VIEW vw_ServiceDemand AS
SELECT s.ServiceID, s.ServiceName, c.CategoryName,
       COUNT(p.ProjectID) AS ProjectCount,
       ISNULL(SUM(p.Budget), 0) AS TotalBudget
FROM AIService s
JOIN AICategory c ON c.CategoryID = s.CategoryID
LEFT JOIN Project p ON p.ServiceID = s.ServiceID
GROUP BY s.ServiceID, s.ServiceName, c.CategoryName;
GO

-- ============================ FUNCTION ============================

CREATE OR ALTER FUNCTION fn_CountFreelancersBySkill (@SkillID INT)
RETURNS INT
AS
BEGIN
    DECLARE @Total INT;
    SELECT @Total = COUNT(*)
    FROM FreelancerSkill
    WHERE SkillID = @SkillID;

    RETURN @Total;
END;
GO

-- ============================ PROCEDURES ============================

CREATE OR ALTER PROCEDURE sp_AddFreelancerSkill
    @FreelancerID INT,
    @SkillID INT,
    @ProficiencyLevel VARCHAR(15),
    @YearsExperience DECIMAL(4,1) = 0
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF EXISTS (
            SELECT 1
            FROM FreelancerSkill
            WHERE FreelancerID = @FreelancerID
              AND SkillID = @SkillID
        )
            UPDATE FreelancerSkill
            SET ProficiencyLevel = @ProficiencyLevel,
                YearsExperience = @YearsExperience
            WHERE FreelancerID = @FreelancerID
              AND SkillID = @SkillID;
        ELSE
            INSERT INTO FreelancerSkill
                (FreelancerID, SkillID, ProficiencyLevel, YearsExperience)
            VALUES
                (@FreelancerID, @SkillID, @ProficiencyLevel, @YearsExperience);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_AddFreelancerService
    @FreelancerID INT,
    @ServiceID INT,
    @ServiceRate DECIMAL(10,2),
    @Availability VARCHAR(15) = 'Available'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF EXISTS (
            SELECT 1
            FROM FreelancerService
            WHERE FreelancerID = @FreelancerID
              AND ServiceID = @ServiceID
        )
            UPDATE FreelancerService
            SET ServiceRate = @ServiceRate,
                Availability = @Availability
            WHERE FreelancerID = @FreelancerID
              AND ServiceID = @ServiceID;
        ELSE
            INSERT INTO FreelancerService
                (FreelancerID, ServiceID, ServiceRate, Availability)
            VALUES
                (@FreelancerID, @ServiceID, @ServiceRate, @Availability);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- ============================ TRIGGER ============================

CREATE OR ALTER TRIGGER trg_FreelancerService_CheckRate
ON FreelancerService
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN AIService s ON s.ServiceID = i.ServiceID
        WHERE i.ServiceRate < s.BaseFee * 0.5
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50004, 'The service rate cannot be below 50 percent of the service base fee.', 1;
    END
END;
GO

-- ==== FILE: 04C_objects_projects.sql ====
-- 04C: Views, functions, procedures and triggers for Module C (Projects and proposals)
USE AIFreelanceDB;
GO

-- FUNCTIONS
CREATE OR ALTER FUNCTION fn_ProposalCount (@ProjectID INT)
RETURNS INT
AS
BEGIN
    DECLARE @Total INT;
    SELECT @Total = COUNT(*) FROM Proposal WHERE ProjectID = @ProjectID;
    RETURN @Total;
END;
GO

CREATE OR ALTER FUNCTION fn_GetProjectRequirements (@ProjectID INT)
RETURNS TABLE
AS
RETURN
(
    SELECT k.SkillID, k.SkillName, pr.MinProficiency, pr.Details
    FROM ProjectRequirement pr
    JOIN AISkill k ON k.SkillID = pr.SkillID
    WHERE pr.ProjectID = @ProjectID
);
GO

-- VIEWS
CREATE OR ALTER VIEW vw_OpenProjects AS
SELECT p.ProjectID, p.Title, p.Description, p.Budget, p.Deadline, p.PostedDate,
       COALESCE(c.OrganizationName, c.ContactName) AS ClientName,
       s.ServiceName, cat.CategoryName,
       dbo.fn_ProposalCount(p.ProjectID) AS ProposalCount
FROM Project p
JOIN Client c ON c.ClientID = p.ClientID
JOIN AIService s ON s.ServiceID = p.ServiceID
JOIN AICategory cat ON cat.CategoryID = s.CategoryID
WHERE p.ProjectStatus = 'Open';
GO

CREATE OR ALTER VIEW vw_ProjectStatusSummary AS
SELECT ProjectStatus, COUNT(*) AS ProjectCount, SUM(Budget) AS TotalBudget
FROM Project
GROUP BY ProjectStatus;
GO

-- PROCEDURES
CREATE OR ALTER PROCEDURE sp_PostProject
    @ClientID INT,
    @ServiceID INT,
    @Title NVARCHAR(150),
    @Description NVARCHAR(2000),
    @Budget DECIMAL(10,2),
    @Deadline DATE,
    @NewProjectID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        INSERT INTO Project (ClientID, ServiceID, Title, Description, Budget, Deadline)
        VALUES (@ClientID, @ServiceID, @Title, @Description, @Budget, @Deadline);
        SET @NewProjectID = SCOPE_IDENTITY();
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_AddProjectRequirement
    @ProjectID INT,
    @SkillID INT,
    @MinProficiency VARCHAR(15),
    @Details NVARCHAR(300) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM ProjectRequirement WHERE ProjectID = @ProjectID AND SkillID = @SkillID)
            UPDATE ProjectRequirement
            SET MinProficiency = @MinProficiency, Details = @Details
            WHERE ProjectID = @ProjectID AND SkillID = @SkillID;
        ELSE
            INSERT INTO ProjectRequirement (ProjectID, SkillID, MinProficiency, Details)
            VALUES (@ProjectID, @SkillID, @MinProficiency, @Details);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_SubmitProposal
    @ProjectID INT,
    @FreelancerID INT,
    @ProposedAmount DECIMAL(10,2),
    @EstimatedDays INT,
    @CoverLetter NVARCHAR(2000) = NULL,
    @NewProposalID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        INSERT INTO Proposal (ProjectID, FreelancerID, ProposedAmount, EstimatedDays, CoverLetter)
        VALUES (@ProjectID, @FreelancerID, @ProposedAmount, @EstimatedDays, @CoverLetter);
        SET @NewProposalID = SCOPE_IDENTITY();
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_AcceptProposal
    @ProposalID INT,
    @NewAssignmentID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @ProjectID INT, @Amount DECIMAL(10,2), @ProposalStatus VARCHAR(15), @ProjectStatus VARCHAR(15);

        SELECT @ProjectID = ProjectID, @Amount = ProposedAmount, @ProposalStatus = ProposalStatus
        FROM Proposal
        WHERE ProposalID = @ProposalID;

        IF @ProjectID IS NULL
        BEGIN
            THROW 50020, 'That proposal does not exist.', 1;
        END

        SELECT @ProjectStatus = ProjectStatus FROM Project WHERE ProjectID = @ProjectID;

        IF @ProposalStatus <> 'Pending'
        BEGIN
            THROW 50021, 'Only a pending proposal can be accepted.', 1;
        END

        IF @ProjectStatus <> 'Open'
        BEGIN
            THROW 50022, 'The project is no longer open.', 1;
        END

        UPDATE Proposal SET ProposalStatus = 'Accepted' WHERE ProposalID = @ProposalID;
        UPDATE Proposal SET ProposalStatus = 'Rejected'
        WHERE ProjectID = @ProjectID AND ProposalID <> @ProposalID AND ProposalStatus = 'Pending';

        UPDATE Project SET ProjectStatus = 'Assigned' WHERE ProjectID = @ProjectID;

        INSERT INTO Assignment (StartDate, AgreedAmount, AssignmentStatus, ProposalID)
        VALUES (CAST(GETDATE() AS DATE), @Amount, 'Active', @ProposalID);
        SET @NewAssignmentID = SCOPE_IDENTITY();

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- TRIGGER
CREATE OR ALTER TRIGGER trg_Proposal_ProjectMustBeOpen
ON Proposal
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1
               FROM inserted i
               JOIN Project p ON p.ProjectID = i.ProjectID
               WHERE p.ProjectStatus <> 'Open')
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50005, 'Proposals can only be submitted for projects that are Open.', 1;
    END
END;
GO
-- ==== FILE: 04D_objects_payments.sql ====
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
-- ==== FILE: 04E_objects_reviews.sql ====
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



-- ==== FILE: 05_indexes.sql ====
-- 05: Indexes on columns that are searched or joined often
USE AIFreelanceDB;
GO

CREATE INDEX IX_UserAccount_Role         ON UserAccount (Role);
CREATE INDEX IX_AISkill_Category         ON AISkill (CategoryID);
CREATE INDEX IX_AIService_Category       ON AIService (CategoryID);
CREATE INDEX IX_FreelancerSkill_Skill    ON FreelancerSkill (SkillID);
CREATE INDEX IX_FreelancerService_Svc    ON FreelancerService (ServiceID);
CREATE INDEX IX_Project_Client           ON Project (ClientID);
CREATE INDEX IX_Project_Service          ON Project (ServiceID);
CREATE INDEX IX_Project_Status           ON Project (ProjectStatus) INCLUDE (Budget, Deadline);
CREATE INDEX IX_ProjectRequirement_Skill ON ProjectRequirement (SkillID);
CREATE INDEX IX_Proposal_Freelancer      ON Proposal (FreelancerID);
CREATE INDEX IX_Proposal_Status          ON Proposal (ProposalStatus);
CREATE INDEX IX_Payment_Assignment       ON Payment (AssignmentID, PaymentStatus) INCLUDE (Amount, PaymentDate);
CREATE INDEX IX_Complaint_Assignment     ON Complaint (AssignmentID);
CREATE INDEX IX_Complaint_Staff          ON Complaint (StaffID);
CREATE INDEX IX_Complaint_Status         ON Complaint (ComplaintStatus);
GO
