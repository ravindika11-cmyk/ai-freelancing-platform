-- 03C: Sample data for Module C (Projects and proposals)
USE AIFreelanceDB;
GO

SET NOCOUNT ON;
GO

-- Project: Projects 1-6 completed, 7-8 in progress, 9-10 assigned, 11-13 open, 14 cancelled
INSERT INTO Project (ClientID, ServiceID, Title, Description, Budget, Deadline, PostedDate, ProjectStatus)
VALUES
(1, 3,  N'Customer Support Chatbot for Retail App', N'A chatbot that answers order and delivery questions inside our mobile app.', 1800, '2026-04-30', '2026-03-02', 'Completed'),
(2, 5,  N'Crop Disease Image Classifier',           N'Classify photos of leaves to identify common crop diseases.', 2500, '2026-05-15', '2026-03-10', 'Completed'),
(4, 4,  N'Patient Feedback Sentiment Analysis',     N'Analyse patient survey comments and report satisfaction themes.', 1200, '2026-05-30', '2026-04-01', 'Completed'),
(5, 9,  N'Sales Analytics Dashboard',               N'A dashboard showing sales trends by store, product and month.', 1500, '2026-06-10', '2026-04-12', 'Completed'),
(7, 7,  N'AI Lesson Plan Generator',                N'A tool that drafts lesson plans from a topic and grade level.', 3200, '2026-07-15', '2026-05-03', 'Completed'),
(8, 1,  N'Credit Risk Prediction Model',            N'A model that estimates the risk of default for small loans.', 4000, '2026-08-01', '2026-05-20', 'Completed'),
(3, 10, N'Lecture Transcription Tool',              N'Transcribe recorded lectures into searchable text.', 1600, '2026-12-15', '2026-08-05', 'In Progress'),
(9, 6,  N'Warehouse Package Detection',             N'Detect and count packages on warehouse shelves from camera images.', 3800, '2027-01-20', '2026-08-18', 'In Progress'),
(6, 8,  N'Fine-Tuned Legal Summariser',             N'Fine-tune a language model to summarise legal documents.', 5000, '2027-02-28', '2026-10-20', 'Assigned'),
(10, 11, N'Model Deployment on Cloud',              N'Deploy an existing forecasting model to the cloud with monitoring.', 2200, '2027-01-31', '2026-11-02', 'Assigned'),
(1, 2,  N'Defect Detection Neural Network',         N'Train a neural network to detect defects on product photos.', 3000, '2027-03-15', '2026-11-10', 'Open'),
(2, 12, N'AI Ethics Review for Crop Advisory',      N'Review our advisory model for bias and data privacy risks.', 900, '2027-01-10', '2026-11-15', 'Open'),
(4, 1,  N'Hospital Readmission Predictor',          N'Predict which patients are likely to be readmitted within 30 days.', 4500, '2027-04-05', '2026-11-18', 'Open'),
(6, 3,  N'Study Buddy Chatbot',                     N'A chatbot that helps students revise for exams.', 1100, '2026-10-31', '2026-09-01', 'Cancelled');
GO

INSERT INTO ProjectRequirement (ProjectID, SkillID, MinProficiency, Details)
VALUES
(1, 5,  'Intermediate', N'Intent detection for support questions'),
(1, 9,  'Intermediate', N'Prompt design for friendly replies'),
(2, 3,  'Advanced',     N'CNN trained on leaf photographs'),
(2, 7,  'Intermediate', N'Segment leaf from background'),
(3, 5,  'Advanced',     N'Positive, neutral and negative classes'),
(3, 6,  'Intermediate', N'Extract named departments and doctors'),
(4, 11, 'Advanced',     N'Interactive charts per store'),
(4, 12, 'Intermediate', N'Simple monthly sales forecast'),
(5, 9,  'Advanced',     N'Prompt templates for lesson plans'),
(5, 10, 'Intermediate', N'Adapt tone to grade level'),
(6, 1,  'Expert',       N'Gradient boosting or similar'),
(6, 2,  'Advanced',     N'Credit history features'),
(6, 12, 'Intermediate', N'Risk score reporting'),
(7, 13, 'Advanced',     N'Accent-tolerant transcription'),
(7, 4,  'Intermediate', N'Transformer-based model preferred'),
(8, 8,  'Advanced',     N'Detect boxes on shelves'),
(8, 3,  'Intermediate', N'Use pretrained CNN backbone'),
(9, 10, 'Expert',       N'Domain adaptation on legal text'),
(9, 4,  'Advanced',     N'Long-document handling'),
(9, 9,  'Advanced',     N'Evaluation prompts'),
(10, 14, 'Advanced',    N'Cloud deployment with monitoring'),
(11, 3, 'Advanced',     N'Small defect detection'),
(11, 4, 'Intermediate', N'Optional attention-based model'),
(12, 1, 'Intermediate', N'Understanding of bias in tabular models'),
(13, 1, 'Advanced',     N'Tabular health data'),
(13, 12, 'Advanced',    N'Calibrated probabilities'),
(14, 9, 'Beginner',     N'Conversation flow design');
GO

-- Proposal: Exactly one Accepted proposal for each of projects 1-10
INSERT INTO Proposal (ProjectID, FreelancerID, ProposedAmount, EstimatedDays, CoverLetter, SubmittedDate, ProposalStatus)
VALUES
(1, 2,  1700, 30,  N'I have built several support chatbots and can deliver in a month.', '2026-03-05', 'Accepted'),
(1, 1,  1900, 35,  N'I can build the intent model and test it with your data.', '2026-03-04', 'Rejected'),
(2, 3,  2400, 45,  N'Plant imaging is my specialty and I have a suitable dataset.', '2026-03-14', 'Accepted'),
(2, 7,  2600, 40,  N'I can deliver a segmentation plus classification pipeline.', '2026-03-15', 'Rejected'),
(3, 1,  1100, 28,  N'I will train and validate a sentiment model on your survey data.', '2026-04-03', 'Accepted'),
(3, 9,  1250, 30,  N'I can build the classifier and a short report.', '2026-04-05', 'Rejected'),
(4, 4,  1400, 35,  N'I will deliver an interactive dashboard with forecasting.', '2026-04-15', 'Accepted'),
(4, 10, 1550, 40,  N'I can build the dashboard with simple charts.', '2026-04-16', 'Rejected'),
(5, 5,  3000, 60,  N'I have shipped similar generative tools for education.', '2026-05-06', 'Accepted'),
(5, 8,  3300, 55,  N'I can fine-tune a model for lesson plan structure.', '2026-05-08', 'Rejected'),
(6, 4,  3900, 70,  N'I have built credit risk models for two banks.', '2026-05-23', 'Accepted'),
(6, 9,  4200, 75,  N'I can build and deploy the scoring model.', '2026-05-24', 'Rejected'),
(7, 6,  1500, 50,  N'Speech recognition for varied accents is my main work.', '2026-08-08', 'Accepted'),
(7, 2,  1700, 55,  N'I can combine transcription with search indexing.', '2026-08-09', 'Rejected'),
(8, 7,  3700, 90,  N'I built a shelf detection system for a logistics firm.', '2026-08-22', 'Accepted'),
(8, 3,  3900, 85,  N'I can adapt a detection model to your camera setup.', '2026-08-23', 'Rejected'),
(9, 8,  4800, 100, N'I have fine-tuned models on legal and financial text.', '2026-10-24', 'Accepted'),
(9, 5,  5200, 110, N'I can design the evaluation prompts and tuning plan.', '2026-10-25', 'Rejected'),
(10, 9, 2100, 45,  N'I deploy models to the cloud with monitoring as standard.', '2026-11-05', 'Accepted'),
(10, 6, 2300, 50,  N'I can containerise and deploy your model.', '2026-11-06', 'Rejected'),
(11, 3, 2900, 80,  N'I can train a defect detector on your product photos.', '2026-11-12', 'Pending'),
(11, 7, 3100, 75,  N'I will build and evaluate a detection network.', '2026-11-13', 'Pending'),
(12, 8, 850,  20,  N'I will review your model for bias and privacy risks.', '2026-11-16', 'Pending'),
(13, 4, 4400, 95,  N'I have worked with hospital data and calibrated risk models.', '2026-11-20', 'Pending'),
(13, 1, 4300, 90,  N'I can build the predictor and document its limits.', '2026-11-19', 'Withdrawn'),
(14, 2, 1050, 30,  N'I can build a revision chatbot for students.', '2026-09-03', 'Rejected'),
(13, 9, 4600, 100, N'I can build the model and deploy it for your team.', '2026-11-21', 'Pending');
GO