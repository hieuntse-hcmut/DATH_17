package com.smartcampus.backend.learningcontent.dto;

import com.smartcampus.backend.common.validation.TextColumn;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import jakarta.validation.constraints.Positive;

public record UpdateLearningMaterialRequest(
        @NotBlank @Size(max = 255) String title,
        @NotBlank @TextColumn String fileUrl,
        @NotBlank @Size(max = 50) String fileType,
        @Positive Integer totalLength
) {
    public UpdateLearningMaterialRequest(String title, @TextColumn String fileUrl, String fileType) {
        this(title, fileUrl, fileType, null);
    }
}
