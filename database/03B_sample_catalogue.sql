-- 03B: Sample data for Module B (run after 03A). Owner: Onadi. 
-- 03B: Sample data for Module B (Catalogue and skills)
USE AIFreelanceDB;
GO
SET NOCOUNT ON;
GO
INSERT INTO AICategory (CategoryName, Description)
VALUES
(N'Machine Learning', N'Models that learn patterns from data to predict or '
+ N'classify.'),
(N'Deep Learning', N'Neural network methods for complex data such as images, '
+ N'text and audio.'),
(N'Natural Language Processing', N'Understanding and generating human language.'),
(N'Computer Vision', N'Extracting meaning from images and video.'),
(N'Generative AI', N'Systems that create text, images or other content.'),
(N'Data Analytics', N'Turning data into insight through analysis and visualisation.'),
(N'Speech and Audio AI', N'Speech recognition, synthesis and audio analysis.'),
(N'Robotics and Automation', N'AI for robots and automated processes.'),
(N'AI Ethics and Governance', N'Fairness, privacy and risk review of AI systems.'),
(N'MLOps and Deployment', N'Deploying, monitoring and maintaining models in '
+ N'production.');
GO
INSERT INTO AISkill (SkillName, Description, CategoryID)
VALUES
(N'Supervised Learning', N'Skill in supervised learning.', 1),
(N'Feature Engineering', N'Skill in feature engineering.', 1),
(N'Convolutional Neural Networks', N'Skill in convolutional neural networks.', 2),
(N'Transformer Models', N'Skill in transformer models.', 2),
(N'Text Classification', N'Skill in text classification.', 3),
(N'Named Entity Recognition', N'Skill in named entity recognition.', 3),
(N'Image Segmentation', N'Skill in image segmentation.', 4),
(N'Object Detection', N'Skill in object detection.', 4),
(N'Prompt Engineering', N'Skill in prompt engineering.', 5),
(N'LLM Fine-Tuning', N'Skill in llm fine-tuning.', 5),
(N'Data Visualization', N'Skill in data visualization.', 6),
(N'Predictive Analytics', N'Skill in predictive analytics.', 6),
(N'Speech Recognition', N'Skill in speech recognition.', 7),
(N'Model Deployment', N'Skill in model deployment.', 10);
GO
INSERT INTO AIService (ServiceName, Description, BaseFee, CategoryID)
VALUES
(N'Custom ML Model Development',
N'Design, train and validate a machine learning model for '
+ N'a business problem.', 500, 1),
(N'Neural Network Training', N'Train and tune a deep learning model on client data.',
800, 2),
(N'Chatbot Development', N'Build a conversational assistant for support or sales.',
600, 3),
(N'Sentiment Analysis Solution',
N'Classify opinions in reviews, surveys or social posts.', 400, 3),
(N'Image Classification System', N'Train a model that labels images into categories.',
700, 4),
(N'Object Detection Pipeline',
N'Detect and locate objects in images or video streams.', 900, 4),
(N'Generative AI Content Tool', N'Create a tool that generates text or images for a '
+ N'workflow.', 1000, 5),                                                                                                                           (N'LLM Fine-Tuning Service', N'Adapt a language model to a specialised domain.', 1200,
5),
(N'Business Dashboard and Analytics',
N'Build analytics dashboards and trend reports.', 450, 6),
(N'Speech-to-Text Integration',
N'Add accurate speech transcription to an application.', 550, 7),
(N'ML Model Deployment and Monitoring',
N'Deploy a model to the cloud and monitor its performance.', 650, 10),
(N'AI Ethics Audit', N'Review an AI system for bias, privacy and compliance '
+ N'risks.', 350, 9);
GO
-- FreelancerSkill: (FreelancerID, SkillID, ProficiencyLevel, YearsExperience)
INSERT INTO FreelancerSkill (FreelancerID, SkillID, ProficiencyLevel, YearsExperience)
VALUES
(1, 1, 'Advanced', 5),
(1, 2, 'Advanced', 4),
(1, 12, 'Intermediate', 3),
(1, 5, 'Advanced', 3),
(1, 6, 'Intermediate', 2),
(2, 5, 'Expert', 6),
(2, 6, 'Advanced', 4),
(2, 9, 'Intermediate', 2),
(3, 3, 'Advanced', 4),
(3, 7, 'Advanced', 3),
(3, 8, 'Intermediate', 2),
(4, 1, 'Expert', 8),
(4, 12, 'Advanced', 6),
(4, 11, 'Advanced', 5),
(4, 2, 'Advanced', 6),
(5, 9, 'Expert', 3),
(5, 10, 'Advanced', 2),
(6, 13, 'Advanced', 4),
(6, 4, 'Intermediate', 2),
(6, 5, 'Intermediate', 2),
(7, 7, 'Expert', 5),
(7, 8, 'Advanced', 4),
(7, 3, 'Intermediate', 2),
(8, 10, 'Expert', 4),
(8, 4, 'Advanced', 4),
(8, 9, 'Advanced', 3),
(9, 11, 'Advanced', 4),
(9, 14, 'Advanced', 3),
(9, 12, 'Intermediate', 3),
(10, 11, 'Intermediate', 2),
(10, 14, 'Beginner', 1);
GO
-- FreelancerService: rate must be at least 50% of the service BaseFee (see
-- trg_FreelancerService_CheckRate)
INSERT INTO FreelancerService (FreelancerID, ServiceID, ServiceRate, Availability)
VALUES
(1, 1, 650, 'Available'),
(1, 4, 480, 'Busy'),
(2, 3, 720, 'Available'),
(2, 4, 520, 'Available'),
(3, 5, 880, 'Available'),
(3, 6, 1050, 'Busy'),
(4, 1, 780, 'Available'),
(4, 9, 560, 'Available'),
(5, 7, 1300, 'Available'),
(5, 8, 1500, 'Busy'),
(6, 10, 700, 'Available'),
(6, 3, 650, 'Available'),
(7, 5, 840, 'Available'),
(7, 6, 1100, 'Available'),
(8, 8, 1600, 'Available'),
(8, 7, 1250, 'Available'),
(9, 11, 800, 'Available'),
(9, 9, 520, 'Unavailable'),
(10, 9, 480, 'Available'),
(10, 11, 600, 'Available');
GO 