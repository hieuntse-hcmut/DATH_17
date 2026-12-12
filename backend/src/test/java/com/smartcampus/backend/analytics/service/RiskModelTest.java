package com.smartcampus.backend.analytics.service;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.assertEquals;

class RiskModelTest {
    @Test
    void simulatedProfiles() {
        assertEquals("LOW", RiskModel.level(RiskModel.score(0, 10, 10.0), 40, 70));
        assertEquals("MEDIUM", RiskModel.level(RiskModel.score(50, 50, 50.0), 40, 70));
        assertEquals("HIGH", RiskModel.level(RiskModel.score(100, 90, 80.0), 40, 70));
        assertEquals("MEDIUM", RiskModel.level(40, 40, 70));
        assertEquals("HIGH", RiskModel.level(70, 40, 70));
        assertEquals(100.0, RiskModel.score(100, 100, null));
    }
}
