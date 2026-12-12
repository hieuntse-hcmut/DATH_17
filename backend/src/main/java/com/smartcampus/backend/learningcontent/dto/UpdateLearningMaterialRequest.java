package com.smartcampus.backend.learningcontent.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Positive;

public record UpdateLearningMaterialRequest(
        @NotBlank String title,
        @NotBlank String fileUrl,
        @NotBlank String fileType,
        @Positive Integer totalLength
) {
    public UpdateLearningMaterialRequest(String title, String fileUrl, String fileType) {
        this(title, fileUrl, fileType, null);
    }
}
