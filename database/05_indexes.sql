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