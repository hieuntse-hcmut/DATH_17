package com.smartcampus.backend.learningcontent.dto;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import jakarta.validation.constraints.Positive;

/**
 * @param totalLength tuỳ chọn: tổng số giây (VIDEO) hoặc số trang (PDF); bỏ trống với TEXT.
 *                    Thiếu thì bài VIDEO/PDF không tự hoàn thành được.
 */
public record CreateLessonRequest(
        @NotBlank @Size(max = 255) String title,
        @NotBlank String contentType,
        @NotNull @Min(0) Integer orderIndex,
        @Positive Integer totalLength
) {}
