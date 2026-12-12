package com.smartcampus.backend.analytics.service;

import org.springframework.context.annotation.Configuration;
import org.springframework.scheduling.annotation.EnableScheduling;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.jdbc.core.JdbcTemplate;
import org.slf4j.LoggerFactory;

@Configuration
@EnableScheduling
public class RiskSchedule {
    private final JdbcTemplate jdbc;
    private final RiskScoringService scoring;

    public RiskSchedule(JdbcTemplate jdbc, RiskScoringService scoring) {
        this.jdbc = jdbc;
        this.scoring = scoring;
    }

    @Scheduled(cron = "${analytics.cron:0 0 2 * * *}", zone = "${analytics.zone:Asia/Ho_Chi_Minh}")
    public void recompute() {
        for (Long courseId : jdbc.queryForList("SELECT id FROM courses WHERE publication_state = 'PUBLISHED'", Long.class)) {
            try {
                scoring.scoreCourse(courseId);
            } catch (RuntimeException ex) {
                LoggerFactory.getLogger(RiskSchedule.class).error("Risk scoring failed for course {}", courseId, ex);
            }
        }
    }
}
