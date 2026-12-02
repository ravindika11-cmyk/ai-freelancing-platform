-- test_C: Tests for Module C (Projects and proposals)
USE AIFreelanceDB;
GO

-- 1. View: open projects
SELECT * FROM vw_OpenProjects ORDER BY ProjectID;

-- 2. View: projects by status
SELECT * FROM vw_ProjectStatusSummary;

-- 3. Functions: number of proposals, and the skills a project requires
SELECT dbo.fn_ProposalCount(13) AS ProposalsForProject13;
SELECT * FROM dbo.fn_GetProjectRequirements(9);

-- 4. Procedures: post a project, add a requirement, submit a proposal, accept it (rolled back afterwards)
BEGIN TRANSACTION;
DECLARE @P INT, @Q INT, @A INT;
EXEC sp_PostProject @ClientID = 1, @ServiceID = 2, @Title = N'Test project',
     @Description = N'Test description', @Budget = 1000, @Deadline = '2030-12-31', @NewProjectID = @P OUTPUT;
EXEC sp_AddProjectRequirement @ProjectID = @P, @SkillID = 3, @MinProficiency = 'Advanced',
     @Details = N'Test requirement';
EXEC sp_SubmitProposal @ProjectID = @P, @FreelancerID = 3, @ProposedAmount = 900,
     @EstimatedDays = 20, @CoverLetter = N'Test proposal', @NewProposalID = @Q OUTPUT;
SELECT * FROM Project WHERE ProjectID = @P;
SELECT * FROM dbo.fn_GetProjectRequirements(@P);
SELECT * FROM Proposal WHERE ProposalID = @Q;
EXEC sp_AcceptProposal @ProposalID = @Q, @NewAssignmentID = @A OUTPUT;
SELECT ProjectID, ProjectStatus FROM Project WHERE ProjectID = @P;
SELECT * FROM Assignment WHERE AssignmentID = @A;
ROLLBACK TRANSACTION;

-- 5. Trigger trg_Proposal_ProjectMustBeOpen. EXPECTED ERROR (50005): project 1 is Completed
DECLARE @X INT;
BEGIN TRY
    EXEC sp_SubmitProposal @ProjectID = 1, @FreelancerID = 5, @ProposedAmount = 500,
         @EstimatedDays = 10, @NewProposalID = @X OUTPUT;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ExpectedError;
END CATCH;

-- 6. EXPECTED ERROR (2627): freelancer 4 already has a proposal for project 13 (UNIQUE constraint)
DECLARE @Y INT;
BEGIN TRY
    EXEC sp_SubmitProposal @ProjectID = 13, @FreelancerID = 4, @ProposedAmount = 4000,
         @EstimatedDays = 90, @NewProposalID = @Y OUTPUT;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ExpectedError;
END CATCH;