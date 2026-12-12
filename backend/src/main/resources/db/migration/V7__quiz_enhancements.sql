-- Keep existing quizzes and attempts intact.
ALTER TABLE assessments
    ADD COLUMN password_hash VARCHAR(100) NULL,
    ADD COLUMN shuffle_questions BOOLEAN NOT NULL DEFAULT FALSE;
