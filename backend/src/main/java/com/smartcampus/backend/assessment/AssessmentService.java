package com.smartcampus.backend.assessment;

import static com.smartcampus.backend.common.security.PasswordLimits.exceedsBCryptLimit;

import com.smartcampus.backend.assessment.AssessmentModels.*;
import com.smartcampus.backend.common.security.CourseAccess;
import java.sql.PreparedStatement;
import java.sql.Statement;
import java.time.LocalDateTime;
import java.math.BigDecimal;
import java.util.HashSet;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import java.util.List;
import java.util.Set;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class AssessmentService {
    private final JdbcTemplate jdbc;
    private final CourseAccess access;
    private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();

    public AssessmentService(JdbcTemplate jdbc, CourseAccess access) {
        this.jdbc = jdbc;
        this.access = access;
    }

    @Transactional
    public QuestionView createQuestion(Long courseId, QuestionInput input) {
        access.requireStaff(courseId);
        validateQuestion(input);
        Long id = insert("INSERT INTO question_bank (course_id, content, question_type) VALUES (?, ?, ?)",
                courseId, input.content().trim(), normalizedType(input.type()));
        insertOptions(id, input.options());
        return question(id, true);
    }

    @Transactional
    public QuestionView updateQuestion(Long courseId, Long questionId, QuestionInput input) {
        access.requireStaff(courseId);
        requireQuestionCourse(courseId, questionId);
        Integer uses = jdbc.queryForObject("SELECT COUNT(*) FROM assessment_questions WHERE question_id = ?",
                Integer.class, questionId);
        if (uses != null && uses > 0) throw new ResponseStatusException(HttpStatus.CONFLICT,
                "Question is already used by a quiz");
        validateQuestion(input);
        jdbc.update("UPDATE question_bank SET content = ?, question_type = ? WHERE id = ?",
                input.content().trim(), normalizedType(input.type()), questionId);
        jdbc.update("DELETE FROM question_options WHERE question_id = ?", questionId);
        insertOptions(questionId, input.options());
        return question(questionId, true);
    }

    @Transactional
    public void deleteQuestion(Long courseId, Long questionId) {
        access.requireStaff(courseId);
        requireQuestionCourse(courseId, questionId);
        Integer uses = jdbc.queryForObject("SELECT COUNT(*) FROM assessment_questions WHERE question_id = ?",
                Integer.class, questionId);
        if (uses != null && uses > 0) throw new ResponseStatusException(HttpStatus.CONFLICT,
                "Question is already used by a quiz");
        jdbc.update("DELETE FROM question_bank WHERE id = ?", questionId);
    }

    public List<QuestionView> questions(Long courseId) {
        access.requireStaff(courseId);
        return jdbc.query("SELECT id FROM question_bank WHERE course_id = ? ORDER BY id", (rs, row) ->
                question(rs.getLong(1), true), courseId);
    }

    /** A quiz owns its question collection; unrelated course questions are not exposed here. */
    public List<QuestionView> quizQuestions(Long courseId, Long quizId) {
        access.requireStaff(courseId);
        summary(courseId, quizId);
        return jdbc.query("""
                SELECT question_id FROM assessment_questions
                WHERE assessment_id = ? ORDER BY order_index
                """, (rs, row) -> question(rs.getLong("question_id"), true), quizId);
    }

    private void requireDraft(Long courseId, Long quizId) {
        access.requireStaff(courseId);
        if (!"DRAFT".equals(summary(courseId, quizId).status())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Questions can only be changed in a draft quiz");
        }
    }

    private void requireQuizQuestion(Long quizId, Long questionId) {
        Integer count = jdbc.queryForObject("""
                SELECT COUNT(*) FROM assessment_questions
                WHERE assessment_id = ? AND question_id = ?
                """, Integer.class, quizId, questionId);
        if (count == null || count == 0) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Question not found in quiz");
        }
    }

    @Transactional
    public QuestionView createQuizQuestion(Long courseId, Long quizId, QuestionInput input) {
        requireDraft(courseId, quizId);
        validateQuestion(input);
        Long questionId = insert("""
                INSERT INTO question_bank (course_id, content, question_type) VALUES (?, ?, ?)
                """, courseId, input.content().trim(), normalizedType(input.type()));
        insertOptions(questionId, input.options());
        Integer nextIndex = jdbc.queryForObject("""
                SELECT COALESCE(MAX(order_index), -1) + 1 FROM assessment_questions
                WHERE assessment_id = ?
                """, Integer.class, quizId);
        jdbc.update("""
                INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
                VALUES (?, ?, ?, 1)
                """, quizId, questionId, nextIndex);
        return question(questionId, true);
    }

    @Transactional
    public QuestionView updateQuizQuestion(Long courseId, Long quizId, Long questionId,
                                           QuestionInput input) {
        requireDraft(courseId, quizId);
        requireQuizQuestion(quizId, questionId);
        validateQuestion(input);
        // Clone-on-edit: never mutate a question reused by another quiz.
        Long newId = insert("""
                INSERT INTO question_bank (course_id, content, question_type) VALUES (?, ?, ?)
                """, courseId, input.content().trim(), normalizedType(input.type()));
        insertOptions(newId, input.options());
        jdbc.update("""
                UPDATE assessment_questions SET question_id = ?
                WHERE assessment_id = ? AND question_id = ?
                """, newId, quizId, questionId);
        return question(newId, true);
    }

    @Transactional
    public void deleteQuizQuestion(Long courseId, Long quizId, Long questionId) {
        requireDraft(courseId, quizId);
        requireQuizQuestion(quizId, questionId);
        jdbc.update("""
                DELETE FROM assessment_questions WHERE assessment_id = ? AND question_id = ?
                """, quizId, questionId);
        // Preserve immutable source questions and all other quiz associations.
    }

    @Transactional
    public QuizView createQuiz(Long courseId, QuizInput input) {
        access.requireStaff(courseId);
        validateQuiz(courseId, input);
        if (input.startTime() != null && input.endTime() != null
                && !input.endTime().isAfter(input.startTime())) badRequest("End time must be after start time");
        Set<Long> ids = new HashSet<>();
        for (QuizQuestionInput item : input.questions()) {
            if (!ids.add(item.questionId())) badRequest("Duplicate question in quiz");
            requireQuestionCourse(courseId, item.questionId());
        }
        Long id = insert("""
                INSERT INTO assessments (course_id, title, status, start_time, end_time, duration_minutes,
                                         max_attempts, password_hash, shuffle_questions)
                VALUES (?, ?, 'DRAFT', ?, ?, ?, ?, ?, ?)
                """, courseId, input.title().trim(), input.startTime(), input.endTime(),
                input.durationMinutes(), input.maxAttempts(), hashPassword(input.password()),
                Boolean.TRUE.equals(input.shuffleQuestions()));
        for (int i = 0; i < input.questions().size(); i++) {
            QuizQuestionInput item = input.questions().get(i);
            jdbc.update("""
                    INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
                    VALUES (?, ?, ?, ?)
                    """, id, item.questionId(), i, item.points());
        }
        return quiz(id, true);
    }

    private void validateQuiz(Long courseId, QuizInput input) {
        if (input == null) badRequest("Quiz details are required");
        if (exceedsBCryptLimit(input.password())) badRequest("Password exceeds 72 UTF-8 bytes");
        if (input.title() == null || input.title().isBlank()) badRequest("Quiz title is required");
        if (input.durationMinutes() != null && input.durationMinutes() <= 0) badRequest("Duration must be positive");
        if (input.maxAttempts() == null || input.maxAttempts() <= 0)
            badRequest("Maximum attempts must be positive");
        if (input.questions() == null || input.questions().isEmpty()) badRequest("Quiz must contain questions");
        for (QuizQuestionInput item : input.questions()) {
            if (item == null || item.questionId() == null || item.points() == null
                    || item.points().compareTo(BigDecimal.ZERO) <= 0) badRequest("Invalid quiz question points");
            requireQuestionCourse(courseId, item.questionId());
        }
    }

    private String hashPassword(String password) {
        return password == null || password.isBlank() ? null : passwordEncoder.encode(password);
    }

    @Transactional
    public QuizView updateQuiz(Long courseId, Long quizId, QuizInput input) {
        access.requireStaff(courseId);
        QuizSummary current = summary(courseId, quizId);
        if (!"DRAFT".equals(current.status())) throw new ResponseStatusException(HttpStatus.CONFLICT,
                "Only draft quizzes may be edited");
        validateQuiz(courseId, input);
        if (input.startTime() != null && input.endTime() != null
                && !input.endTime().isAfter(input.startTime())) badRequest("Invalid time window");
        Set<Long> unique = new HashSet<>();
        for (QuizQuestionInput question : input.questions()) {
            if (!unique.add(question.questionId())) badRequest("Duplicate question");
        }
        jdbc.update("""
                UPDATE assessments SET title = ?, start_time = ?, end_time = ?, duration_minutes = ?,
                max_attempts = ?, shuffle_questions = ? WHERE id = ? AND course_id = ?
                """, input.title().trim(), input.startTime(), input.endTime(), input.durationMinutes(),
                input.maxAttempts(), Boolean.TRUE.equals(input.shuffleQuestions()), quizId, courseId);
        // null keeps current password; blank clears it, nonempty replaces it.
        if (input.password() != null) {
            jdbc.update("UPDATE assessments SET password_hash = ? WHERE id = ?",
                    hashPassword(input.password()), quizId);
        }
        jdbc.update("DELETE FROM assessment_questions WHERE assessment_id = ?", quizId);
        for (int i = 0; i < input.questions().size(); i++) {
            QuizQuestionInput question = input.questions().get(i);
            jdbc.update("""
                    INSERT INTO assessment_questions (assessment_id, question_id, order_index, points)
                    VALUES (?, ?, ?, ?)
                    """, quizId, question.questionId(), i, question.points());
        }
        return quiz(quizId, true);
    }

    public QuizStatistics statistics(Long courseId, Long quizId) {
        access.requireStaff(courseId);
        summary(courseId, quizId);
        Long enrolled = jdbc.queryForObject("""
                SELECT COUNT(*) FROM enrollments WHERE course_id = ? AND status = 'ACTIVE'
                """, Long.class, courseId);
        List<StudentAttemptView> attempts = jdbc.query("""
                SELECT a.id, a.student_id, u.username, a.attempt_number, a.status, a.score, a.start_time, a.submit_time
                FROM assessment_attempts a JOIN users u ON u.id = a.student_id
                WHERE a.assessment_id = ? ORDER BY a.student_id, a.attempt_number
                """, (rs, i) -> new StudentAttemptView(rs.getLong("id"), rs.getLong("student_id"),
                rs.getString("username"), rs.getInt("attempt_number"), rs.getString("status"),
                rs.getBigDecimal("score"), rs.getObject("start_time", LocalDateTime.class),
                rs.getObject("submit_time", LocalDateTime.class)), quizId);
        List<BigDecimal> scores = attempts.stream().map(StudentAttemptView::score)
                .filter(java.util.Objects::nonNull).toList();
        BigDecimal average = scores.isEmpty() ? BigDecimal.ZERO : scores.stream()
                .reduce(BigDecimal.ZERO, BigDecimal::add)
                .divide(BigDecimal.valueOf(scores.size()), 2, java.math.RoundingMode.HALF_UP);
        return new QuizStatistics(enrolled == null ? 0 : enrolled,
                attempts.stream().map(StudentAttemptView::studentId).distinct().count(),
                scores.size(), average, scores.stream().max(BigDecimal::compareTo).orElse(BigDecimal.ZERO),
                scores.stream().min(BigDecimal::compareTo).orElse(BigDecimal.ZERO), attempts);
    }

    @Transactional
    public QuizView publish(Long courseId, Long quizId) {
        access.requireStaff(courseId);
        QuizSummary summary = summary(courseId, quizId);
        if (!"DRAFT".equals(summary.status())) throw new ResponseStatusException(HttpStatus.CONFLICT,
                "Only draft quizzes can be published");
        if (summary.endTime() != null && !summary.endTime().isAfter(QuizTime.now())) {
            badRequest("Cannot publish a quiz that has already ended");
        }
        Integer questionCount = jdbc.queryForObject("""
                SELECT COUNT(*) FROM assessment_questions WHERE assessment_id = ?
                """, Integer.class, quizId);
        if (questionCount == null || questionCount == 0) {
            badRequest("Cannot publish a quiz without questions");
        }
        jdbc.update("UPDATE assessments SET status = 'PUBLISHED' WHERE id = ?", quizId);
        return quiz(quizId, true);
    }

    @Transactional(isolation = org.springframework.transaction.annotation.Isolation.READ_COMMITTED)
    public void changePublication(Long courseId, Long quizId, String target) {
        access.requireStaff(courseId);
        List<String> states = jdbc.queryForList(
                "SELECT status FROM assessments WHERE id = ? AND course_id = ? FOR UPDATE",
                String.class, quizId, courseId);
        if (states.isEmpty()) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Quiz not found");
        boolean delete = "DELETE".equals(target);
        boolean closing = "CLOSED".equals(target);
        if (!(delete ? "DRAFT" : "PUBLISHED").equals(states.getFirst())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Invalid quiz state");
        }
        Integer attempts = jdbc.queryForObject("""
                SELECT COUNT(*) FROM assessment_attempts WHERE assessment_id = ?
                AND (? = FALSE OR status = 'IN_PROGRESS')
                """, Integer.class, quizId, closing);
        if (attempts != null && attempts > 0) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, closing
                    ? "Wait for all open attempts to finish" : "Cannot change a quiz with attempt history");
        }
        if (delete) {
            jdbc.update("DELETE FROM assessment_questions WHERE assessment_id = ?", quizId);
            jdbc.update("DELETE FROM assessments WHERE id = ?", quizId);
        } else {
            jdbc.update("UPDATE assessments SET status = ? WHERE id = ?", target, quizId);
        }
    }

    public List<QuizSummary> quizzes(Long courseId) {
        access.requireParticipant(courseId);
        boolean student = access.hasRole("STUDENT");
        return jdbc.query("""
                SELECT id, course_id, title, status, start_time, end_time, duration_minutes, max_attempts,
                       password_hash IS NOT NULL AS password_required, shuffle_questions
                FROM assessments WHERE course_id = ? AND (? = FALSE OR status = 'PUBLISHED') ORDER BY id DESC
                """, (rs, row) -> new QuizSummary(rs.getLong("id"), rs.getLong("course_id"),
                rs.getString("title"), rs.getString("status"),
                rs.getObject("start_time", LocalDateTime.class),
                rs.getObject("end_time", LocalDateTime.class),
                (Integer) rs.getObject("duration_minutes"), rs.getInt("max_attempts"),
                rs.getBoolean("password_required"), rs.getBoolean("shuffle_questions")), courseId, student);
    }

    /**
     * Staff see the quiz with its answer key at any time.
     * A student sees the questions (without answers) only inside the availability window
     * (BR-ASSESSMENT-001); the list endpoint still shows the summary with its start/end times.
     */
    public QuizView getQuiz(Long courseId, Long quizId) {
        access.requireParticipant(courseId);
        QuizSummary summary = summary(courseId, quizId);
        boolean student = access.hasRole("STUDENT");
        if (student && !"PUBLISHED".equals(summary.status()))
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Quiz not found");
        if (student) {
            requireOpen(summary);
            if (summary.passwordRequired()) {
                throw new ResponseStatusException(HttpStatus.FORBIDDEN,
                        "Start an attempt with the password to access questions");
            }
        }
        return quiz(quizId, !student);
    }

    /** Called internally only by AttemptService, which verifies the password before returning data. */
    QuizView getQuizForAttempt(Long courseId, Long quizId) {
        access.requireParticipant(courseId);
        QuizSummary summary = summary(courseId, quizId);
        if (!"PUBLISHED".equals(summary.status())) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Quiz not found");
        }
        return quiz(quizId, false);
    }

    void requireQuizOpen(Long courseId, Long quizId) {
        requireOpen(summary(courseId, quizId));
    }

    private static void requireOpen(QuizSummary summary) {
        LocalDateTime now = QuizTime.now();
        if (summary.startTime() != null && now.isBefore(summary.startTime()))
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Quiz is not open yet");
        if (summary.endTime() != null && now.isAfter(summary.endTime()))
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Quiz is closed");
    }

    private QuizView quiz(Long quizId, boolean includeAnswers) {
        QuizSummary summary = jdbc.queryForObject("""
                SELECT id, course_id, title, status, start_time, end_time, duration_minutes, max_attempts,
                       password_hash IS NOT NULL AS password_required, shuffle_questions
                FROM assessments WHERE id = ?
                """, (rs, row) -> new QuizSummary(rs.getLong("id"), rs.getLong("course_id"),
                rs.getString("title"), rs.getString("status"),
                rs.getObject("start_time", LocalDateTime.class),
                rs.getObject("end_time", LocalDateTime.class),
                (Integer) rs.getObject("duration_minutes"), rs.getInt("max_attempts"),
                rs.getBoolean("password_required"), rs.getBoolean("shuffle_questions")), quizId);
        List<QuizQuestionView> items = jdbc.query("""
                SELECT question_id, order_index, points FROM assessment_questions
                WHERE assessment_id = ? ORDER BY order_index
                """, (rs, row) -> new QuizQuestionView(question(rs.getLong("question_id"), includeAnswers),
                rs.getInt("order_index"), rs.getBigDecimal("points")), quizId);
        return new QuizView(summary, items);
    }

    private QuizSummary summary(Long courseId, Long quizId) {
        return quizzes(courseId).stream().filter(q -> q.id().equals(quizId)).findFirst()
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Quiz not found"));
    }

    private QuestionView question(Long id, boolean includeAnswers) {
        QuestionView base = jdbc.queryForObject("SELECT id, course_id, content, question_type FROM question_bank WHERE id = ?",
                (rs, row) -> new QuestionView(rs.getLong("id"), rs.getLong("course_id"),
                        rs.getString("content"), rs.getString("question_type"), List.of()), id);
        List<OptionView> options = jdbc.query("""
                SELECT id, content, is_correct, order_index FROM question_options
                WHERE question_id = ? ORDER BY order_index
                """, (rs, row) -> new OptionView(rs.getLong("id"), rs.getString("content"),
                includeAnswers ? rs.getBoolean("is_correct") : null, rs.getInt("order_index")), id);
        return new QuestionView(base.id(), base.courseId(), base.content(), base.type(), options);
    }

    private void requireQuestionCourse(Long courseId, Long questionId) {
        Integer count = jdbc.queryForObject("SELECT COUNT(*) FROM question_bank WHERE id = ? AND course_id = ?",
                Integer.class, questionId, courseId);
        if (count == null || count == 0) throw new ResponseStatusException(HttpStatus.NOT_FOUND,
                "Question not found in course");
    }

    private void validateQuestion(QuestionInput input) {
        if (input == null || input.type() == null) badRequest("Question type is required");
        if (!Set.of("SINGLE_CHOICE", "MULTIPLE_CHOICE", "TRUE_FALSE").contains(input.type()))
            badRequest("Unsupported question type");
        if (input.content() == null || input.content().isBlank()) badRequest("Question content is required");
        List<OptionInput> options = input.options() == null ? List.of() : input.options();
        if (options.size() < 2) badRequest("At least two options are required");
        if (options.stream().anyMatch(java.util.Objects::isNull)) badRequest("Invalid option");
        long correct = options.stream().filter(OptionInput::correct).count();
        if (("MULTIPLE_CHOICE".equals(input.type()) && correct < 2)
                || (!"MULTIPLE_CHOICE".equals(input.type()) && correct != 1))
            badRequest("Invalid number of correct options");
        if ("TRUE_FALSE".equals(input.type()) && options.size() != 2)
            badRequest("True/false questions require exactly two options");
        for (OptionInput option : options) if (option == null || option.content() == null
                || option.content().isBlank()) badRequest("Option content is required");
    }

    // Old TRUE_FALSE requests and records remain readable, but newly saved questions use single choice.
    private static String normalizedType(String type) {
        return "TRUE_FALSE".equals(type) ? "SINGLE_CHOICE" : type;
    }

    private void insertOptions(Long questionId, List<OptionInput> options) {
        if (options == null) return;
        for (int i = 0; i < options.size(); i++) {
            OptionInput option = options.get(i);
            jdbc.update("INSERT INTO question_options (question_id, content, is_correct, order_index) VALUES (?, ?, ?, ?)",
                    questionId, option.content().trim(), option.correct(), i);
        }
    }

    private Long insert(String sql, Object... values) {
        GeneratedKeyHolder holder = new GeneratedKeyHolder();
        jdbc.update(connection -> {
            PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            for (int i = 0; i < values.length; i++) statement.setObject(i + 1, values[i]);
            return statement;
        }, holder);
        return holder.getKey().longValue();
    }

    private static void badRequest(String message) {
        throw new ResponseStatusException(HttpStatus.BAD_REQUEST, message);
    }
}
