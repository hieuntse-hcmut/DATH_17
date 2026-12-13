package com.smartcampus.backend.user.dto;

import java.time.LocalDateTime;

public interface AuditLogView {
    Long getId();
    Long getActingUserId();
    Long getTargetUserId();
    String getActorUsername();
    String getTargetUsername();
    String getAction();
    String getReason();
    LocalDateTime getCreatedAt();
}
