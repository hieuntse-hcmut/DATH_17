package com.smartcampus.backend.user.dto;

import com.smartcampus.backend.user.entity.UserStatus;
import jakarta.validation.constraints.NotNull;

public record UpdateUserStatusRequest(@NotNull UserStatus status) {
}
