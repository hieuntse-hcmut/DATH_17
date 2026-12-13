ALTER TABLE users ADD COLUMN session_version BIGINT NOT NULL DEFAULT 0;

-- One record per student, course and day. Grading an abandoned attempt is not activity.
CREATE TABLE quiz_activity_days (
    student_id BIGINT NOT NULL,
    course_id BIGINT NOT NULL,
    activity_date DATE NOT NULL,
    PRIMARY KEY (student_id, course_id, activity_date),
    FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
);

INSERT INTO quiz_activity_days(student_id, course_id, activity_date)
SELECT DISTINCT t.student_id, a.course_id, DATE(t.start_time)
FROM assessment_attempts t JOIN assessments a ON a.id = t.assessment_id;
