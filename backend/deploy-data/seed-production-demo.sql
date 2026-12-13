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
-- Prerequisite: Flyway migrations through V4 must have completed. This version is
-- compatible with the currently deployed Aiven schema (before V5/V6). Make an Aiven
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

INSERT IGNORE INTO lessons (chapter_id, title, content_type, order_index)
SELECT ch.id, 'Tổng quan môn học', 'TEXT', 0
FROM chapters ch
JOIN courses c ON c.id = ch.course_id
WHERE ch.title = 'Khởi động'
  AND c.title IN (
      'Lập trình Web với Spring Boot và React',
      'Cấu trúc dữ liệu và Thuật toán',
      'Kiến trúc Microservices với Docker',
      'Cơ sở dữ liệu và SQL'
  );

INSERT IGNORE INTO lessons (chapter_id, title, content_type, order_index)
SELECT ch.id, 'Kiến thức nền tảng', 'TEXT', 1
FROM chapters ch
JOIN courses c ON c.id = ch.course_id
WHERE ch.title = 'Khởi động'
  AND c.title IN (
      'Lập trình Web với Spring Boot và React',
      'Cấu trúc dữ liệu và Thuật toán',
      'Kiến trúc Microservices với Docker',
      'Cơ sở dữ liệu và SQL'
  );

INSERT IGNORE INTO lessons (chapter_id, title, content_type, order_index)
SELECT ch.id, 'Bài tập ứng dụng', 'TEXT', 0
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

INSERT INTO assessments (course_id, title, status, duration_minutes, max_attempts)
SELECT c.id, 'Kiểm tra kiến thức nền tảng', 'PUBLISHED', 20, 2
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

-- Extend the catalogue to nine visible courses.  The statements below also
-- enrich the first four courses created above.  INSERT IGNORE is safe here:
-- the database uniqueness rules keep every existing chapter/lesson intact.
INSERT INTO courses (title, description, publication_state, is_enrollment_open, created_by)
SELECT seed.title, seed.description, 'PUBLISHED', TRUE, @seed_lecturer
FROM (
    SELECT 'Trí tuệ nhân tạo và Máy học thực hành' AS title,
           'Nhập môn AI, học có giám sát và xây dựng mô hình học máy.' AS description
    UNION ALL SELECT 'Lập trình ứng dụng di động với Flutter',
           'Xây dựng ứng dụng đa nền tảng cho Android và iOS.'
    UNION ALL SELECT 'Mạng máy tính và giao thức Internet',
           'Kiến trúc mạng, TCP/IP và các giao thức Internet hiện đại.'
    UNION ALL SELECT 'Hệ điều hành và Lập trình đồng thời',
           'Tiến trình, luồng, đồng bộ hóa và quản lý bộ nhớ.'
    UNION ALL SELECT 'Công nghệ phần mềm và Kiểm thử',
           'Quy trình phát triển phần mềm, kiểm thử và bảo đảm chất lượng.'
) AS seed
WHERE @seed_lecturer IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM courses c WHERE c.title = seed.title);

INSERT IGNORE INTO course_lecturers (course_id, lecturer_id)
SELECT c.id, @seed_lecturer
FROM courses c
WHERE @seed_lecturer IS NOT NULL
  AND c.title IN (
      'Trí tuệ nhân tạo và Máy học thực hành',
      'Lập trình ứng dụng di động với Flutter',
      'Mạng máy tính và giao thức Internet',
      'Hệ điều hành và Lập trình đồng thời',
      'Công nghệ phần mềm và Kiểm thử'
  );

INSERT IGNORE INTO enrollments (student_id, course_id, status)
SELECT @seed_student, c.id, 'ACTIVE'
FROM courses c
WHERE @seed_student IS NOT NULL
  AND c.title IN (
      'Trí tuệ nhân tạo và Máy học thực hành',
      'Lập trình ứng dụng di động với Flutter',
      'Mạng máy tính và giao thức Internet',
      'Hệ điều hành và Lập trình đồng thời',
      'Công nghệ phần mềm và Kiểm thử'
  );

INSERT IGNORE INTO chapters (course_id, title, order_index)
SELECT c.id, seed.title, seed.order_index
FROM courses c
CROSS JOIN (
    SELECT 'Khởi động' AS title, 0 AS order_index
    UNION ALL SELECT 'Thực hành', 1
    UNION ALL SELECT 'Ôn tập và dự án', 2
) AS seed
WHERE c.title IN (
    'Lập trình Web với Spring Boot và React',
    'Cấu trúc dữ liệu và Thuật toán',
    'Kiến trúc Microservices với Docker',
    'Cơ sở dữ liệu và SQL',
    'Trí tuệ nhân tạo và Máy học thực hành',
    'Lập trình ứng dụng di động với Flutter',
    'Mạng máy tính và giao thức Internet',
    'Hệ điều hành và Lập trình đồng thời',
    'Công nghệ phần mềm và Kiểm thử'
);

INSERT IGNORE INTO lessons (chapter_id, title, content_type, order_index)
SELECT ch.id, seed.title, 'TEXT', seed.order_index
FROM chapters ch
JOIN courses c ON c.id = ch.course_id
CROSS JOIN (
    SELECT 'Bài học 1: Khái niệm cốt lõi' AS title, 0 AS order_index
    UNION ALL SELECT 'Bài học 2: Ví dụ minh họa', 1
    UNION ALL SELECT 'Bài học 3: Bài tập tự luyện', 2
) AS seed
WHERE ch.title IN ('Khởi động', 'Thực hành', 'Ôn tập và dự án')
  AND c.title IN (
      'Lập trình Web với Spring Boot và React',
      'Cấu trúc dữ liệu và Thuật toán',
      'Kiến trúc Microservices với Docker',
      'Cơ sở dữ liệu và SQL',
      'Trí tuệ nhân tạo và Máy học thực hành',
      'Lập trình ứng dụng di động với Flutter',
      'Mạng máy tính và giao thức Internet',
      'Hệ điều hành và Lập trình đồng thời',
      'Công nghệ phần mềm và Kiểm thử'
  );

INSERT INTO learning_materials (lesson_id, title, file_url, file_type)
SELECT l.id, CONCAT('Tài liệu: ', l.title), 'https://www.example.com/', 'TEXT'
FROM lessons l
JOIN chapters ch ON ch.id = l.chapter_id
JOIN courses c ON c.id = ch.course_id
WHERE c.title IN (
    'Lập trình Web với Spring Boot và React',
    'Cấu trúc dữ liệu và Thuật toán',
    'Kiến trúc Microservices với Docker',
    'Cơ sở dữ liệu và SQL',
    'Trí tuệ nhân tạo và Máy học thực hành',
    'Lập trình ứng dụng di động với Flutter',
    'Mạng máy tính và giao thức Internet',
    'Hệ điều hành và Lập trình đồng thời',
    'Công nghệ phần mềm và Kiểm thử'
)
AND NOT EXISTS (
    SELECT 1 FROM learning_materials m
    WHERE m.lesson_id = l.id AND m.title = CONCAT('Tài liệu: ', l.title)
);

INSERT INTO assessments (course_id, title, status, duration_minutes, max_attempts)
SELECT c.id, 'Kiểm tra kiến thức nền tảng', 'PUBLISHED', 20, 2
FROM courses c
WHERE c.title IN (
    'Trí tuệ nhân tạo và Máy học thực hành',
    'Lập trình ứng dụng di động với Flutter',
    'Mạng máy tính và giao thức Internet',
    'Hệ điều hành và Lập trình đồng thời',
    'Công nghệ phần mềm và Kiểm thử'
)
AND NOT EXISTS (
    SELECT 1 FROM assessments a
    WHERE a.course_id = c.id AND a.title = 'Kiểm tra kiến thức nền tảng'
);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, seed.content, 'SINGLE_CHOICE'
FROM courses c
CROSS JOIN (
    SELECT 'Mục tiêu chính của bài học đầu tiên là gì?' AS content
    UNION ALL SELECT 'Khi nào nên hoàn thành bài tập thực hành?'
    UNION ALL SELECT 'Bước tiếp theo sau khi xem tài liệu là gì?'
) AS seed
WHERE c.title IN (
    'Lập trình Web với Spring Boot và React',
    'Cấu trúc dữ liệu và Thuật toán',
    'Kiến trúc Microservices với Docker',
    'Cơ sở dữ liệu và SQL',
    'Trí tuệ nhân tạo và Máy học thực hành',
    'Lập trình ứng dụng di động với Flutter',
    'Mạng máy tính và giao thức Internet',
    'Hệ điều hành và Lập trình đồng thời',
    'Công nghệ phần mềm và Kiểm thử'
)
AND NOT EXISTS (
    SELECT 1 FROM question_bank q
    WHERE q.course_id = c.id AND q.content = seed.content
);

INSERT IGNORE INTO question_options (question_id, content, is_correct, order_index)
SELECT q.id, 'Hoàn thành đầy đủ nội dung được giao', TRUE, 0
FROM question_bank q
JOIN courses c ON c.id = q.course_id
WHERE q.content IN (
    'Khi nào nên hoàn thành bài tập thực hành?',
    'Bước tiếp theo sau khi xem tài liệu là gì?'
)
  AND c.title IN (
      'Lập trình Web với Spring Boot và React', 'Cấu trúc dữ liệu và Thuật toán',
      'Kiến trúc Microservices với Docker', 'Cơ sở dữ liệu và SQL',
      'Trí tuệ nhân tạo và Máy học thực hành', 'Lập trình ứng dụng di động với Flutter',
      'Mạng máy tính và giao thức Internet', 'Hệ điều hành và Lập trình đồng thời',
      'Công nghệ phần mềm và Kiểm thử'
  );

INSERT IGNORE INTO question_options (question_id, content, is_correct, order_index)
SELECT q.id, 'Nắm được các khái niệm nền tảng', TRUE, 0
FROM question_bank q
JOIN courses c ON c.id = q.course_id
WHERE q.content = 'Mục tiêu chính của bài học đầu tiên là gì?'
  AND c.title IN (
      'Lập trình Web với Spring Boot và React', 'Cấu trúc dữ liệu và Thuật toán',
      'Kiến trúc Microservices với Docker', 'Cơ sở dữ liệu và SQL',
      'Trí tuệ nhân tạo và Máy học thực hành', 'Lập trình ứng dụng di động với Flutter',
      'Mạng máy tính và giao thức Internet', 'Hệ điều hành và Lập trình đồng thời',
      'Công nghệ phần mềm và Kiểm thử'
  );

INSERT IGNORE INTO question_options (question_id, content, is_correct, order_index)
SELECT q.id, 'Bỏ qua nội dung môn học', FALSE, 1
FROM question_bank q
JOIN courses c ON c.id = q.course_id
WHERE q.content = 'Mục tiêu chính của bài học đầu tiên là gì?'
  AND c.title IN (
      'Lập trình Web với Spring Boot và React', 'Cấu trúc dữ liệu và Thuật toán',
      'Kiến trúc Microservices với Docker', 'Cơ sở dữ liệu và SQL',
      'Trí tuệ nhân tạo và Máy học thực hành', 'Lập trình ứng dụng di động với Flutter',
      'Mạng máy tính và giao thức Internet', 'Hệ điều hành và Lập trình đồng thời',
      'Công nghệ phần mềm và Kiểm thử'
  );

INSERT IGNORE INTO question_options (question_id, content, is_correct, order_index)
SELECT q.id, 'Bỏ qua nội dung và chuyển sang bài khác', FALSE, 1
FROM question_bank q
JOIN courses c ON c.id = q.course_id
WHERE q.content IN (
    'Khi nào nên hoàn thành bài tập thực hành?',
    'Bước tiếp theo sau khi xem tài liệu là gì?'
)
  AND c.title IN (
      'Lập trình Web với Spring Boot và React', 'Cấu trúc dữ liệu và Thuật toán',
      'Kiến trúc Microservices với Docker', 'Cơ sở dữ liệu và SQL',
      'Trí tuệ nhân tạo và Máy học thực hành', 'Lập trình ứng dụng di động với Flutter',
      'Mạng máy tính và giao thức Internet', 'Hệ điều hành và Lập trình đồng thời',
      'Công nghệ phần mềm và Kiểm thử'
  );

INSERT IGNORE INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, q.id,
       CASE q.content
           WHEN 'Mục tiêu chính của bài học đầu tiên là gì?' THEN 0
           WHEN 'Khi nào nên hoàn thành bài tập thực hành?' THEN 1
           ELSE 2
       END,
       10.00
FROM assessments a
JOIN question_bank q ON q.course_id = a.course_id
WHERE a.title = 'Kiểm tra kiến thức nền tảng'
  AND q.content IN (
      'Mục tiêu chính của bài học đầu tiên là gì?',
      'Khi nào nên hoàn thành bài tập thực hành?',
      'Bước tiếp theo sau khi xem tài liệu là gì?'
  );

COMMIT;

-- Verification output. Expect 9 courses, 27 chapters, 81 lessons, 9 quizzes.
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
    'Cơ sở dữ liệu và SQL',
    'Trí tuệ nhân tạo và Máy học thực hành',
    'Lập trình ứng dụng di động với Flutter',
    'Mạng máy tính và giao thức Internet',
    'Hệ điều hành và Lập trình đồng thời',
    'Công nghệ phần mềm và Kiểm thử'
)
GROUP BY c.id, c.title, c.publication_state, c.is_enrollment_open
ORDER BY c.id;
