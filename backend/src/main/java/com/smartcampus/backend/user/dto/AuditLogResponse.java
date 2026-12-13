package com.smartcampus.backend.user.dto;

import java.time.LocalDateTime;

public record AuditLogResponse(
        Long id,
        Long actingUserId,
        Long targetUserId,
        String actorUsername,
        String targetUsername,
        String action,
        String reason,
        LocalDateTime createdAt
) {
    public static AuditLogResponse from(AuditLogView view) {
        return new AuditLogResponse(view.getId(), view.getActingUserId(), view.getTargetUserId(),
                view.getActorUsername(), view.getTargetUsername(), view.getAction(),
                view.getReason(), view.getCreatedAt());
    }
}
