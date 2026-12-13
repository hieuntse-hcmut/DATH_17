package com.smartcampus.backend.assessment;

import static com.smartcampus.backend.common.security.PasswordLimits.exceedsBCryptLimit;

import com.smartcampus.backend.assessment.AssessmentModels.QuizView;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import java.util.Collections;
import java.util.ArrayList;
import com.smartcampus.backend.assessment.AttemptModels.*;
import com.smartcampus.backend.common.security.CourseAccess;
import com.smartcampus.backend.common.security.FailureWindow;
import org.springframework.transaction.annotation.Isolation;
import java.math.BigDecimal;
import java.sql.PreparedStatement;
import java.sql.Statement;
import java.time.Duration;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class AttemptService {
    private static final Logger log = LoggerFactory.getLogger(AttemptService.class);

    /** Dung sai mạng khi nộp/lưu sát giờ. */
    private static final long GRACE_SECONDS = 30;

    private record Attempt(Long id, int number, LocalDateTime startTime) {}
    private record Limits(Integer durationMinutes, LocalDateTime endTime) {}
    private record QuestionRow(Long id, BigDecimal points) {}

    private final JdbcTemplate jdbc;
    private final CourseAccess access;
    private final AssessmentService assessments;
    private final FailureWindow failures;
    private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();

    public AttemptService(JdbcTemplate jdbc, CourseAccess access, AssessmentService assessments, FailureWindow failures) {
        this.failures = failures;
        this.jdbc = jdbc;
        this.access = access;
        this.assessments = assessments;
    }

    // ---------------------------------------------------------------- bắt đầu / tiếp tục

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public AttemptStart start(Long courseId, Long quizId, String password) {
        Long studentId = requireStudent(courseId);
        // Serialize starts for one enrollment. Concurrent students can still start in parallel.
        if (jdbc.queryForList("""
                SELECT id FROM enrollments WHERE course_id = ? AND student_id = ? AND status = 'ACTIVE'
                FOR UPDATE
                """, Long.class, courseId, studentId).isEmpty()) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Active enrollment required");
        }
        jdbc.queryForList("SELECT id FROM assessments WHERE id = ? AND course_id = ? FOR SHARE",
                Long.class, quizId, courseId);
        // Kiểm tra: đã publish, đang trong khung giờ mở; câu hỏi trả về không có đáp án đúng
        QuizView quiz = assessments.getQuizForAttempt(courseId, quizId);
        Limits limits = limits(courseId, quizId);
        LocalDateTime now = QuizTime.now().truncatedTo(ChronoUnit.SECONDS);

        Attempt open = findOpen(quizId, studentId);
        if (open != null && timeExpired(deadline(open.startTime(), limits), now)) {
            if (!pastGrace(deadline(open.startTime(), limits), now)) {
                throw new ResponseStatusException(HttpStatus.CONFLICT, "Time is up. Submission is pending");
            }
            close(open.id(), quizId, loadDrafts(open.id())); // lượt cũ đã quá hạn: chấm theo đáp án đã lưu
            open = null;
        }
        boolean resumed = open != null;
        if (!resumed) {
            assessments.requireQuizOpen(courseId, quizId);
            String hash = jdbc.queryForObject("""
                    SELECT password_hash FROM assessments WHERE id = ? AND course_id = ?
                    """, String.class, quizId, courseId);
            if (hash != null) {
                String key = "quiz:" + quizId + ":" + studentId;
                if (failures.blocked(key) || password == null || exceedsBCryptLimit(password)
                        || !passwordEncoder.matches(password, hash)) {
                    failures.failed(key);
                    throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Incorrect quiz password");
                }
                failures.clear(key);
            }
            Integer used = jdbc.queryForObject(
                    "SELECT COUNT(*) FROM assessment_attempts WHERE assessment_id = ? AND student_id = ?",
                    Integer.class, quizId, studentId);
            int count = used == null ? 0 : used;
            if (count >= quiz.quiz().maxAttempts())
                throw new ResponseStatusException(HttpStatus.CONFLICT, "No attempts left for this quiz");
            Long id = insert("""
                    INSERT INTO assessment_attempts (assessment_id, student_id, attempt_number, start_time, status)
                    VALUES (?, ?, ?, ?, 'IN_PROGRESS')
                    """, quizId, studentId, count + 1, now);
            recordActivity(studentId, courseId);
            open = new Attempt(id, count + 1, now);
        }

        LocalDateTime deadline = deadline(open.startTime(), limits);
        Long remaining = deadline == null ? null
                : Math.max(0, Duration.between(now, deadline).getSeconds());
        Map<Long, String> saved = resumed ? rawDrafts(open.id()) : Map.of();
        if (quiz.quiz().shuffleQuestions()) {
            List<com.smartcampus.backend.assessment.AssessmentModels.QuizQuestionView> reordered =
                    new ArrayList<>(quiz.questions());
            Collections.shuffle(reordered, new java.util.Random(open.id()));
            quiz = new QuizView(quiz.quiz(), reordered);
        }
        return new AttemptStart(open.id(), open.number(), remaining, quiz, saved);
    }

    // ---------------------------------------------------------------- tự động lưu

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public void saveAnswers(Long courseId, Long quizId, Long attemptId, SubmitRequest request) {
        Long studentId = requireStudent(courseId);
        Limits limits = limits(courseId, quizId);
        Object[] row = attemptRow(attemptId, quizId, studentId);
        if (!"IN_PROGRESS".equals(row[1]))
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Attempt already submitted");
        if (pastGrace(deadline((LocalDateTime) row[0], limits), QuizTime.now()))
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Time is up");

        Set<Long> valid = new HashSet<>(jdbc.queryForList(
                "SELECT question_id FROM assessment_questions WHERE assessment_id = ?", Long.class, quizId));
        if (request == null || request.answers() == null) return;
        if (!request.answers().isEmpty()) recordActivity(studentId, courseId);
        for (Map.Entry<Long, Object> e : request.answers().entrySet()) {
            if (!valid.contains(e.getKey())) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Question does not belong to quiz");
            }
            // Omitted questions keep their draft. An explicit null clears one answer.
            jdbc.update("DELETE FROM attempt_answers WHERE attempt_id = ? AND question_id = ?",
                    attemptId, e.getKey());
            if (e.getValue() == null) continue;
            Set<Long> chosen = selectedOptions(e.getValue());
            validateSelectedOptions(e.getKey(), chosen);
            jdbc.update("""
                    INSERT INTO attempt_answers (attempt_id, question_id, answer_data)
                    VALUES (?, ?, CAST(? AS JSON))
                    """, attemptId, e.getKey(), toJson(chosen));
        }
    }

    // ---------------------------------------------------------------- nộp bài

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public AttemptResult submit(Long courseId, Long quizId, Long attemptId, SubmitRequest request) {
        Long studentId = requireStudent(courseId);
        Limits limits = limits(courseId, quizId);
        Object[] row = attemptRow(attemptId, quizId, studentId);

        if ("IN_PROGRESS".equals(row[1])) { // nộp lần 2 thì chỉ trả lại kết quả cũ
            boolean late = pastGrace(deadline((LocalDateTime) row[0], limits), QuizTime.now());
            Map<Long, Set<Long>> answers = loadDrafts(attemptId);
            if (!late) {
                if (request != null && request.answers() != null) answers.putAll(normalizeAnswers(request.answers()));
                recordActivity(studentId, courseId);
            }
            if (!answers.isEmpty()) {
                List<Long> valid = jdbc.queryForList(
                        "SELECT question_id FROM assessment_questions WHERE assessment_id = ?", Long.class, quizId);
                if (!valid.containsAll(answers.keySet())) {
                    throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Question does not belong to quiz");
                }
            }
            try {
                close(attemptId, quizId, answers);
            } catch (RuntimeException e) {
                log.error("Failed to grade attempt {} of quiz {}", attemptId, quizId, e);
                throw e;
            }
        }
        return result(attemptId, quizId);
    }

    // ---------------------------------------------------------------- lịch sử

    // Grade abandoned attempts independently of read requests and preserve the submission grace period.
    @org.springframework.scheduling.annotation.Scheduled(fixedDelayString = "${quiz.grading-delay-ms:30000}",
            initialDelayString = "${quiz.grading-delay-ms:30000}")
    @Transactional(isolation = Isolation.READ_COMMITTED)
    public void gradeExpired() {
        List<long[]> rows = jdbc.query("""
                SELECT t.id, t.assessment_id FROM assessment_attempts t
                JOIN assessments a ON a.id = t.assessment_id
                WHERE t.status = 'IN_PROGRESS' AND (a.end_time < ?
                  OR TIMESTAMPADD(MINUTE, a.duration_minutes, t.start_time) < ?)
                ORDER BY t.id LIMIT 100 FOR UPDATE SKIP LOCKED
                """, (rs, i) -> new long[]{rs.getLong(1), rs.getLong(2)},
                QuizTime.now().minusSeconds(GRACE_SECONDS), QuizTime.now().minusSeconds(GRACE_SECONDS));
        for (long[] row : rows) close(row[0], row[1], loadDrafts(row[0]));
    }

    @Transactional(readOnly = true)
    public List<AttemptSummary> mine(Long courseId) {
        access.requireParticipant(courseId);
        if (!access.hasRole("STUDENT")) return List.of();
        Long studentId = access.userId();
        return jdbc.query("""
                SELECT a.id, a.assessment_id, a.attempt_number, a.status, a.score, a.start_time, a.submit_time,
                       (SELECT COALESCE(SUM(aq.points), 0) FROM assessment_questions aq
                        WHERE aq.assessment_id = a.assessment_id) AS total_points
                FROM assessment_attempts a JOIN assessments s ON s.id = a.assessment_id
                WHERE s.course_id = ? AND a.student_id = ?
                ORDER BY a.assessment_id, a.attempt_number
                """, (rs, i) -> new AttemptSummary(rs.getLong("id"), rs.getLong("assessment_id"),
                rs.getInt("attempt_number"), rs.getString("status"), rs.getBigDecimal("score"),
                rs.getBigDecimal("total_points"), rs.getObject("start_time", LocalDateTime.class),
                rs.getObject("submit_time", LocalDateTime.class)),
                courseId, studentId);
    }

    // ---------------------------------------------------------------- chấm điểm

    private void recordActivity(Long studentId, Long courseId) {
        jdbc.update("""
                INSERT INTO quiz_activity_days(student_id, course_id, activity_date)
                VALUES (?, ?, CURRENT_DATE)
                ON DUPLICATE KEY UPDATE activity_date = CURRENT_DATE
                """, studentId, courseId);
    }

    private void close(Long attemptId, Long quizId, Map<Long, Set<Long>> answers) {
        List<QuestionRow> questions = jdbc.query("""
                SELECT q.id, aq.points
                FROM assessment_questions aq JOIN question_bank q ON q.id = aq.question_id
                WHERE aq.assessment_id = ? ORDER BY aq.order_index
                """, (rs, i) -> new QuestionRow(rs.getLong(1), rs.getBigDecimal(2)), quizId);

        jdbc.update("DELETE FROM attempt_answers WHERE attempt_id = ?", attemptId);

        BigDecimal earned = BigDecimal.ZERO;
        for (QuestionRow q : questions) {
            Set<Long> answer = answers.getOrDefault(q.id(), Set.of());
            validateSelectedOptions(q.id(), answer);
            Set<Long> right = new HashSet<>(jdbc.queryForList(
                    "SELECT id FROM question_options WHERE question_id = ? AND is_correct = TRUE",
                    Long.class, q.id()));
            boolean correct = !answer.isEmpty() && right.equals(answer);
            BigDecimal score = correct ? q.points() : BigDecimal.ZERO;
            earned = earned.add(score);
            jdbc.update("""
                    INSERT INTO attempt_answers (attempt_id, question_id, answer_data, is_correct, score)
                    VALUES (?, ?, CAST(? AS JSON), ?, ?)
                    """, attemptId, q.id(), answer.isEmpty() ? null : toJson(answer), correct, score);
        }
        jdbc.update("UPDATE assessment_attempts SET submit_time = ?, score = ?, status = 'GRADED' WHERE id = ?",
                QuizTime.now(), earned, attemptId);
    }

    // ---------------------------------------------------------------- đáp án nháp

    private List<Object[]> draftRows(Long attemptId) {
        return jdbc.query("""
                SELECT question_id, answer_data FROM attempt_answers
                WHERE attempt_id = ? AND answer_data IS NOT NULL
                """, (rs, i) -> new Object[]{rs.getLong(1), rs.getString(2)}, attemptId);
    }

    private Map<Long, String> rawDrafts(Long attemptId) {
        Map<Long, String> out = new LinkedHashMap<>();
        for (Object[] r : draftRows(attemptId)) out.put((Long) r[0], (String) r[1]);
        return out;
    }

    private Map<Long, Set<Long>> loadDrafts(Long attemptId) {
        Map<Long, Set<Long>> out = new HashMap<>();
        for (Object[] row : draftRows(attemptId)) {
            try {
                out.put((Long) row[0], parseStored((String) row[1]));
            } catch (Exception ignored) {
                // Ignore malformed historic draft data.
            }
        }
        return out;
    }

    private Map<Long, Set<Long>> normalizeAnswers(Map<Long, Object> answers) {
        Map<Long, Set<Long>> normalized = new HashMap<>();
        for (Map.Entry<Long, Object> entry : answers.entrySet()) {
            Set<Long> chosen = selectedOptions(entry.getValue());
            validateSelectedOptions(entry.getKey(), chosen);
            normalized.put(entry.getKey(), chosen);
        }
        return normalized;
    }

    private Set<Long> selectedOptions(Object value) {
        if (value == null) return Set.of();
        Set<Long> selected = new HashSet<>();
        if (value instanceof Number number) {
            selected.add(optionId(number));
        } else if (value instanceof List<?> list) {
            for (Object item : list) {
                if (!(item instanceof Number number) || !selected.add(optionId(number))) {
                    throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Invalid selected options");
                }
            }
        } else {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Invalid answer format");
        }
        if (selected.stream().anyMatch(id -> id <= 0)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Invalid option ID");
        }
        return selected;
    }

    private static Long optionId(Number value) {
        if (!(value instanceof Integer || value instanceof Long
                || value instanceof java.math.BigInteger || value instanceof Short)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Option ID must be an integer");
        }
        try {
            return new java.math.BigInteger(value.toString()).longValueExact();
        } catch (ArithmeticException error) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Option ID out of range");
        }
    }

    /** Store arrays as valid JSON, with deterministic sorted option IDs. */
    private static String toJson(Set<Long> answers) {
        return answers.stream().sorted().map(String::valueOf)
                .collect(java.util.stream.Collectors.joining(",", "[", "]"));
    }

    /** Accept historic JSON scalars as well as the new JSON arrays. */
    private Set<Long> parseStored(String value) {
        if (value == null || value.isBlank()) return Set.of();
        String normalized = value.trim();
        if (normalized.startsWith("[") && normalized.endsWith("]")) {
            normalized = normalized.substring(1, normalized.length() - 1);
        }
        if (normalized.isBlank()) return Set.of();
        Set<Long> selected = new HashSet<>();
        for (String part : normalized.split(",")) {
            selected.add(Long.parseLong(part.trim()));
        }
        return selected;
    }

    private void validateSelectedOptions(Long questionId, Set<Long> selected) {
        if (selected.isEmpty()) return;
        List<Long> valid = jdbc.queryForList(
                "SELECT id FROM question_options WHERE question_id = ?", Long.class, questionId);
        if (!valid.containsAll(selected)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Option does not belong to question");
        }
        String type = jdbc.queryForObject(
                "SELECT question_type FROM question_bank WHERE id = ?", String.class, questionId);
        if (!"MULTIPLE_CHOICE".equals(type) && selected.size() != 1) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Only one option allowed");
        }
    }

    // ---------------------------------------------------------------- kết quả

    private AttemptResult result(Long attemptId, Long quizId) {
        Object[] attempt = jdbc.queryForObject(
                "SELECT status, score FROM assessment_attempts WHERE id = ?",
                (rs, i) -> new Object[]{rs.getString("status"), rs.getBigDecimal("score")}, attemptId);
        List<AnswerResult> answers = jdbc.query("""
                SELECT aa.question_id, aa.is_correct, aa.score
                FROM attempt_answers aa JOIN assessment_questions aq ON aq.question_id = aa.question_id
                WHERE aa.attempt_id = ? AND aq.assessment_id = ? ORDER BY aq.order_index
                """, (rs, i) -> {
            return new AnswerResult(rs.getLong("question_id"), rs.getBoolean("is_correct"),
                    rs.getBigDecimal("score"));
        }, attemptId, quizId);
        BigDecimal total = jdbc.queryForObject(
                "SELECT COALESCE(SUM(points), 0) FROM assessment_questions WHERE assessment_id = ?",
                BigDecimal.class, quizId);
        BigDecimal score = attempt[1] == null ? BigDecimal.ZERO : (BigDecimal) attempt[1];
        return new AttemptResult(attemptId, (String) attempt[0], score, total, answers);
    }

    // ---------------------------------------------------------------- tiện ích

    private Long requireStudent(Long courseId) {
        access.requireParticipant(courseId);
        if (!access.hasRole("STUDENT"))
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Only students can take quizzes");
        return access.userId();
    }

    /** Trả {start_time, status} của lượt làm thuộc về sinh viên này. */
    private Object[] attemptRow(Long attemptId, Long quizId, Long studentId) {
        List<Object[]> rows = jdbc.query("""
                SELECT start_time, status FROM assessment_attempts
                WHERE id = ? AND assessment_id = ? AND student_id = ? FOR UPDATE
                """, (rs, i) -> new Object[]{rs.getObject("start_time", LocalDateTime.class),
                rs.getString("status")}, attemptId, quizId, studentId);
        if (rows.isEmpty()) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Attempt not found");
        return rows.get(0);
    }

    private Limits limits(Long courseId, Long quizId) {
        List<Limits> rows = jdbc.query(
                "SELECT duration_minutes, end_time FROM assessments WHERE id = ? AND course_id = ?",
                (rs, i) -> new Limits((Integer) rs.getObject("duration_minutes"),
                        rs.getObject("end_time", LocalDateTime.class)),
                quizId, courseId);
        if (rows.isEmpty()) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Quiz not found");
        return rows.get(0);
    }

    private Attempt findOpen(Long quizId, Long studentId) {
        List<Attempt> rows = jdbc.query("""
                SELECT id, attempt_number, start_time FROM assessment_attempts
                WHERE assessment_id = ? AND student_id = ? AND status = 'IN_PROGRESS'
                ORDER BY attempt_number DESC LIMIT 1 FOR UPDATE
                """, (rs, i) -> new Attempt(rs.getLong("id"), rs.getInt("attempt_number"),
                rs.getObject("start_time", LocalDateTime.class)), quizId, studentId);
        return rows.isEmpty() ? null : rows.get(0);
    }

    /** Hạn nộp = min(start + thời lượng, giờ đóng). null = không giới hạn. */
    private static LocalDateTime deadline(LocalDateTime start, Limits limits) {
        LocalDateTime d = limits.durationMinutes() == null ? null : start.plusMinutes(limits.durationMinutes());
        if (limits.endTime() != null && (d == null || limits.endTime().isBefore(d))) d = limits.endTime();
        return d;
    }

    private static boolean timeExpired(LocalDateTime deadline, LocalDateTime now) {
        return deadline != null && !now.isBefore(deadline);
    }

    private static boolean pastGrace(LocalDateTime deadline, LocalDateTime now) {
        return deadline != null && now.isAfter(deadline.plusSeconds(GRACE_SECONDS));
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
}