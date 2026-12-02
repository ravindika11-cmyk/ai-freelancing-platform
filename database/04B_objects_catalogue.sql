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
