package com.smartcampus.backend.analytics.service;

import com.smartcampus.backend.common.security.CourseAccessGuard;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.sql.Statement;
import java.util.List;

@Service
public class RiskScoringService {
    private final JdbcTemplate jdbc;
    private final CourseAccessGuard guard;
    private final double medium;
    private final double high;

    public RiskScoringService(JdbcTemplate jdbc, CourseAccessGuard guard,
                              @Value("${analytics.medium-threshold:40}") double medium,
                              @Value("${analytics.high-threshold:70}") double high) {
        if (!(medium > 0 && medium < high && high <= 100)) {
            throw new IllegalArgumentException("Invalid risk thresholds");
        }
        this.jdbc = jdbc;
        this.guard = guard;
        this.medium = medium;
        this.high = high;
    }

    @Transactional
    public int recompute(Long actorId, Long courseId) {
        guard.requireCourseManager(guard.requireUser(actorId), courseId);
        return scoreCourse(courseId);
    }

    @Transactional
    public int scoreCourse(Long courseId) {
        // Serialize manual and scheduled scoring for the same course.
        jdbc.queryForObject("SELECT id FROM courses WHERE id = ? FOR UPDATE", Long.class, courseId);
        List<Long> students = jdbc.queryForList("""
                SELECT student_id FROM enrollments WHERE course_id = ? AND status = 'ACTIVE'
                  AND enrolled_at <= CURRENT_TIMESTAMP - INTERVAL 3 DAY
                """, Long.class, courseId);
        int count = 0;
        for (Long student : students) {
            Integer days = jdbc.queryForObject("""
                    SELECT CASE WHEN COUNT(DISTINCT activity_date) >= 2
                                THEN GREATEST(0, DATEDIFF(CURRENT_DATE, MAX(activity_date))) END
                    FROM (
                        SELECT DATE(a.created_at) AS activity_date
                        FROM learning_activities a JOIN lessons l ON l.id = a.lesson_id
                        JOIN chapters c ON c.id = l.chapter_id
                        WHERE a.student_id = ? AND c.course_id = ?
                        UNION ALL
                        SELECT activity_date FROM quiz_activity_days WHERE student_id = ? AND course_id = ?
                    ) activity
                    """, Integer.class, student, courseId, student, courseId);
            if (days == null) {
                continue;
            }
            Double progress = jdbc.queryForObject("""
                    SELECT 100.0 * SUM(CASE WHEN p.is_completed THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0)
                    FROM lessons l JOIN chapters c ON c.id = l.chapter_id
                    LEFT JOIN learning_progress p ON p.lesson_id = l.id AND p.student_id = ?
                    WHERE c.course_id = ?
                    """, Double.class, student, courseId);
            if (progress == null) {
                continue;
            }
            Double grade = jdbc.queryForObject("""
                    SELECT AVG(LEAST(100, 100.0 * t.score / q.total_points))
                    FROM assessment_attempts t JOIN assessments a ON a.id = t.assessment_id
                    JOIN (SELECT assessment_id, SUM(points) total_points FROM assessment_questions
                          GROUP BY assessment_id HAVING SUM(points) > 0) q ON q.assessment_id = a.id
                    WHERE t.student_id = ? AND a.course_id = ? AND t.status = 'GRADED'
                    """, Double.class, student, courseId);
            double inactivity = Math.min(100, Math.max(0, days) * 100.0 / 14);
            double incomplete = 100 - progress;
            Double assessmentRisk = grade == null ? null : 100 - grade;
            double score = RiskModel.score(inactivity, incomplete, assessmentRisk);
            String level = RiskModel.level(score, medium, high);
            GeneratedKeyHolder key = new GeneratedKeyHolder();
            jdbc.update(connection -> {
                var statement = connection.prepareStatement("""
                        INSERT INTO risk_assessments(student_id, course_id, risk_score, risk_level)
                        VALUES (?, ?, ?, ?)
                        """, Statement.RETURN_GENERATED_KEYS);
                statement.setLong(1, student);
                statement.setLong(2, courseId);
                statement.setDouble(3, score);
                statement.setString(4, level);
                return statement;
            }, key);
            long id = java.util.Objects.requireNonNull(key.getKey()).longValue();
            factor(id, "INACTIVITY", inactivity, "Days since last learning activity: " + days);
            factor(id, "INCOMPLETE_LESSONS", incomplete, "Uncompleted lesson percentage");
            if (assessmentRisk != null) {
                factor(id, "ASSESSMENT", assessmentRisk, "100 minus average normalized graded attempt score");
            }
            count++;
        }
        return count;
    }

    private void factor(long id, String type, double value, String description) {
        jdbc.update("INSERT INTO risk_factors(risk_assessment_id, factor_type, factor_value, description) VALUES (?, ?, ?, ?)",
                id, type, value, description);
    }
}
