-- 03D: Sample data for Module D (Assignments and payments)
USE AIFreelanceDB;
GO

SET NOCOUNT ON;
GO

-- Assignment: Assignments 1-6 completed and fully paid, 7-10 active
INSERT INTO Assignment (ProposalID, StartDate, EndDate, AgreedAmount, AssignmentStatus)
VALUES
(1,  '2026-03-08', '2026-04-20', 1700, 'Completed'),
(3,  '2026-03-18', '2026-05-10', 2400, 'Completed'),
(5,  '2026-04-06', '2026-05-25', 1100, 'Completed'),
(7,  '2026-04-18', '2026-06-05', 1400, 'Completed'),
(9,  '2026-05-10', '2026-07-10', 3000, 'Completed'),
(11, '2026-05-27', '2026-07-28', 3900, 'Completed'),
(13, '2026-08-12', NULL,         1500, 'Active'),
(15, '2026-08-25', NULL,         3700, 'Active'),
(17, '2026-10-28', NULL,         4800, 'Active'),
(19, '2026-11-08', NULL,         2100, 'Active');
GO

-- Payment: only rows with PaymentStatus 'Paid' count towards the amount paid
INSERT INTO Payment (AssignmentID, Amount, PaymentDate, PaymentMethod, PaymentStatus, TransactionRef)
VALUES
(1,  850,  '2026-03-10', 'Credit Card',   'Paid',     'TXN-A01-001'),
(1,  850,  '2026-04-22', 'Credit Card',   'Paid',     'TXN-A01-002'),
(2,  1200, '2026-03-20', 'Bank Transfer', 'Paid',     'TXN-A02-001'),
(2,  1200, '2026-05-12', 'Bank Transfer', 'Paid',     'TXN-A02-002'),
(3,  1100, '2026-05-27', 'Online Wallet', 'Paid',     'TXN-A03-001'),
(4,  700,  '2026-04-20', 'Credit Card',   'Paid',     'TXN-A04-001'),
(4,  700,  '2026-06-07', 'Credit Card',   'Paid',     'TXN-A04-002'),
(5,  1500, '2026-05-12', 'Bank Transfer', 'Paid',     'TXN-A05-001'),
(5,  1500, '2026-07-12', 'Bank Transfer', 'Paid',     'TXN-A05-002'),
(6,  2000, '2026-05-30', 'Bank Transfer', 'Paid',     'TXN-A06-001'),
(6,  1900, '2026-07-30', 'Bank Transfer', 'Paid',     'TXN-A06-002'),
(7,  750,  '2026-08-14', 'Online Wallet', 'Paid',     'TXN-A07-001'),
(8,  1850, '2026-08-28', 'Bank Transfer', 'Paid',     'TXN-A08-001'),
(9,  2400, '2026-11-01', 'Credit Card',   'Paid',     'TXN-A09-001'),
(10, 1050, '2026-11-12', 'Credit Card',   'Pending',  'TXN-A10-001'),
(7,  750,  '2026-11-10', 'Online Wallet', 'Failed',   'TXN-A07-002'),
(3,  150,  '2026-05-26', 'Credit Card',   'Refunded', 'TXN-A03-R01');
GO