-- Lecturer-created courses are reviewed by an administrator before publication.
ALTER TABLE courses DROP CHECK chk_courses_publication_state;
ALTER TABLE courses
    ADD CONSTRAINT chk_courses_publication_state
        CHECK (publication_state IN ('DRAFT', 'PENDING_REVIEW', 'PUBLISHED', 'ARCHIVED'));

ALTER TABLE courses ADD COLUMN review_note TEXT NULL AFTER is_enrollment_open;
