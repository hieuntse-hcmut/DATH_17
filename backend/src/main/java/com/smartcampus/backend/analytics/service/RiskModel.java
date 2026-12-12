package com.smartcampus.backend.analytics.service;

public final class RiskModel {
    private RiskModel() {}

    public static double score(double inactivity, double incomplete, Double assessmentRisk) {
        double result = assessmentRisk == null
                ? (0.4 * inactivity + 0.3 * incomplete) / 0.7
                : 0.4 * inactivity + 0.3 * incomplete + 0.3 * assessmentRisk;
        return Math.round(Math.max(0, Math.min(100, result)) * 100.0) / 100.0;
    }

    public static String level(double score, double medium, double high) {
        return score >= high ? "HIGH" : score >= medium ? "MEDIUM" : "LOW";
    }
}
