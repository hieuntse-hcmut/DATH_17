-- OPTIONAL. Run only in a disposable/local demo database after seed_rich_demo_2026.sql.
-- Publishes *only* [DEMO26] courses and assessments and enrolls the FIRST active student.
-- Do not run in a production database; do not use this student's real grades for reports.
START TRANSACTION;
SET @demo_student = (
    SELECT id FROM users WHERE role = 'STUDENT' AND status = 'ACTIVE' ORDER BY id LIMIT 1
);
UPDATE courses SET publication_state = 'PUBLISHED', is_enrollment_open = TRUE
WHERE title LIKE '[DEMO26] %';
UPDATE assessments SET status = 'PUBLISHED'
WHERE title LIKE '[DEMO26] %'
AND course_id IN (SELECT id FROM courses WHERE title LIKE '[DEMO26] %');
INSERT INTO enrollments (student_id, course_id, status)
SELECT @demo_student, c.id, 'ACTIVE' FROM courses c
WHERE @demo_student IS NOT NULL AND c.title LIKE '[DEMO26] %'
AND NOT EXISTS (
    SELECT 1 FROM enrollments e WHERE e.student_id = @demo_student AND e.course_id = c.id
);
COMMIT;
