package com.smartcampus.backend.user.dto;

/** Aggregated operational counts for the administrator dashboard. */
public record UserStatisticsResponse(
        long totalUsers,
        long activeUsers,
        long students,
        long lecturers,
        long administrators
) {}
