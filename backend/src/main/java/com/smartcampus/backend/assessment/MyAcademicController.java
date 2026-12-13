package com.smartcampus.backend.assessment;

import com.smartcampus.backend.auth.security.CustomUserDetails;
import com.smartcampus.backend.common.response.ApiResponse;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/** Student-facing academic records derived from submitted quiz attempts. */
@RestController
@RequestMapping("/api/me")
@PreAuthorize("hasRole('STUDENT')")
public class MyAcademicController {
    private final JdbcTemplate jdbc;

    public MyAcademicController(JdbcTemplate jdbc) { this.jdbc = jdbc; }

    public record GradeItem(Long courseId, String courseTitle, Long assessmentId,
                            String assessmentTitle, int attemptNumber, BigDecimal score,
                            BigDecimal totalPoints, LocalDateTime submittedAt) {}
    public record ScheduleItem(Long courseId, String courseTitle, Long assessmentId,
                               String assessmentTitle, LocalDateTime startTime,
                               LocalDateTime endTime, Integer durationMinutes) {}

    @GetMapping("/grades")
    public ApiResponse<List<GradeItem>> grades(@AuthenticationPrincipal CustomUserDetails user) {
        var rows = jdbc.query("""
                SELECT c.id course_id, c.title course_title, a.id assessment_id, a.title assessment_title,
                       aa.attempt_number, aa.score, COALESCE(SUM(aq.points), 0) total_points, aa.submit_time
                FROM assessment_attempts aa JOIN assessments a ON a.id=aa.assessment_id
                JOIN courses c ON c.id=a.course_id LEFT JOIN assessment_questions aq ON aq.assessment_id=a.id
                WHERE aa.student_id=? AND aa.status='GRADED'
                GROUP BY c.id,c.title,a.id,a.title,aa.id,aa.attempt_number,aa.score,aa.submit_time
                ORDER BY aa.submit_time DESC
                """, (rs, n) -> new GradeItem(rs.getLong("course_id"), rs.getString("course_title"),
                rs.getLong("assessment_id"), rs.getString("assessment_title"), rs.getInt("attempt_number"),
                rs.getBigDecimal("score"), rs.getBigDecimal("total_points"),
                rs.getTimestamp("submit_time").toLocalDateTime()), user.getId());
        return ApiResponse.ok(rows);
    }

    @GetMapping("/schedule")
    public ApiResponse<List<ScheduleItem>> schedule(@AuthenticationPrincipal CustomUserDetails user) {
        var rows = jdbc.query("""
                SELECT c.id course_id, c.title course_title, a.id assessment_id, a.title assessment_title,
                       a.start_time, a.end_time, a.duration_minutes
                FROM enrollments e JOIN courses c ON c.id=e.course_id JOIN assessments a ON a.course_id=c.id
                WHERE e.student_id=? AND e.status='ACTIVE' AND a.status='PUBLISHED' AND a.start_time IS NOT NULL
                ORDER BY a.start_time
                """, (rs, n) -> new ScheduleItem(rs.getLong("course_id"), rs.getString("course_title"),
                rs.getLong("assessment_id"), rs.getString("assessment_title"),
                rs.getTimestamp("start_time").toLocalDateTime(),
                rs.getTimestamp("end_time") == null ? null : rs.getTimestamp("end_time").toLocalDateTime(),
                (Integer) rs.getObject("duration_minutes")), user.getId());
        return ApiResponse.ok(rows);
    }
}
