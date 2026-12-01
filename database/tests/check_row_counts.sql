-- Run this after building the database. Every Status must say OK.
USE AIFreelanceDB;
GO

SELECT TableName, RowCnt, Expected,
       CASE WHEN RowCnt = Expected THEN 'OK' ELSE 'CHECK' END AS Status
FROM (
    SELECT 'UserAccount'        AS TableName, (SELECT COUNT(*) FROM UserAccount)        AS RowCnt, 30 AS Expected
    UNION ALL SELECT 'Freelancer',         (SELECT COUNT(*) FROM Freelancer),         10
    UNION ALL SELECT 'Client',             (SELECT COUNT(*) FROM Client),             10
    UNION ALL SELECT 'Staff',              (SELECT COUNT(*) FROM Staff),              10
    UNION ALL SELECT 'AICategory',         (SELECT COUNT(*) FROM AICategory),         10
    UNION ALL SELECT 'AISkill',            (SELECT COUNT(*) FROM AISkill),            14
    UNION ALL SELECT 'AIService',          (SELECT COUNT(*) FROM AIService),          12
    UNION ALL SELECT 'FreelancerSkill',    (SELECT COUNT(*) FROM FreelancerSkill),    31
    UNION ALL SELECT 'FreelancerService',  (SELECT COUNT(*) FROM FreelancerService),  20
    UNION ALL SELECT 'Project',            (SELECT COUNT(*) FROM Project),            14
    UNION ALL SELECT 'ProjectRequirement', (SELECT COUNT(*) FROM ProjectRequirement), 27
    UNION ALL SELECT 'Proposal',           (SELECT COUNT(*) FROM Proposal),           27
    UNION ALL SELECT 'Assignment',         (SELECT COUNT(*) FROM Assignment),         10
    UNION ALL SELECT 'Payment',            (SELECT COUNT(*) FROM Payment),            17
    UNION ALL SELECT 'Review',             (SELECT COUNT(*) FROM Review),             12
    UNION ALL SELECT 'Complaint',          (SELECT COUNT(*) FROM Complaint),          10
) AS t
ORDER BY TableName;