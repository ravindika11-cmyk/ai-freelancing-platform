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