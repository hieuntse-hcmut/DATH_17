package com.smartcampus.backend.analytics.controller;

import com.smartcampus.backend.common.exception.ApiException;
import com.smartcampus.backend.common.response.ApiResponse;
import com.smartcampus.backend.common.security.CourseAccessGuard;
import com.smartcampus.backend.enrollment.security.CurrentUserResolver;
import com.smartcampus.backend.notification.entity.NotificationType;
import com.smartcampus.backend.notification.service.NotificationService;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/analytics/courses/{courseId}/students/{studentId}")
public class RiskDetailController {
    private final JdbcTemplate jdbc;
    private final CourseAccessGuard guard;
    private final CurrentUserResolver current;
    private final NotificationService notifications;

    public RiskDetailController(JdbcTemplate jdbc, CourseAccessGuard guard,
                                CurrentUserResolver current, NotificationService notifications) {
        this.jdbc = jdbc;
        this.guard = guard;
        this.current = current;
        this.notifications = notifications;
    }

    private Long authorize(Long courseId, Long studentId) {
        Long actor = current.getCurrentUserId();
        guard.requireCourseManager(guard.requireUser(actor), courseId);
        Integer count = jdbc.queryForObject("SELECT COUNT(*) FROM enrollments WHERE course_id=? AND student_id=? AND status='ACTIVE'", Integer.class, courseId, studentId);
        if (count == null || count == 0) {
            throw ApiException.notFound("ENROLLMENT_NOT_FOUND", "Active enrollment not found");
        }
        return actor;
    }

    @GetMapping("/risk-detail")
    @Transactional(readOnly = true)
    public ApiResponse<Map<String, Object>> detail(@PathVariable Long courseId, @PathVariable Long studentId) {
        authorize(courseId, studentId);
        var history = jdbc.queryForList("""
                SELECT id, risk_score AS score, risk_level AS level, assessed_at AS assessedAt
                FROM risk_assessments WHERE course_id=? AND student_id=?
                ORDER BY assessed_at DESC, id DESC LIMIT 100
                """, courseId, studentId);
        var factors = history.isEmpty() ? List.of() : jdbc.queryForList("""
                SELECT factor_type AS type, factor_value AS value, description
                FROM risk_factors WHERE risk_assessment_id=? ORDER BY factor_value DESC
                """, history.getFirst().get("id"));
        var interventions = jdbc.queryForList("""
                SELECT i.id, i.description, i.status, i.created_at AS createdAt
                FROM interventions i JOIN risk_assessments r ON r.id=i.risk_assessment_id
                WHERE r.course_id=? AND r.student_id=? ORDER BY i.created_at DESC, i.id DESC LIMIT 100
                """, courseId, studentId);
        return ApiResponse.ok(Map.of("history", history, "factors", factors, "interventions", interventions));
    }

    public record InterventionRequest(String message) {}

    @PostMapping("/interventions")
    @Transactional
    public ApiResponse<Boolean> send(@PathVariable Long courseId, @PathVariable Long studentId,
                                     @RequestBody InterventionRequest request) {
        Long actor = authorize(courseId, studentId);
        if (request.message() == null || request.message().isBlank() || request.message().length() > 2000) {
            throw ApiException.badRequest("INVALID_MESSAGE", "Message must contain 1 to 2000 characters");
        }
        jdbc.queryForObject("SELECT id FROM courses WHERE id=? FOR UPDATE", Long.class, courseId);
        var latest = jdbc.queryForList("""
                SELECT id, risk_level FROM risk_assessments WHERE course_id=? AND student_id=?
                ORDER BY assessed_at DESC, id DESC LIMIT 1
                """, courseId, studentId);
        if (latest.isEmpty() || !List.of("HIGH", "MEDIUM").contains(latest.getFirst().get("risk_level"))) {
            throw ApiException.badRequest("NOT_AT_RISK", "Student must have medium or high risk");
        }
        String message = request.message().trim();
        jdbc.update("""
                INSERT INTO interventions(risk_assessment_id, created_by, intervention_type, description, status, completed_at)
                VALUES (?, ?, 'REMINDER', ?, 'COMPLETED', CURRENT_TIMESTAMP)
                """, latest.getFirst().get("id"), actor, message);
        notifications.notify(studentId, NotificationType.INTERVENTION, "Learning support", message,
                "/courses/" + courseId + "/lessons");
        return ApiResponse.ok(true);
    }
}
