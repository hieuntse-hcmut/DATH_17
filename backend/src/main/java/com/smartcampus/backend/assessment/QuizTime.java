package com.smartcampus.backend.assessment;

import java.time.LocalDateTime;
import java.time.ZoneId;

/** Quiz inputs and responses use campus local time without an offset. */
final class QuizTime {
    private static final ZoneId CAMPUS = ZoneId.of("Asia/Ho_Chi_Minh");

    private QuizTime() {}

    static LocalDateTime now() {
        return LocalDateTime.now(CAMPUS);
    }
}
