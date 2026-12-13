-- Optional MySQL 8 demo dataset. Run manually after Flyway and BACKUP.
-- Idempotent by named [DEMO26] entities; never deletes or overwrites current rows.
-- Uses the first active lecturer. If none exists, do not run.
-- Demo quizzes are initially DRAFT to prevent real learners from taking test data.
START TRANSACTION;
SET @demo_lecturer = (SELECT id FROM users WHERE role = 'LECTURER' AND status = 'ACTIVE' ORDER BY id LIMIT 1);


INSERT INTO courses (title, description, publication_state, is_enrollment_open, created_by)
SELECT '[DEMO26] Python nền tảng', 'Khóa học minh họa phục vụ kiểm thử chức năng Smart Campus', 'DRAFT', FALSE, @demo_lecturer
WHERE @demo_lecturer IS NOT NULL AND NOT EXISTS (SELECT 1 FROM courses WHERE title='[DEMO26] Python nền tảng');

INSERT INTO course_lecturers (course_id, lecturer_id)
SELECT c.id, @demo_lecturer FROM courses c WHERE c.title='[DEMO26] Python nền tảng' AND @demo_lecturer IS NOT NULL
AND NOT EXISTS (SELECT 1 FROM course_lecturers cl WHERE cl.course_id=c.id AND cl.lecturer_id=@demo_lecturer);

INSERT INTO chapters (course_id, title, order_index)
SELECT c.id, '[DEMO26] Cú pháp và biến', 1 FROM courses c WHERE c.title='[DEMO26] Python nền tảng'
AND NOT EXISTS (SELECT 1 FROM chapters x WHERE x.course_id=c.id AND x.order_index=1);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Kiểu dữ liệu cơ bản', 1, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND ch.title='[DEMO26] Cú pháp và biến'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=1);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Toán tử trong Python', 2, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND ch.title='[DEMO26] Cú pháp và biến'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=2);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Nhập và xuất dữ liệu', 3, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND ch.title='[DEMO26] Cú pháp và biến'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=3);

INSERT INTO chapters (course_id, title, order_index)
SELECT c.id, '[DEMO26] Điều kiện và vòng lặp', 2 FROM courses c WHERE c.title='[DEMO26] Python nền tảng'
AND NOT EXISTS (SELECT 1 FROM chapters x WHERE x.course_id=c.id AND x.order_index=2);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Câu lệnh if', 1, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND ch.title='[DEMO26] Điều kiện và vòng lặp'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=1);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Vòng lặp for', 2, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND ch.title='[DEMO26] Điều kiện và vòng lặp'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=2);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Vòng lặp while', 3, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND ch.title='[DEMO26] Điều kiện và vòng lặp'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=3);

INSERT INTO chapters (course_id, title, order_index)
SELECT c.id, '[DEMO26] Hàm và cấu trúc dữ liệu', 3 FROM courses c WHERE c.title='[DEMO26] Python nền tảng'
AND NOT EXISTS (SELECT 1 FROM chapters x WHERE x.course_id=c.id AND x.order_index=3);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Hàm và tham số', 1, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND ch.title='[DEMO26] Hàm và cấu trúc dữ liệu'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=1);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'List và tuple', 2, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND ch.title='[DEMO26] Hàm và cấu trúc dữ liệu'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=2);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Dictionary', 3, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND ch.title='[DEMO26] Hàm và cấu trúc dữ liệu'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=3);

INSERT INTO assessments (course_id, title, status, start_time, end_time, duration_minutes, max_attempts, shuffle_questions)
SELECT c.id, '[DEMO26] Kiểm tra Cú pháp và biến', 'DRAFT', NULL, NULL, 20, 2, TRUE FROM courses c
WHERE c.title='[DEMO26] Python nền tảng' AND NOT EXISTS (SELECT 1 FROM assessments a WHERE a.course_id=c.id AND a.title='[DEMO26] Kiểm tra Cú pháp và biến');

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Giá trị của type(42) trong Python là gì?', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Python nền tảng'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Giá trị của type(42) trong Python là gì?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'int', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Giá trị của type(42) trong Python là gì?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'str', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Giá trị của type(42) trong Python là gì?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'float', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Giá trị của type(42) trong Python là gì?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'bool', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Giá trị của type(42) trong Python là gì?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 0, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Python nền tảng' AND a.title='[DEMO26] Kiểm tra Cú pháp và biến' AND qb.content='[DEMO26] Giá trị của type(42) trong Python là gì?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Tên biến hợp lệ trong Python là những tên nào?', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Python nền tảng'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Tên biến hợp lệ trong Python là những tên nào?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'user_name', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Tên biến hợp lệ trong Python là những tên nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, '_count', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Tên biến hợp lệ trong Python là những tên nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, '2total', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Tên biến hợp lệ trong Python là những tên nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'class', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Tên biến hợp lệ trong Python là những tên nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 1, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Python nền tảng' AND a.title='[DEMO26] Kiểm tra Cú pháp và biến' AND qb.content='[DEMO26] Tên biến hợp lệ trong Python là những tên nào?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Trong Python, phân biệt chữ hoa và chữ thường ở tên biến.', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Python nền tảng'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Trong Python, phân biệt chữ hoa và chữ thường ở tên biến.');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Trong Python, phân biệt chữ hoa và chữ thường ở tên biến.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Trong Python, phân biệt chữ hoa và chữ thường ở tên biến.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 2, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Python nền tảng' AND a.title='[DEMO26] Kiểm tra Cú pháp và biến' AND qb.content='[DEMO26] Trong Python, phân biệt chữ hoa và chữ thường ở tên biến.'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Trong chủ đề Kiểu dữ liệu cơ bản, phát biểu nào đúng nhất? (câu 4)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Python nền tảng'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Trong chủ đề Kiểu dữ liệu cơ bản, phát biểu nào đúng nhất? (câu 4)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Kiểu dữ liệu cơ bản là kiến thức cần nắm trong chương này', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Trong chủ đề Kiểu dữ liệu cơ bản, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Kiểu dữ liệu cơ bản không liên quan đến nội dung học', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Trong chủ đề Kiểu dữ liệu cơ bản, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Có thể bỏ toàn bộ phần thực hành', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Trong chủ đề Kiểu dữ liệu cơ bản, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Không cần hiểu thuật ngữ trước khi học', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Trong chủ đề Kiểu dữ liệu cơ bản, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 3, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Python nền tảng' AND a.title='[DEMO26] Kiểm tra Cú pháp và biến' AND qb.content='[DEMO26] Trong chủ đề Kiểu dữ liệu cơ bản, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Khi học Toán tử trong Python, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Python nền tảng'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Khi học Toán tử trong Python, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đọc mục tiêu bài học', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Khi học Toán tử trong Python, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Thực hành ví dụ liên quan', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Khi học Toán tử trong Python, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Bỏ qua mọi bài tập', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Khi học Toán tử trong Python, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Tự kiểm tra kiến thức', 1, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Khi học Toán tử trong Python, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 4, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Python nền tảng' AND a.title='[DEMO26] Kiểm tra Cú pháp và biến' AND qb.content='[DEMO26] Khi học Toán tử trong Python, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Đúng hay Sai: Nhập và xuất dữ liệu là một nội dung được giới thiệu trong chương này? (câu 6)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Python nền tảng'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Đúng hay Sai: Nhập và xuất dữ liệu là một nội dung được giới thiệu trong chương này? (câu 6)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Đúng hay Sai: Nhập và xuất dữ liệu là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Đúng hay Sai: Nhập và xuất dữ liệu là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 5, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Python nền tảng' AND a.title='[DEMO26] Kiểm tra Cú pháp và biến' AND qb.content='[DEMO26] Đúng hay Sai: Nhập và xuất dữ liệu là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO assessments (course_id, title, status, start_time, end_time, duration_minutes, max_attempts, shuffle_questions)
SELECT c.id, '[DEMO26] Kiểm tra Điều kiện và vòng lặp', 'DRAFT', NULL, NULL, 20, 2, TRUE FROM courses c
WHERE c.title='[DEMO26] Python nền tảng' AND NOT EXISTS (SELECT 1 FROM assessments a WHERE a.course_id=c.id AND a.title='[DEMO26] Kiểm tra Điều kiện và vòng lặp');

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] range(1, 5) tạo ra các số nào?', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Python nền tảng'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] range(1, 5) tạo ra các số nào?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, '1, 2, 3, 4', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] range(1, 5) tạo ra các số nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, '1, 2, 3, 4, 5', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] range(1, 5) tạo ra các số nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, '0, 1, 2, 3', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] range(1, 5) tạo ra các số nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, '2, 3, 4, 5', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] range(1, 5) tạo ra các số nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 0, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Python nền tảng' AND a.title='[DEMO26] Kiểm tra Điều kiện và vòng lặp' AND qb.content='[DEMO26] range(1, 5) tạo ra các số nào?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Cấu trúc nào dùng để lặp trong Python?', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Python nền tảng'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Cấu trúc nào dùng để lặp trong Python?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'for', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Cấu trúc nào dùng để lặp trong Python?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'while', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Cấu trúc nào dùng để lặp trong Python?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'if', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Cấu trúc nào dùng để lặp trong Python?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'def', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Cấu trúc nào dùng để lặp trong Python?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 1, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Python nền tảng' AND a.title='[DEMO26] Kiểm tra Điều kiện và vòng lặp' AND qb.content='[DEMO26] Cấu trúc nào dùng để lặp trong Python?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Một vòng lặp while có thể không chạy lần nào.', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Python nền tảng'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Một vòng lặp while có thể không chạy lần nào.');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Một vòng lặp while có thể không chạy lần nào.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Một vòng lặp while có thể không chạy lần nào.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 2, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Python nền tảng' AND a.title='[DEMO26] Kiểm tra Điều kiện và vòng lặp' AND qb.content='[DEMO26] Một vòng lặp while có thể không chạy lần nào.'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Trong chủ đề Câu lệnh if, phát biểu nào đúng nhất? (câu 4)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Python nền tảng'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Trong chủ đề Câu lệnh if, phát biểu nào đúng nhất? (câu 4)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Câu lệnh if là kiến thức cần nắm trong chương này', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Trong chủ đề Câu lệnh if, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Câu lệnh if không liên quan đến nội dung học', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Trong chủ đề Câu lệnh if, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Có thể bỏ toàn bộ phần thực hành', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Trong chủ đề Câu lệnh if, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Không cần hiểu thuật ngữ trước khi học', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Trong chủ đề Câu lệnh if, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 3, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Python nền tảng' AND a.title='[DEMO26] Kiểm tra Điều kiện và vòng lặp' AND qb.content='[DEMO26] Trong chủ đề Câu lệnh if, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Khi học Vòng lặp for, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Python nền tảng'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Khi học Vòng lặp for, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đọc mục tiêu bài học', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Khi học Vòng lặp for, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Thực hành ví dụ liên quan', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Khi học Vòng lặp for, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Bỏ qua mọi bài tập', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Khi học Vòng lặp for, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Tự kiểm tra kiến thức', 1, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Khi học Vòng lặp for, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 4, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Python nền tảng' AND a.title='[DEMO26] Kiểm tra Điều kiện và vòng lặp' AND qb.content='[DEMO26] Khi học Vòng lặp for, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Đúng hay Sai: Vòng lặp while là một nội dung được giới thiệu trong chương này? (câu 6)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Python nền tảng'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Đúng hay Sai: Vòng lặp while là một nội dung được giới thiệu trong chương này? (câu 6)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Đúng hay Sai: Vòng lặp while là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Đúng hay Sai: Vòng lặp while là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 5, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Python nền tảng' AND a.title='[DEMO26] Kiểm tra Điều kiện và vòng lặp' AND qb.content='[DEMO26] Đúng hay Sai: Vòng lặp while là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO assessments (course_id, title, status, start_time, end_time, duration_minutes, max_attempts, shuffle_questions)
SELECT c.id, '[DEMO26] Kiểm tra Hàm và cấu trúc dữ liệu', 'DRAFT', NULL, NULL, 20, 2, TRUE FROM courses c
WHERE c.title='[DEMO26] Python nền tảng' AND NOT EXISTS (SELECT 1 FROM assessments a WHERE a.course_id=c.id AND a.title='[DEMO26] Kiểm tra Hàm và cấu trúc dữ liệu');

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Cách khai báo hàm trong Python bắt đầu bằng từ khóa nào?', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Python nền tảng'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Cách khai báo hàm trong Python bắt đầu bằng từ khóa nào?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'def', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Cách khai báo hàm trong Python bắt đầu bằng từ khóa nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'function', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Cách khai báo hàm trong Python bắt đầu bằng từ khóa nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'fun', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Cách khai báo hàm trong Python bắt đầu bằng từ khóa nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'define', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Cách khai báo hàm trong Python bắt đầu bằng từ khóa nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 0, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Python nền tảng' AND a.title='[DEMO26] Kiểm tra Hàm và cấu trúc dữ liệu' AND qb.content='[DEMO26] Cách khai báo hàm trong Python bắt đầu bằng từ khóa nào?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Kiểu dữ liệu nào có thể lưu nhiều giá trị?', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Python nền tảng'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Kiểu dữ liệu nào có thể lưu nhiều giá trị?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'list', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Kiểu dữ liệu nào có thể lưu nhiều giá trị?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'tuple', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Kiểu dữ liệu nào có thể lưu nhiều giá trị?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'dict', 1, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Kiểu dữ liệu nào có thể lưu nhiều giá trị?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'int', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Kiểu dữ liệu nào có thể lưu nhiều giá trị?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 1, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Python nền tảng' AND a.title='[DEMO26] Kiểm tra Hàm và cấu trúc dữ liệu' AND qb.content='[DEMO26] Kiểu dữ liệu nào có thể lưu nhiều giá trị?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] List trong Python có thể thay đổi phần tử.', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Python nền tảng'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] List trong Python có thể thay đổi phần tử.');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] List trong Python có thể thay đổi phần tử.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] List trong Python có thể thay đổi phần tử.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 2, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Python nền tảng' AND a.title='[DEMO26] Kiểm tra Hàm và cấu trúc dữ liệu' AND qb.content='[DEMO26] List trong Python có thể thay đổi phần tử.'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Trong chủ đề Hàm và tham số, phát biểu nào đúng nhất? (câu 4)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Python nền tảng'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Trong chủ đề Hàm và tham số, phát biểu nào đúng nhất? (câu 4)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Hàm và tham số là kiến thức cần nắm trong chương này', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Trong chủ đề Hàm và tham số, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Hàm và tham số không liên quan đến nội dung học', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Trong chủ đề Hàm và tham số, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Có thể bỏ toàn bộ phần thực hành', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Trong chủ đề Hàm và tham số, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Không cần hiểu thuật ngữ trước khi học', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Trong chủ đề Hàm và tham số, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 3, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Python nền tảng' AND a.title='[DEMO26] Kiểm tra Hàm và cấu trúc dữ liệu' AND qb.content='[DEMO26] Trong chủ đề Hàm và tham số, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Khi học List và tuple, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Python nền tảng'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Khi học List và tuple, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đọc mục tiêu bài học', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Khi học List và tuple, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Thực hành ví dụ liên quan', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Khi học List và tuple, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Bỏ qua mọi bài tập', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Khi học List và tuple, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Tự kiểm tra kiến thức', 1, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Khi học List và tuple, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 4, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Python nền tảng' AND a.title='[DEMO26] Kiểm tra Hàm và cấu trúc dữ liệu' AND qb.content='[DEMO26] Khi học List và tuple, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Đúng hay Sai: Dictionary là một nội dung được giới thiệu trong chương này? (câu 6)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Python nền tảng'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Đúng hay Sai: Dictionary là một nội dung được giới thiệu trong chương này? (câu 6)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Đúng hay Sai: Dictionary là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Python nền tảng' AND qb.content='[DEMO26] Đúng hay Sai: Dictionary là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 5, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Python nền tảng' AND a.title='[DEMO26] Kiểm tra Hàm và cấu trúc dữ liệu' AND qb.content='[DEMO26] Đúng hay Sai: Dictionary là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO courses (title, description, publication_state, is_enrollment_open, created_by)
SELECT '[DEMO26] Cơ sở dữ liệu quan hệ', 'Khóa học minh họa phục vụ kiểm thử chức năng Smart Campus', 'DRAFT', FALSE, @demo_lecturer
WHERE @demo_lecturer IS NOT NULL AND NOT EXISTS (SELECT 1 FROM courses WHERE title='[DEMO26] Cơ sở dữ liệu quan hệ');

INSERT INTO course_lecturers (course_id, lecturer_id)
SELECT c.id, @demo_lecturer FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND @demo_lecturer IS NOT NULL
AND NOT EXISTS (SELECT 1 FROM course_lecturers cl WHERE cl.course_id=c.id AND cl.lecturer_id=@demo_lecturer);

INSERT INTO chapters (course_id, title, order_index)
SELECT c.id, '[DEMO26] Mô hình dữ liệu', 1 FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ'
AND NOT EXISTS (SELECT 1 FROM chapters x WHERE x.course_id=c.id AND x.order_index=1);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Bảng và khóa chính', 1, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND ch.title='[DEMO26] Mô hình dữ liệu'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=1);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Khóa ngoại', 2, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND ch.title='[DEMO26] Mô hình dữ liệu'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=2);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Ràng buộc dữ liệu', 3, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND ch.title='[DEMO26] Mô hình dữ liệu'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=3);

INSERT INTO chapters (course_id, title, order_index)
SELECT c.id, '[DEMO26] Ngôn ngữ SQL', 2 FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ'
AND NOT EXISTS (SELECT 1 FROM chapters x WHERE x.course_id=c.id AND x.order_index=2);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'SELECT và WHERE', 1, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND ch.title='[DEMO26] Ngôn ngữ SQL'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=1);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'JOIN', 2, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND ch.title='[DEMO26] Ngôn ngữ SQL'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=2);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'GROUP BY', 3, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND ch.title='[DEMO26] Ngôn ngữ SQL'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=3);

INSERT INTO chapters (course_id, title, order_index)
SELECT c.id, '[DEMO26] Thiết kế và giao dịch', 3 FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ'
AND NOT EXISTS (SELECT 1 FROM chapters x WHERE x.course_id=c.id AND x.order_index=3);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Chuẩn hóa dữ liệu', 1, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND ch.title='[DEMO26] Thiết kế và giao dịch'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=1);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Transaction', 2, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND ch.title='[DEMO26] Thiết kế và giao dịch'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=2);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Index', 3, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND ch.title='[DEMO26] Thiết kế và giao dịch'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=3);

INSERT INTO assessments (course_id, title, status, start_time, end_time, duration_minutes, max_attempts, shuffle_questions)
SELECT c.id, '[DEMO26] Kiểm tra Mô hình dữ liệu', 'DRAFT', NULL, NULL, 20, 2, TRUE FROM courses c
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND NOT EXISTS (SELECT 1 FROM assessments a WHERE a.course_id=c.id AND a.title='[DEMO26] Kiểm tra Mô hình dữ liệu');

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Primary key dùng để làm gì?', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Primary key dùng để làm gì?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Định danh duy nhất một bản ghi', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Primary key dùng để làm gì?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sắp xếp bản ghi', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Primary key dùng để làm gì?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Lưu tệp đính kèm', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Primary key dùng để làm gì?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Mã hóa mật khẩu', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Primary key dùng để làm gì?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 0, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND a.title='[DEMO26] Kiểm tra Mô hình dữ liệu' AND qb.content='[DEMO26] Primary key dùng để làm gì?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Ràng buộc nào thường được dùng trong bảng quan hệ?', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Ràng buộc nào thường được dùng trong bảng quan hệ?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'PRIMARY KEY', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Ràng buộc nào thường được dùng trong bảng quan hệ?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'FOREIGN KEY', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Ràng buộc nào thường được dùng trong bảng quan hệ?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'NOT NULL', 1, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Ràng buộc nào thường được dùng trong bảng quan hệ?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'LOOP', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Ràng buộc nào thường được dùng trong bảng quan hệ?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 1, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND a.title='[DEMO26] Kiểm tra Mô hình dữ liệu' AND qb.content='[DEMO26] Ràng buộc nào thường được dùng trong bảng quan hệ?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Foreign key có thể tham chiếu khóa của bảng khác.', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Foreign key có thể tham chiếu khóa của bảng khác.');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Foreign key có thể tham chiếu khóa của bảng khác.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Foreign key có thể tham chiếu khóa của bảng khác.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 2, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND a.title='[DEMO26] Kiểm tra Mô hình dữ liệu' AND qb.content='[DEMO26] Foreign key có thể tham chiếu khóa của bảng khác.'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Trong chủ đề Bảng và khóa chính, phát biểu nào đúng nhất? (câu 4)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Trong chủ đề Bảng và khóa chính, phát biểu nào đúng nhất? (câu 4)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Bảng và khóa chính là kiến thức cần nắm trong chương này', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Trong chủ đề Bảng và khóa chính, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Bảng và khóa chính không liên quan đến nội dung học', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Trong chủ đề Bảng và khóa chính, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Có thể bỏ toàn bộ phần thực hành', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Trong chủ đề Bảng và khóa chính, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Không cần hiểu thuật ngữ trước khi học', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Trong chủ đề Bảng và khóa chính, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 3, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND a.title='[DEMO26] Kiểm tra Mô hình dữ liệu' AND qb.content='[DEMO26] Trong chủ đề Bảng và khóa chính, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Khi học Khóa ngoại, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Khi học Khóa ngoại, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đọc mục tiêu bài học', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Khi học Khóa ngoại, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Thực hành ví dụ liên quan', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Khi học Khóa ngoại, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Bỏ qua mọi bài tập', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Khi học Khóa ngoại, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Tự kiểm tra kiến thức', 1, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Khi học Khóa ngoại, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 4, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND a.title='[DEMO26] Kiểm tra Mô hình dữ liệu' AND qb.content='[DEMO26] Khi học Khóa ngoại, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Đúng hay Sai: Ràng buộc dữ liệu là một nội dung được giới thiệu trong chương này? (câu 6)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Đúng hay Sai: Ràng buộc dữ liệu là một nội dung được giới thiệu trong chương này? (câu 6)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Đúng hay Sai: Ràng buộc dữ liệu là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Đúng hay Sai: Ràng buộc dữ liệu là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 5, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND a.title='[DEMO26] Kiểm tra Mô hình dữ liệu' AND qb.content='[DEMO26] Đúng hay Sai: Ràng buộc dữ liệu là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO assessments (course_id, title, status, start_time, end_time, duration_minutes, max_attempts, shuffle_questions)
SELECT c.id, '[DEMO26] Kiểm tra Ngôn ngữ SQL', 'DRAFT', NULL, NULL, 20, 2, TRUE FROM courses c
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND NOT EXISTS (SELECT 1 FROM assessments a WHERE a.course_id=c.id AND a.title='[DEMO26] Kiểm tra Ngôn ngữ SQL');

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Mệnh đề SQL nào lọc các hàng kết quả?', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Mệnh đề SQL nào lọc các hàng kết quả?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'WHERE', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Mệnh đề SQL nào lọc các hàng kết quả?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'GROUP BY', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Mệnh đề SQL nào lọc các hàng kết quả?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'ORDER BY', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Mệnh đề SQL nào lọc các hàng kết quả?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'LIMIT', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Mệnh đề SQL nào lọc các hàng kết quả?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 0, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND a.title='[DEMO26] Kiểm tra Ngôn ngữ SQL' AND qb.content='[DEMO26] Mệnh đề SQL nào lọc các hàng kết quả?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Lệnh SQL nào thường thuộc nhóm thao tác truy vấn dữ liệu?', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Lệnh SQL nào thường thuộc nhóm thao tác truy vấn dữ liệu?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'SELECT', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Lệnh SQL nào thường thuộc nhóm thao tác truy vấn dữ liệu?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'JOIN', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Lệnh SQL nào thường thuộc nhóm thao tác truy vấn dữ liệu?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'WHERE', 1, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Lệnh SQL nào thường thuộc nhóm thao tác truy vấn dữ liệu?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'COMMIT', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Lệnh SQL nào thường thuộc nhóm thao tác truy vấn dữ liệu?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 1, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND a.title='[DEMO26] Kiểm tra Ngôn ngữ SQL' AND qb.content='[DEMO26] Lệnh SQL nào thường thuộc nhóm thao tác truy vấn dữ liệu?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] INNER JOIN chỉ lấy các bản ghi thỏa điều kiện ghép.', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] INNER JOIN chỉ lấy các bản ghi thỏa điều kiện ghép.');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] INNER JOIN chỉ lấy các bản ghi thỏa điều kiện ghép.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] INNER JOIN chỉ lấy các bản ghi thỏa điều kiện ghép.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 2, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND a.title='[DEMO26] Kiểm tra Ngôn ngữ SQL' AND qb.content='[DEMO26] INNER JOIN chỉ lấy các bản ghi thỏa điều kiện ghép.'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Trong chủ đề SELECT và WHERE, phát biểu nào đúng nhất? (câu 4)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Trong chủ đề SELECT và WHERE, phát biểu nào đúng nhất? (câu 4)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'SELECT và WHERE là kiến thức cần nắm trong chương này', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Trong chủ đề SELECT và WHERE, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'SELECT và WHERE không liên quan đến nội dung học', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Trong chủ đề SELECT và WHERE, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Có thể bỏ toàn bộ phần thực hành', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Trong chủ đề SELECT và WHERE, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Không cần hiểu thuật ngữ trước khi học', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Trong chủ đề SELECT và WHERE, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 3, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND a.title='[DEMO26] Kiểm tra Ngôn ngữ SQL' AND qb.content='[DEMO26] Trong chủ đề SELECT và WHERE, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Khi học JOIN, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Khi học JOIN, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đọc mục tiêu bài học', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Khi học JOIN, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Thực hành ví dụ liên quan', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Khi học JOIN, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Bỏ qua mọi bài tập', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Khi học JOIN, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Tự kiểm tra kiến thức', 1, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Khi học JOIN, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 4, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND a.title='[DEMO26] Kiểm tra Ngôn ngữ SQL' AND qb.content='[DEMO26] Khi học JOIN, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Đúng hay Sai: GROUP BY là một nội dung được giới thiệu trong chương này? (câu 6)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Đúng hay Sai: GROUP BY là một nội dung được giới thiệu trong chương này? (câu 6)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Đúng hay Sai: GROUP BY là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Đúng hay Sai: GROUP BY là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 5, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND a.title='[DEMO26] Kiểm tra Ngôn ngữ SQL' AND qb.content='[DEMO26] Đúng hay Sai: GROUP BY là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO assessments (course_id, title, status, start_time, end_time, duration_minutes, max_attempts, shuffle_questions)
SELECT c.id, '[DEMO26] Kiểm tra Thiết kế và giao dịch', 'DRAFT', NULL, NULL, 20, 2, TRUE FROM courses c
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND NOT EXISTS (SELECT 1 FROM assessments a WHERE a.course_id=c.id AND a.title='[DEMO26] Kiểm tra Thiết kế và giao dịch');

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] ACID: chữ A viết tắt cho thuộc tính nào?', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] ACID: chữ A viết tắt cho thuộc tính nào?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Atomicity', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] ACID: chữ A viết tắt cho thuộc tính nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Availability', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] ACID: chữ A viết tắt cho thuộc tính nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Accuracy', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] ACID: chữ A viết tắt cho thuộc tính nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Authorization', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] ACID: chữ A viết tắt cho thuộc tính nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 0, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND a.title='[DEMO26] Kiểm tra Thiết kế và giao dịch' AND qb.content='[DEMO26] ACID: chữ A viết tắt cho thuộc tính nào?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Thao tác nào liên quan tới giao dịch cơ sở dữ liệu?', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Thao tác nào liên quan tới giao dịch cơ sở dữ liệu?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'COMMIT', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Thao tác nào liên quan tới giao dịch cơ sở dữ liệu?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'ROLLBACK', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Thao tác nào liên quan tới giao dịch cơ sở dữ liệu?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'BEGIN', 1, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Thao tác nào liên quan tới giao dịch cơ sở dữ liệu?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'SELECT * không có transaction', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Thao tác nào liên quan tới giao dịch cơ sở dữ liệu?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 1, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND a.title='[DEMO26] Kiểm tra Thiết kế và giao dịch' AND qb.content='[DEMO26] Thao tác nào liên quan tới giao dịch cơ sở dữ liệu?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Index có thể làm chậm thao tác ghi dữ liệu khi phải cập nhật index.', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Index có thể làm chậm thao tác ghi dữ liệu khi phải cập nhật index.');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Index có thể làm chậm thao tác ghi dữ liệu khi phải cập nhật index.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Index có thể làm chậm thao tác ghi dữ liệu khi phải cập nhật index.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 2, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND a.title='[DEMO26] Kiểm tra Thiết kế và giao dịch' AND qb.content='[DEMO26] Index có thể làm chậm thao tác ghi dữ liệu khi phải cập nhật index.'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Trong chủ đề Chuẩn hóa dữ liệu, phát biểu nào đúng nhất? (câu 4)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Trong chủ đề Chuẩn hóa dữ liệu, phát biểu nào đúng nhất? (câu 4)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Chuẩn hóa dữ liệu là kiến thức cần nắm trong chương này', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Trong chủ đề Chuẩn hóa dữ liệu, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Chuẩn hóa dữ liệu không liên quan đến nội dung học', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Trong chủ đề Chuẩn hóa dữ liệu, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Có thể bỏ toàn bộ phần thực hành', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Trong chủ đề Chuẩn hóa dữ liệu, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Không cần hiểu thuật ngữ trước khi học', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Trong chủ đề Chuẩn hóa dữ liệu, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 3, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND a.title='[DEMO26] Kiểm tra Thiết kế và giao dịch' AND qb.content='[DEMO26] Trong chủ đề Chuẩn hóa dữ liệu, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Khi học Transaction, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Khi học Transaction, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đọc mục tiêu bài học', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Khi học Transaction, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Thực hành ví dụ liên quan', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Khi học Transaction, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Bỏ qua mọi bài tập', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Khi học Transaction, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Tự kiểm tra kiến thức', 1, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Khi học Transaction, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 4, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND a.title='[DEMO26] Kiểm tra Thiết kế và giao dịch' AND qb.content='[DEMO26] Khi học Transaction, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Đúng hay Sai: Index là một nội dung được giới thiệu trong chương này? (câu 6)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Đúng hay Sai: Index là một nội dung được giới thiệu trong chương này? (câu 6)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Đúng hay Sai: Index là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND qb.content='[DEMO26] Đúng hay Sai: Index là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 5, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Cơ sở dữ liệu quan hệ' AND a.title='[DEMO26] Kiểm tra Thiết kế và giao dịch' AND qb.content='[DEMO26] Đúng hay Sai: Index là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO courses (title, description, publication_state, is_enrollment_open, created_by)
SELECT '[DEMO26] Mạng máy tính nhập môn', 'Khóa học minh họa phục vụ kiểm thử chức năng Smart Campus', 'DRAFT', FALSE, @demo_lecturer
WHERE @demo_lecturer IS NOT NULL AND NOT EXISTS (SELECT 1 FROM courses WHERE title='[DEMO26] Mạng máy tính nhập môn');

INSERT INTO course_lecturers (course_id, lecturer_id)
SELECT c.id, @demo_lecturer FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND @demo_lecturer IS NOT NULL
AND NOT EXISTS (SELECT 1 FROM course_lecturers cl WHERE cl.course_id=c.id AND cl.lecturer_id=@demo_lecturer);

INSERT INTO chapters (course_id, title, order_index)
SELECT c.id, '[DEMO26] Nền tảng mạng', 1 FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn'
AND NOT EXISTS (SELECT 1 FROM chapters x WHERE x.course_id=c.id AND x.order_index=1);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Mô hình OSI', 1, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND ch.title='[DEMO26] Nền tảng mạng'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=1);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Giao thức TCP/IP', 2, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND ch.title='[DEMO26] Nền tảng mạng'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=2);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Địa chỉ IP', 3, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND ch.title='[DEMO26] Nền tảng mạng'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=3);

INSERT INTO chapters (course_id, title, order_index)
SELECT c.id, '[DEMO26] Tầng vận chuyển', 2 FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn'
AND NOT EXISTS (SELECT 1 FROM chapters x WHERE x.course_id=c.id AND x.order_index=2);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'TCP', 1, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND ch.title='[DEMO26] Tầng vận chuyển'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=1);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'UDP', 2, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND ch.title='[DEMO26] Tầng vận chuyển'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=2);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Port và socket', 3, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND ch.title='[DEMO26] Tầng vận chuyển'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=3);

INSERT INTO chapters (course_id, title, order_index)
SELECT c.id, '[DEMO26] Tầng ứng dụng', 3 FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn'
AND NOT EXISTS (SELECT 1 FROM chapters x WHERE x.course_id=c.id AND x.order_index=3);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'HTTP', 1, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND ch.title='[DEMO26] Tầng ứng dụng'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=1);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'DNS', 2, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND ch.title='[DEMO26] Tầng ứng dụng'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=2);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'TLS', 3, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND ch.title='[DEMO26] Tầng ứng dụng'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=3);

INSERT INTO assessments (course_id, title, status, start_time, end_time, duration_minutes, max_attempts, shuffle_questions)
SELECT c.id, '[DEMO26] Kiểm tra Nền tảng mạng', 'DRAFT', NULL, NULL, 20, 2, TRUE FROM courses c
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND NOT EXISTS (SELECT 1 FROM assessments a WHERE a.course_id=c.id AND a.title='[DEMO26] Kiểm tra Nền tảng mạng');

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Địa chỉ IPv4 có độ dài bao nhiêu bit?', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Địa chỉ IPv4 có độ dài bao nhiêu bit?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, '32', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Địa chỉ IPv4 có độ dài bao nhiêu bit?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, '64', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Địa chỉ IPv4 có độ dài bao nhiêu bit?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, '128', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Địa chỉ IPv4 có độ dài bao nhiêu bit?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, '16', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Địa chỉ IPv4 có độ dài bao nhiêu bit?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 0, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND a.title='[DEMO26] Kiểm tra Nền tảng mạng' AND qb.content='[DEMO26] Địa chỉ IPv4 có độ dài bao nhiêu bit?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Giao thức nào thuộc bộ TCP/IP?', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Giao thức nào thuộc bộ TCP/IP?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'IP', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Giao thức nào thuộc bộ TCP/IP?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'TCP', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Giao thức nào thuộc bộ TCP/IP?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'UDP', 1, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Giao thức nào thuộc bộ TCP/IP?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'SMTP không thuộc TCP/IP', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Giao thức nào thuộc bộ TCP/IP?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 1, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND a.title='[DEMO26] Kiểm tra Nền tảng mạng' AND qb.content='[DEMO26] Giao thức nào thuộc bộ TCP/IP?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Router hoạt động chủ yếu ở tầng mạng trong mô hình OSI.', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Router hoạt động chủ yếu ở tầng mạng trong mô hình OSI.');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Router hoạt động chủ yếu ở tầng mạng trong mô hình OSI.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Router hoạt động chủ yếu ở tầng mạng trong mô hình OSI.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 2, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND a.title='[DEMO26] Kiểm tra Nền tảng mạng' AND qb.content='[DEMO26] Router hoạt động chủ yếu ở tầng mạng trong mô hình OSI.'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Trong chủ đề Mô hình OSI, phát biểu nào đúng nhất? (câu 4)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Trong chủ đề Mô hình OSI, phát biểu nào đúng nhất? (câu 4)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Mô hình OSI là kiến thức cần nắm trong chương này', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Trong chủ đề Mô hình OSI, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Mô hình OSI không liên quan đến nội dung học', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Trong chủ đề Mô hình OSI, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Có thể bỏ toàn bộ phần thực hành', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Trong chủ đề Mô hình OSI, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Không cần hiểu thuật ngữ trước khi học', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Trong chủ đề Mô hình OSI, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 3, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND a.title='[DEMO26] Kiểm tra Nền tảng mạng' AND qb.content='[DEMO26] Trong chủ đề Mô hình OSI, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Khi học Giao thức TCP/IP, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Khi học Giao thức TCP/IP, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đọc mục tiêu bài học', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Khi học Giao thức TCP/IP, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Thực hành ví dụ liên quan', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Khi học Giao thức TCP/IP, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Bỏ qua mọi bài tập', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Khi học Giao thức TCP/IP, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Tự kiểm tra kiến thức', 1, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Khi học Giao thức TCP/IP, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 4, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND a.title='[DEMO26] Kiểm tra Nền tảng mạng' AND qb.content='[DEMO26] Khi học Giao thức TCP/IP, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Đúng hay Sai: Địa chỉ IP là một nội dung được giới thiệu trong chương này? (câu 6)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Đúng hay Sai: Địa chỉ IP là một nội dung được giới thiệu trong chương này? (câu 6)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Đúng hay Sai: Địa chỉ IP là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Đúng hay Sai: Địa chỉ IP là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 5, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND a.title='[DEMO26] Kiểm tra Nền tảng mạng' AND qb.content='[DEMO26] Đúng hay Sai: Địa chỉ IP là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO assessments (course_id, title, status, start_time, end_time, duration_minutes, max_attempts, shuffle_questions)
SELECT c.id, '[DEMO26] Kiểm tra Tầng vận chuyển', 'DRAFT', NULL, NULL, 20, 2, TRUE FROM courses c
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND NOT EXISTS (SELECT 1 FROM assessments a WHERE a.course_id=c.id AND a.title='[DEMO26] Kiểm tra Tầng vận chuyển');

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Giao thức nào thiết lập kết nối trước khi truyền dữ liệu?', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Giao thức nào thiết lập kết nối trước khi truyền dữ liệu?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'TCP', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Giao thức nào thiết lập kết nối trước khi truyền dữ liệu?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'UDP', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Giao thức nào thiết lập kết nối trước khi truyền dữ liệu?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'IP', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Giao thức nào thiết lập kết nối trước khi truyền dữ liệu?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'DNS', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Giao thức nào thiết lập kết nối trước khi truyền dữ liệu?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 0, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND a.title='[DEMO26] Kiểm tra Tầng vận chuyển' AND qb.content='[DEMO26] Giao thức nào thiết lập kết nối trước khi truyền dữ liệu?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Đặc điểm thường gặp của UDP?', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Đặc điểm thường gặp của UDP?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Không bảo đảm thứ tự gói', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Đặc điểm thường gặp của UDP?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Không có bắt tay kết nối', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Đặc điểm thường gặp của UDP?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Header nhỏ', 1, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Đặc điểm thường gặp của UDP?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Luôn truyền lại khi mất gói', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Đặc điểm thường gặp của UDP?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 1, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND a.title='[DEMO26] Kiểm tra Tầng vận chuyển' AND qb.content='[DEMO26] Đặc điểm thường gặp của UDP?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Port nguồn và đích là thông tin ở tầng vận chuyển.', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Port nguồn và đích là thông tin ở tầng vận chuyển.');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Port nguồn và đích là thông tin ở tầng vận chuyển.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Port nguồn và đích là thông tin ở tầng vận chuyển.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 2, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND a.title='[DEMO26] Kiểm tra Tầng vận chuyển' AND qb.content='[DEMO26] Port nguồn và đích là thông tin ở tầng vận chuyển.'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Trong chủ đề TCP, phát biểu nào đúng nhất? (câu 4)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Trong chủ đề TCP, phát biểu nào đúng nhất? (câu 4)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'TCP là kiến thức cần nắm trong chương này', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Trong chủ đề TCP, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'TCP không liên quan đến nội dung học', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Trong chủ đề TCP, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Có thể bỏ toàn bộ phần thực hành', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Trong chủ đề TCP, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Không cần hiểu thuật ngữ trước khi học', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Trong chủ đề TCP, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 3, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND a.title='[DEMO26] Kiểm tra Tầng vận chuyển' AND qb.content='[DEMO26] Trong chủ đề TCP, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Khi học UDP, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Khi học UDP, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đọc mục tiêu bài học', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Khi học UDP, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Thực hành ví dụ liên quan', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Khi học UDP, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Bỏ qua mọi bài tập', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Khi học UDP, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Tự kiểm tra kiến thức', 1, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Khi học UDP, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 4, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND a.title='[DEMO26] Kiểm tra Tầng vận chuyển' AND qb.content='[DEMO26] Khi học UDP, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Đúng hay Sai: Port và socket là một nội dung được giới thiệu trong chương này? (câu 6)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Đúng hay Sai: Port và socket là một nội dung được giới thiệu trong chương này? (câu 6)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Đúng hay Sai: Port và socket là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Đúng hay Sai: Port và socket là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 5, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND a.title='[DEMO26] Kiểm tra Tầng vận chuyển' AND qb.content='[DEMO26] Đúng hay Sai: Port và socket là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO assessments (course_id, title, status, start_time, end_time, duration_minutes, max_attempts, shuffle_questions)
SELECT c.id, '[DEMO26] Kiểm tra Tầng ứng dụng', 'DRAFT', NULL, NULL, 20, 2, TRUE FROM courses c
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND NOT EXISTS (SELECT 1 FROM assessments a WHERE a.course_id=c.id AND a.title='[DEMO26] Kiểm tra Tầng ứng dụng');

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] HTTP status 404 có ý nghĩa gì?', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] HTTP status 404 có ý nghĩa gì?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Không tìm thấy tài nguyên', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] HTTP status 404 có ý nghĩa gì?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Thành công', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] HTTP status 404 có ý nghĩa gì?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Lỗi xác thực', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] HTTP status 404 có ý nghĩa gì?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Chuyển hướng vĩnh viễn', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] HTTP status 404 có ý nghĩa gì?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 0, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND a.title='[DEMO26] Kiểm tra Tầng ứng dụng' AND qb.content='[DEMO26] HTTP status 404 có ý nghĩa gì?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Các giao thức tầng ứng dụng gồm những giao thức nào?', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Các giao thức tầng ứng dụng gồm những giao thức nào?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'HTTP', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Các giao thức tầng ứng dụng gồm những giao thức nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'DNS', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Các giao thức tầng ứng dụng gồm những giao thức nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'SMTP', 1, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Các giao thức tầng ứng dụng gồm những giao thức nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Ethernet', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Các giao thức tầng ứng dụng gồm những giao thức nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 1, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND a.title='[DEMO26] Kiểm tra Tầng ứng dụng' AND qb.content='[DEMO26] Các giao thức tầng ứng dụng gồm những giao thức nào?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] TLS giúp bảo vệ dữ liệu khi truyền giữa các đầu cuối.', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] TLS giúp bảo vệ dữ liệu khi truyền giữa các đầu cuối.');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] TLS giúp bảo vệ dữ liệu khi truyền giữa các đầu cuối.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] TLS giúp bảo vệ dữ liệu khi truyền giữa các đầu cuối.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 2, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND a.title='[DEMO26] Kiểm tra Tầng ứng dụng' AND qb.content='[DEMO26] TLS giúp bảo vệ dữ liệu khi truyền giữa các đầu cuối.'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Trong chủ đề HTTP, phát biểu nào đúng nhất? (câu 4)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Trong chủ đề HTTP, phát biểu nào đúng nhất? (câu 4)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'HTTP là kiến thức cần nắm trong chương này', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Trong chủ đề HTTP, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'HTTP không liên quan đến nội dung học', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Trong chủ đề HTTP, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Có thể bỏ toàn bộ phần thực hành', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Trong chủ đề HTTP, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Không cần hiểu thuật ngữ trước khi học', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Trong chủ đề HTTP, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 3, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND a.title='[DEMO26] Kiểm tra Tầng ứng dụng' AND qb.content='[DEMO26] Trong chủ đề HTTP, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Khi học DNS, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Khi học DNS, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đọc mục tiêu bài học', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Khi học DNS, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Thực hành ví dụ liên quan', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Khi học DNS, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Bỏ qua mọi bài tập', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Khi học DNS, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Tự kiểm tra kiến thức', 1, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Khi học DNS, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 4, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND a.title='[DEMO26] Kiểm tra Tầng ứng dụng' AND qb.content='[DEMO26] Khi học DNS, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Đúng hay Sai: TLS là một nội dung được giới thiệu trong chương này? (câu 6)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Mạng máy tính nhập môn'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Đúng hay Sai: TLS là một nội dung được giới thiệu trong chương này? (câu 6)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Đúng hay Sai: TLS là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND qb.content='[DEMO26] Đúng hay Sai: TLS là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 5, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Mạng máy tính nhập môn' AND a.title='[DEMO26] Kiểm tra Tầng ứng dụng' AND qb.content='[DEMO26] Đúng hay Sai: TLS là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO courses (title, description, publication_state, is_enrollment_open, created_by)
SELECT '[DEMO26] Kỹ thuật phần mềm', 'Khóa học minh họa phục vụ kiểm thử chức năng Smart Campus', 'DRAFT', FALSE, @demo_lecturer
WHERE @demo_lecturer IS NOT NULL AND NOT EXISTS (SELECT 1 FROM courses WHERE title='[DEMO26] Kỹ thuật phần mềm');

INSERT INTO course_lecturers (course_id, lecturer_id)
SELECT c.id, @demo_lecturer FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND @demo_lecturer IS NOT NULL
AND NOT EXISTS (SELECT 1 FROM course_lecturers cl WHERE cl.course_id=c.id AND cl.lecturer_id=@demo_lecturer);

INSERT INTO chapters (course_id, title, order_index)
SELECT c.id, '[DEMO26] Yêu cầu phần mềm', 1 FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm'
AND NOT EXISTS (SELECT 1 FROM chapters x WHERE x.course_id=c.id AND x.order_index=1);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Functional requirements', 1, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND ch.title='[DEMO26] Yêu cầu phần mềm'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=1);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Non-functional requirements', 2, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND ch.title='[DEMO26] Yêu cầu phần mềm'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=2);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Use case', 3, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND ch.title='[DEMO26] Yêu cầu phần mềm'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=3);

INSERT INTO chapters (course_id, title, order_index)
SELECT c.id, '[DEMO26] Thiết kế hệ thống', 2 FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm'
AND NOT EXISTS (SELECT 1 FROM chapters x WHERE x.course_id=c.id AND x.order_index=2);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Class diagram', 1, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND ch.title='[DEMO26] Thiết kế hệ thống'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=1);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Sequence diagram', 2, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND ch.title='[DEMO26] Thiết kế hệ thống'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=2);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Architecture', 3, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND ch.title='[DEMO26] Thiết kế hệ thống'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=3);

INSERT INTO chapters (course_id, title, order_index)
SELECT c.id, '[DEMO26] Kiểm thử và triển khai', 3 FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm'
AND NOT EXISTS (SELECT 1 FROM chapters x WHERE x.course_id=c.id AND x.order_index=3);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Unit testing', 1, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND ch.title='[DEMO26] Kiểm thử và triển khai'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=1);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'Integration testing', 2, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND ch.title='[DEMO26] Kiểm thử và triển khai'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=2);

INSERT INTO lessons (chapter_id, title, order_index, total_length)
SELECT ch.id, 'CI/CD', 3, 600 FROM chapters ch JOIN courses c ON c.id=ch.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND ch.title='[DEMO26] Kiểm thử và triển khai'
AND NOT EXISTS (SELECT 1 FROM lessons l WHERE l.chapter_id=ch.id AND l.order_index=3);

INSERT INTO assessments (course_id, title, status, start_time, end_time, duration_minutes, max_attempts, shuffle_questions)
SELECT c.id, '[DEMO26] Kiểm tra Yêu cầu phần mềm', 'DRAFT', NULL, NULL, 20, 2, TRUE FROM courses c
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND NOT EXISTS (SELECT 1 FROM assessments a WHERE a.course_id=c.id AND a.title='[DEMO26] Kiểm tra Yêu cầu phần mềm');

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Yêu cầu nào là yêu cầu phi chức năng?', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Yêu cầu nào là yêu cầu phi chức năng?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Hệ thống phản hồi trong 2 giây', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Yêu cầu nào là yêu cầu phi chức năng?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Người dùng đăng nhập', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Yêu cầu nào là yêu cầu phi chức năng?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sinh viên tìm khóa học', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Yêu cầu nào là yêu cầu phi chức năng?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Giảng viên tạo bài kiểm tra', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Yêu cầu nào là yêu cầu phi chức năng?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 0, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND a.title='[DEMO26] Kiểm tra Yêu cầu phần mềm' AND qb.content='[DEMO26] Yêu cầu nào là yêu cầu phi chức năng?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Tài liệu yêu cầu có thể chứa những gì?', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Tài liệu yêu cầu có thể chứa những gì?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Functional requirements', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Tài liệu yêu cầu có thể chứa những gì?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Non-functional requirements', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Tài liệu yêu cầu có thể chứa những gì?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Use cases', 1, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Tài liệu yêu cầu có thể chứa những gì?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Bản dump sản xuất chứa mật khẩu', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Tài liệu yêu cầu có thể chứa những gì?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 1, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND a.title='[DEMO26] Kiểm tra Yêu cầu phần mềm' AND qb.content='[DEMO26] Tài liệu yêu cầu có thể chứa những gì?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Use case mô tả tương tác giữa actor và hệ thống.', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Use case mô tả tương tác giữa actor và hệ thống.');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Use case mô tả tương tác giữa actor và hệ thống.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Use case mô tả tương tác giữa actor và hệ thống.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 2, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND a.title='[DEMO26] Kiểm tra Yêu cầu phần mềm' AND qb.content='[DEMO26] Use case mô tả tương tác giữa actor và hệ thống.'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Trong chủ đề Functional requirements, phát biểu nào đúng nhất? (câu 4)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Trong chủ đề Functional requirements, phát biểu nào đúng nhất? (câu 4)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Functional requirements là kiến thức cần nắm trong chương này', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Trong chủ đề Functional requirements, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Functional requirements không liên quan đến nội dung học', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Trong chủ đề Functional requirements, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Có thể bỏ toàn bộ phần thực hành', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Trong chủ đề Functional requirements, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Không cần hiểu thuật ngữ trước khi học', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Trong chủ đề Functional requirements, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 3, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND a.title='[DEMO26] Kiểm tra Yêu cầu phần mềm' AND qb.content='[DEMO26] Trong chủ đề Functional requirements, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Khi học Non-functional requirements, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Khi học Non-functional requirements, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đọc mục tiêu bài học', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Khi học Non-functional requirements, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Thực hành ví dụ liên quan', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Khi học Non-functional requirements, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Bỏ qua mọi bài tập', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Khi học Non-functional requirements, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Tự kiểm tra kiến thức', 1, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Khi học Non-functional requirements, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 4, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND a.title='[DEMO26] Kiểm tra Yêu cầu phần mềm' AND qb.content='[DEMO26] Khi học Non-functional requirements, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Đúng hay Sai: Use case là một nội dung được giới thiệu trong chương này? (câu 6)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Đúng hay Sai: Use case là một nội dung được giới thiệu trong chương này? (câu 6)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Đúng hay Sai: Use case là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Đúng hay Sai: Use case là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 5, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND a.title='[DEMO26] Kiểm tra Yêu cầu phần mềm' AND qb.content='[DEMO26] Đúng hay Sai: Use case là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO assessments (course_id, title, status, start_time, end_time, duration_minutes, max_attempts, shuffle_questions)
SELECT c.id, '[DEMO26] Kiểm tra Thiết kế hệ thống', 'DRAFT', NULL, NULL, 20, 2, TRUE FROM courses c
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND NOT EXISTS (SELECT 1 FROM assessments a WHERE a.course_id=c.id AND a.title='[DEMO26] Kiểm tra Thiết kế hệ thống');

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Sơ đồ nào mô tả thứ tự trao đổi thông điệp theo thời gian?', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Sơ đồ nào mô tả thứ tự trao đổi thông điệp theo thời gian?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sequence diagram', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Sơ đồ nào mô tả thứ tự trao đổi thông điệp theo thời gian?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Class diagram', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Sơ đồ nào mô tả thứ tự trao đổi thông điệp theo thời gian?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'ERD', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Sơ đồ nào mô tả thứ tự trao đổi thông điệp theo thời gian?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Component diagram', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Sơ đồ nào mô tả thứ tự trao đổi thông điệp theo thời gian?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 0, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND a.title='[DEMO26] Kiểm tra Thiết kế hệ thống' AND qb.content='[DEMO26] Sơ đồ nào mô tả thứ tự trao đổi thông điệp theo thời gian?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Các yếu tố thường xuất hiện trong class diagram?', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Các yếu tố thường xuất hiện trong class diagram?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Class', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Các yếu tố thường xuất hiện trong class diagram?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Attribute', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Các yếu tố thường xuất hiện trong class diagram?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Operation', 1, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Các yếu tố thường xuất hiện trong class diagram?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Network packet', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Các yếu tố thường xuất hiện trong class diagram?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 1, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND a.title='[DEMO26] Kiểm tra Thiết kế hệ thống' AND qb.content='[DEMO26] Các yếu tố thường xuất hiện trong class diagram?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Deployment diagram mô tả các nút triển khai của hệ thống.', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Deployment diagram mô tả các nút triển khai của hệ thống.');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Deployment diagram mô tả các nút triển khai của hệ thống.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Deployment diagram mô tả các nút triển khai của hệ thống.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 2, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND a.title='[DEMO26] Kiểm tra Thiết kế hệ thống' AND qb.content='[DEMO26] Deployment diagram mô tả các nút triển khai của hệ thống.'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Trong chủ đề Class diagram, phát biểu nào đúng nhất? (câu 4)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Trong chủ đề Class diagram, phát biểu nào đúng nhất? (câu 4)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Class diagram là kiến thức cần nắm trong chương này', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Trong chủ đề Class diagram, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Class diagram không liên quan đến nội dung học', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Trong chủ đề Class diagram, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Có thể bỏ toàn bộ phần thực hành', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Trong chủ đề Class diagram, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Không cần hiểu thuật ngữ trước khi học', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Trong chủ đề Class diagram, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 3, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND a.title='[DEMO26] Kiểm tra Thiết kế hệ thống' AND qb.content='[DEMO26] Trong chủ đề Class diagram, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Khi học Sequence diagram, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Khi học Sequence diagram, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đọc mục tiêu bài học', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Khi học Sequence diagram, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Thực hành ví dụ liên quan', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Khi học Sequence diagram, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Bỏ qua mọi bài tập', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Khi học Sequence diagram, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Tự kiểm tra kiến thức', 1, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Khi học Sequence diagram, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 4, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND a.title='[DEMO26] Kiểm tra Thiết kế hệ thống' AND qb.content='[DEMO26] Khi học Sequence diagram, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Đúng hay Sai: Architecture là một nội dung được giới thiệu trong chương này? (câu 6)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Đúng hay Sai: Architecture là một nội dung được giới thiệu trong chương này? (câu 6)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Đúng hay Sai: Architecture là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Đúng hay Sai: Architecture là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 5, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND a.title='[DEMO26] Kiểm tra Thiết kế hệ thống' AND qb.content='[DEMO26] Đúng hay Sai: Architecture là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO assessments (course_id, title, status, start_time, end_time, duration_minutes, max_attempts, shuffle_questions)
SELECT c.id, '[DEMO26] Kiểm tra Kiểm thử và triển khai', 'DRAFT', NULL, NULL, 20, 2, TRUE FROM courses c
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND NOT EXISTS (SELECT 1 FROM assessments a WHERE a.course_id=c.id AND a.title='[DEMO26] Kiểm tra Kiểm thử và triển khai');

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Unit test tập trung kiểm thử đối tượng nào?', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Unit test tập trung kiểm thử đối tượng nào?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đơn vị chức năng nhỏ', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Unit test tập trung kiểm thử đối tượng nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Toàn bộ hạ tầng sản xuất', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Unit test tập trung kiểm thử đối tượng nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Tuyến mạng Internet', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Unit test tập trung kiểm thử đối tượng nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Kế hoạch marketing', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Unit test tập trung kiểm thử đối tượng nào?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 0, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND a.title='[DEMO26] Kiểm tra Kiểm thử và triển khai' AND qb.content='[DEMO26] Unit test tập trung kiểm thử đối tượng nào?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Các bước phổ biến của CI pipeline?', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Các bước phổ biến của CI pipeline?');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Build', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Các bước phổ biến của CI pipeline?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Test', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Các bước phổ biến của CI pipeline?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Static analysis', 1, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Các bước phổ biến của CI pipeline?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Thay mật khẩu người dùng', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Các bước phổ biến của CI pipeline?'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 1, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND a.title='[DEMO26] Kiểm tra Kiểm thử và triển khai' AND qb.content='[DEMO26] Các bước phổ biến của CI pipeline?'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Integration test kiểm tra sự phối hợp giữa các thành phần.', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Integration test kiểm tra sự phối hợp giữa các thành phần.');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Integration test kiểm tra sự phối hợp giữa các thành phần.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Integration test kiểm tra sự phối hợp giữa các thành phần.'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 2, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND a.title='[DEMO26] Kiểm tra Kiểm thử và triển khai' AND qb.content='[DEMO26] Integration test kiểm tra sự phối hợp giữa các thành phần.'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Trong chủ đề Unit testing, phát biểu nào đúng nhất? (câu 4)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Trong chủ đề Unit testing, phát biểu nào đúng nhất? (câu 4)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Unit testing là kiến thức cần nắm trong chương này', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Trong chủ đề Unit testing, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Unit testing không liên quan đến nội dung học', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Trong chủ đề Unit testing, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Có thể bỏ toàn bộ phần thực hành', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Trong chủ đề Unit testing, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Không cần hiểu thuật ngữ trước khi học', 0, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Trong chủ đề Unit testing, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 3, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND a.title='[DEMO26] Kiểm tra Kiểm thử và triển khai' AND qb.content='[DEMO26] Trong chủ đề Unit testing, phát biểu nào đúng nhất? (câu 4)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Khi học Integration testing, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)', 'MULTIPLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Khi học Integration testing, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đọc mục tiêu bài học', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Khi học Integration testing, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Thực hành ví dụ liên quan', 1, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Khi học Integration testing, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Bỏ qua mọi bài tập', 0, 2 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Khi học Integration testing, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=2);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Tự kiểm tra kiến thức', 1, 3 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Khi học Integration testing, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=3);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 4, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND a.title='[DEMO26] Kiểm tra Kiểm thử và triển khai' AND qb.content='[DEMO26] Khi học Integration testing, nên thực hiện những hoạt động nào? (câu 5, chọn nhiều)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

INSERT INTO question_bank (course_id, content, question_type)
SELECT c.id, '[DEMO26] Đúng hay Sai: CI/CD là một nội dung được giới thiệu trong chương này? (câu 6)', 'SINGLE_CHOICE' FROM courses c WHERE c.title='[DEMO26] Kỹ thuật phần mềm'
AND NOT EXISTS (SELECT 1 FROM question_bank qb WHERE qb.course_id=c.id AND qb.content='[DEMO26] Đúng hay Sai: CI/CD là một nội dung được giới thiệu trong chương này? (câu 6)');

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Đúng', 1, 0 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Đúng hay Sai: CI/CD là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=0);

INSERT INTO question_options (question_id, content, is_correct, order_index)
SELECT qb.id, 'Sai', 0, 1 FROM question_bank qb JOIN courses c ON c.id=qb.course_id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND qb.content='[DEMO26] Đúng hay Sai: CI/CD là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM question_options qo WHERE qo.question_id=qb.id AND qo.order_index=1);

INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
SELECT a.id, qb.id, 5, 1 FROM assessments a JOIN courses c ON c.id=a.course_id
JOIN question_bank qb ON qb.course_id=c.id
WHERE c.title='[DEMO26] Kỹ thuật phần mềm' AND a.title='[DEMO26] Kiểm tra Kiểm thử và triển khai' AND qb.content='[DEMO26] Đúng hay Sai: CI/CD là một nội dung được giới thiệu trong chương này? (câu 6)'
AND NOT EXISTS (SELECT 1 FROM assessment_questions aq WHERE aq.assessment_id=a.id AND aq.question_id=qb.id);

COMMIT;
