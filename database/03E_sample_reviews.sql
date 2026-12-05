-- 03E: Sample data for Module E (run after 03D). Owner: Yeshika.

USE AIFreelanceDB;
GO
SET QUOTED_IDENTIFIER ON;
GO

-- Sample Reviews (12 rows)
-- ReviewerRole: 'Client' or 'Freelancer' | Rating: 1..5 | Unique (AssignmentID, ReviewerRole)
INSERT INTO Review (ReviewerRole, Rating, Comment, ReviewDate, AssignmentID)
VALUES
    ('Client',     5, 'Delivered an accurate ML forecasting model ahead of schedule.',      '2025-02-10', 1),
    ('Freelancer', 5, 'Clear project scope, prompt feedback, and smooth milestone sign-off.', '2025-02-11', 1),
    ('Client',     4, 'Clean UI components and responsive layout; minor tweaks needed.',      '2025-02-15', 2),
    ('Freelancer', 4, 'Helpful client with clear requirements throughout the build.',           '2025-02-16', 2),
    ('Client',     5, 'Strong NLP pipeline and well-documented evaluation notebook.',        '2025-02-20', 3),
    ('Freelancer', 5, 'Great communication and realistic timelines from day one.',            '2025-02-21', 3),
    ('Client',     3, 'Automated reporting script works well; documentation was brief.',      '2025-02-25', 4),
    ('Freelancer', 4, 'Collaborated smoothly and clarified edge cases quickly.',              '2025-02-26', 4),
    ('Client',     5, 'High-quality computer vision prototype with solid test coverage.',     '2025-03-02', 5),
    ('Freelancer', 5, 'Very organized feedback and timely approvals on deliverables.',        '2025-03-03', 5),
    ('Client',     4, 'Reliable API integration and clear deployment instructions.',          '2025-03-08', 6),
    ('Freelancer', 4, 'Constructive reviews and easy working relationship.',                  '2025-03-09', 6);
GO

-- Sample Complaints (10 rows)
-- RaisedByRole: 'Client' or 'Freelancer'
-- ComplaintStatus: 'Open', 'Under Review', 'Resolved', 'Closed'
-- DateResolved: NULL or >= DateRaised
INSERT INTO Complaint (RaisedByRole, Description, ComplaintStatus, DateRaised, DateResolved, AssignmentID, StaffID)
VALUES
    ('Client',     'Initial model weights missed the agreed accuracy benchmark.',             'Resolved',     '2025-02-05', '2025-02-09', 1, 1),
    ('Freelancer', 'Extra dashboard revisions requested beyond the original brief.',         'Closed',       '2025-02-12', '2025-02-14', 2, 2),
    ('Client',     'Dataset preprocessing script threw an error on missing values.',      'Resolved',     '2025-02-18', '2025-02-20', 3, 1),
    ('Freelancer', 'Delayed response on sample test data needed for verification.',         'Under Review', '2025-02-22', NULL,         4, 3),
    ('Client',     'Staging demo link was temporarily unavailable during review.',          'Resolved',     '2025-02-27', '2025-02-28', 5, 2),
    ('Freelancer', 'Scope change added two extra endpoints without timeline adjustment.',   'Open',         '2025-03-01', NULL,         6, NULL),
    ('Client',     'Latency spike observed under concurrent test requests.',               'Under Review', '2025-03-04', NULL,         7, 4),
    ('Freelancer', 'Unclear acceptance criteria for edge-case validation.',               'Open',         '2025-03-06', NULL,         8, NULL),
    ('Client',     'Missing setup notes for running the local evaluation container.',       'Closed',       '2025-03-10', '2025-03-12', 9, 3),
    ('Freelancer', 'Repeated requests for minor formatting changes after sign-off.',       'Open',         '2025-03-11', NULL,         10, NULL);
GO



