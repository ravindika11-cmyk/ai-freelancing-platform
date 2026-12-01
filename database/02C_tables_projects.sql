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
