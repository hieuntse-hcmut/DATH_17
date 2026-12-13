-- Smart Campus LMS: production-safe demonstration data for MySQL 8 / Aiven.
--
-- What this file does:
--   * adds four published, open demo courses only when they do not exist;
--   * adds chapters, lessons, materials, quizzes and enrolments only when absent;
--   * uses the first ACTIVE lecturer and student already present in the database.
--
-- What this file never does:
--   * DELETE, TRUNCATE, UPDATE existing business data, or create weak demo users.
--
-- Prerequisite: Flyway migrations through V8 must have completed. Make an Aiven
-- backup before running any SQL against a production service.

START TRANSACTION;

SET @seed_lecturer := (
    SELECT id FROM users
    WHERE role = 'LECTURER' AND status = 'ACTIVE'
    ORDER BY id
    LIMIT 1
);

SET @seed_student := (
    SELECT id FROM users
    WHERE role = 'STUDENT' AND status = 'ACTIVE'
    ORDER BY id
    LIMIT 1
);

-- Courses: names deliberately include technology keywords used by the frontend
-- cover selector. No image binaries are stored in MySQL; Vercel serves them.
INSERT INTO courses (title, description, publication_state, is_enrollment_open, created_by)
SELECT 'Lập trình Web với Spring Boot và React',
       'Xây dựng ứng dụng web hiện đại với REST API, Spring Boot và React.',
       'PUBLISHED', TRUE, @seed_lecturer
WHERE @seed_lecturer IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM courses WHERE title = 'Lập trình Web với Spring Boot và React');

INSERT INTO courses (title, description, publication_state, is_enrollment_open, created_by)
SELECT 'Cấu trúc dữ liệu và Thuật toán',
       'Nắm vững danh sách, cây, đồ thị và các kỹ thuật thiết kế thuật toán.',
       'PUBLISHED', TRUE, @seed_lecturer
WHERE @seed_lecturer IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM courses WHERE title = 'Cấu trúc dữ liệu và Thuật toán');

INSERT INTO courses (title, description, publication_state, is_enrollment_open, created_by)
SELECT 'Kiến trúc Microservices với Docker',
       'Thiết kế, đóng gói và triển khai hệ thống microservices trên cloud.',
       'PUBLISHED', TRUE, @seed_lecturer
WHERE @seed_lecturer IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM courses WHERE title = 'Kiến trúc Microservices với Docker');

INSERT INTO courses (title, description, publication_state, is_enrollment_open, created_by)
SELECT 'Cơ sở dữ liệu và SQL',
       'Mô hình quan hệ, truy vấn SQL, chỉ mục và tối ưu hóa cơ sở dữ liệu.',
       'PUBLISHED', TRUE, @seed_lecturer
WHERE @seed_lecturer IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM courses WHERE title = 'Cơ sở dữ liệu và SQL');

INSERT IGNORE INTO course_lecturers (course_id, lecturer_id)
SELECT c.id, @seed_lecturer
FROM courses c
WHERE @seed_lecturer IS NOT NULL
  AND c.title IN (
      'Lập trình Web với Spring Boot và React',
      'Cấu trúc dữ liệu và Thuật toán',
      'Kiến trúc Microservices với Docker',
      'Cơ sở dữ liệu và SQL'
  );

INSERT IGNORE INTO enrollments (student_id, course_id, status)
SELECT @seed_student, c.id, 'ACTIVE'
FROM courses c
WHERE @seed_student IS NOT NULL
  AND c.title IN (
      'Lập trình Web với Spring Boot và React',
      'Cấu trúc dữ liệu và Thuật toán',
      'Kiến trúc Microservices với Docker',
      'Cơ sở dữ liệu và SQL'
  );

-- A compact but complete learning path for every course.
INSERT IGNORE INTO chapters (course_id, title, order_index)
SELECT id, 'Khởi động', 0 FROM courses
WHERE title IN (
    'Lập trình Web với Spring Boot và React',
    'Cấu trúc dữ liệu và Thuật toán',
    'Kiến trúc Microservices với Docker',
    'Cơ sở dữ liệu và SQL'
);

INSERT IGNORE INTO chapters (course_id, title, order_index)
SELECT id, 'Thực hành', 1 FROM courses
WHERE title IN (
    'Lập trình Web với Spring Boot và React',
    'Cấu trúc dữ liệu và Thuật toán',
    'Kiến trúc Microservices với Docker',
    'Cơ sở dữ liệu và SQL'
);

INSERT IGNORE INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Tổng quan môn học', 0, 480
FROM chapters ch
JOIN courses c ON c.id = ch.course_id
WHERE ch.title = 'Khởi động'
  AND c.title IN (
      'Lập trình Web với Spring Boot và React',
      'Cấu trúc dữ liệu và Thuật toán',
      'Kiến trúc Microservices với Docker',
      'Cơ sở dữ liệu và SQL'
  );

INSERT IGNORE INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Kiến thức nền tảng', 1, 600
FROM chapters ch
JOIN courses c ON c.id = ch.course_id
WHERE ch.title = 'Khởi động'
  AND c.title IN (
      'Lập trình Web với Spring Boot và React',
      'Cấu trúc dữ liệu và Thuật toán',
      'Kiến trúc Microservices với Docker',
      'Cơ sở dữ liệu và SQL'
  );

INSERT IGNORE INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Bài tập ứng dụng', 0, NULL
FROM chapters ch
JOIN courses c ON c.id = ch.course_id
WHERE ch.title = 'Thực hành'
  AND c.title IN (
      'Lập trình Web với Spring Boot và React',
      'Cấu trúc dữ liệu và Thuật toán',
      'Kiến trúc Microservices với Docker',
      'Cơ sở dữ liệu và SQL'
  );

INSERT INTO learning_materials (lesson_id, title, file_url, file_type)
SELECT l.id, CONCAT('Tài liệu: ', l.title),
       'https://www.example.com/', 'TEXT'
FROM lessons l
JOIN chapters ch ON ch.id = l.chapter_id
JOIN courses c ON c.id = ch.course_id
WHERE c.title IN (
    'Lập trình Web với Spring Boot và React',
    'Cấu trúc dữ liệu và Thuật toán',
    'Kiến trúc Microservices với Docker',
    'Cơ sở dữ liệu và SQL'
)
AND NOT EXISTS (
    SELECT 1 FROM learning_materials m
    WHERE m.lesson_id = l.id AND m.title = CONCAT('Tài liệu: ', l.title)
);

INSERT INTO assessments (course_id, title, status, duration_minutes, max_attempts, shuffle_questions)
SELECT c.id, 'Kiểm tra kiến thức nền tảng', 'PUBLISHED', 20, 2, TRUE
FROM courses c
WHERE c.title IN (
    'Lập trình Web với Spring Boot và React',
    'Cấu trúc dữ liệu và Thuật toán',
    'Kiến trúc Microservices với Docker',
    'Cơ sở dữ liệu và SQL'
)
AND NOT EXISTS (
    SELECT 1 FROM assessments a
    WHERE a.course_id = c.id AND a.title = 'Kiểm tra kiến thức nền tảng'
);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, 'Mục tiêu chính của bài học đầu tiên là gì?', 'SINGLE_CHOICE'
FROM courses c
WHERE c.title IN (
    'Lập trình Web với Spring Boot và React',
    'Cấu trúc dữ liệu và Thuật toán',
    'Kiến trúc Microservices với Docker',
    'Cơ sở dữ liệu và SQL'
)
AND NOT EXISTS (
    SELECT 1 FROM question_bank q
    WHERE q.course_id = c.id AND q.content = 'Mục tiêu chính của bài học đầu tiên là gì?'
);

INSERT IGNORE INTO question_options (question_id, content, is_correct, order_index)
SELECT q.id, 'Nắm được các khái niệm nền tảng', TRUE, 0
FROM question_bank q
JOIN courses c ON c.id = q.course_id
WHERE q.content = 'Mục tiêu chính của bài học đầu tiên là gì?'
  AND c.title IN (
      'Lập trình Web với Spring Boot và React',
      'Cấu trúc dữ liệu và Thuật toán',
      'Kiến trúc Microservices với Docker',
      'Cơ sở dữ liệu và SQL'
  );

INSERT IGNORE INTO question_options (question_id, content, is_correct, order_index)
SELECT q.id, 'Bỏ qua phần thực hành', FALSE, 1
FROM question_bank q
JOIN courses c ON c.id = q.course_id
WHERE q.content = 'Mục tiêu chính của bài học đầu tiên là gì?'
  AND c.title IN (
      'Lập trình Web với Spring Boot và React',
      'Cấu trúc dữ liệu và Thuật toán',
      'Kiến trúc Microservices với Docker',
      'Cơ sở dữ liệu và SQL'
  );

INSERT IGNORE INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, q.id, 0, 10.00
FROM assessments a
JOIN question_bank q ON q.course_id = a.course_id
WHERE a.title = 'Kiểm tra kiến thức nền tảng'
  AND q.content = 'Mục tiêu chính của bài học đầu tiên là gì?';

COMMIT;

-- Verification output. Expect 4 courses, 8 chapters, 12 lessons, 4 quizzes.
SELECT c.id, c.title, c.publication_state, c.is_enrollment_open,
       COUNT(DISTINCT ch.id) AS chapters,
       COUNT(DISTINCT l.id) AS lessons
FROM courses c
LEFT JOIN chapters ch ON ch.course_id = c.id
LEFT JOIN lessons l ON l.chapter_id = ch.id
WHERE c.title IN (
    'Lập trình Web với Spring Boot và React',
    'Cấu trúc dữ liệu và Thuật toán',
    'Kiến trúc Microservices với Docker',
    'Cơ sở dữ liệu và SQL'
)
GROUP BY c.id, c.title, c.publication_state, c.is_enrollment_open
ORDER BY c.id;
