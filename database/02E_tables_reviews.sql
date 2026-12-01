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