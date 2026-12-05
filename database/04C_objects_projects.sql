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