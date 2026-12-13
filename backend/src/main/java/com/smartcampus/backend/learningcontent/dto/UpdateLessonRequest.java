package com.smartcampus.backend.learningcontent.dto;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import jakarta.validation.constraints.Positive;

/**
 * Giữ độ dài VIDEO/PDF khi không gửi giá trị mới. Chuyển sang TEXT để xoá độ dài.
 *
 * @param totalLength tổng số giây (VIDEO) hoặc số trang (PDF); bỏ trống với TEXT.
 */
public record UpdateLessonRequest(
        @NotBlank @Size(max = 255) String title,
        String contentType,
        @NotNull @Min(0) Integer orderIndex,
        @Positive Integer totalLength
) {}
