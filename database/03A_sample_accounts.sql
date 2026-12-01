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