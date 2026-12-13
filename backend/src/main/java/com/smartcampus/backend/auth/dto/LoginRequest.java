package com.smartcampus.backend.auth.dto;

import jakarta.validation.constraints.NotBlank;

public record LoginRequest(
        @NotBlank @jakarta.validation.constraints.Size(max = 100) String username,
        @NotBlank String password
) {
}