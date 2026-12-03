-- test_B: Tests for Module B (Catalogue and skills)
USE AIFreelanceDB;
GO

-- 1. View: skills of every freelancer
SELECT * FROM vw_FreelancerSkills ORDER BY FreelancerID, SkillID;

-- 2. View: demand for each service
SELECT * FROM vw_ServiceDemand ORDER BY ProjectCount DESC, ServiceName;

-- 3. Function: how many freelancers have each skill
SELECT SkillID, SkillName,
    dbo.fn_CountFreelancersBySkill(SkillID) AS Freelancers
FROM AISkill
ORDER BY Freelancers DESC;

-- 4. Procedure: INSERT, then UPDATE of the same skill
BEGIN TRANSACTION;

EXEC sp_AddFreelancerSkill
    @FreelancerID = 10,
    @SkillID = 5,
    @ProficiencyLevel = 'Beginner',
    @YearsExperience = 1;

SELECT * FROM FreelancerSkill
WHERE FreelancerID = 10 AND SkillID = 5;

EXEC sp_AddFreelancerSkill
    @FreelancerID = 10,
    @SkillID = 5,
    @ProficiencyLevel = 'Intermediate',
    @YearsExperience = 2;

SELECT * FROM FreelancerSkill
WHERE FreelancerID = 10 AND SkillID = 5;

ROLLBACK TRANSACTION;

-- 5. Procedure: Add freelancer service
BEGIN TRANSACTION;

EXEC sp_AddFreelancerService
    @FreelancerID = 2,
    @ServiceID = 1,
    @ServiceRate = 600,
    @Availability = 'Available';

SELECT * FROM FreelancerService
WHERE FreelancerID = 2 AND ServiceID = 1;

ROLLBACK TRANSACTION;

-- 6. Trigger: Expected error 50004
BEGIN TRY
    EXEC sp_AddFreelancerService
        @FreelancerID = 2,
        @ServiceID = 1,
        @ServiceRate = 100;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrorNumber,
           ERROR_MESSAGE() AS ExpectedError;
END CATCH;