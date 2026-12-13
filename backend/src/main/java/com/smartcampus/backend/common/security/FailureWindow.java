package com.smartcampus.backend.common.security;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import java.time.Duration;
import java.util.LinkedHashMap;
import java.util.Map;

/** Single-instance, bounded failure counters. No credentials or tokens are stored. */
@Component
public class FailureWindow {
    private record Failures(int count, long until) {}
    private final Map<String, Failures> failures = new LinkedHashMap<>();
    private final int limit;
    private final long window;

    public FailureWindow(@Value("${auth.failure-limit:5}") int limit,
                         @Value("${auth.lock-minutes:10}") long minutes) {
        if (limit < 1 || minutes < 1) throw new IllegalArgumentException("Invalid authentication limits");
        this.limit = limit;
        this.window = Duration.ofMinutes(minutes).toNanos();
    }

    public synchronized boolean blocked(String key) {
        Failures entry = failures.get(key);
        if (entry == null) return false;
        if (System.nanoTime() - entry.until() >= 0) {
            failures.remove(key);
            return false;
        }
        return entry.count() >= (key.startsWith("source:") ? limit * 10 : limit);
    }

    public synchronized void failed(String key) {
        if (blocked(key)) return;
        Failures old = failures.get(key);
        if (old == null && failures.size() >= 20_000) failures.remove(failures.keySet().iterator().next());
        failures.put(key, new Failures(old == null ? 1 : old.count() + 1, System.nanoTime() + window));
    }

    public synchronized void clear(String key) {
        failures.remove(key);
    }
}
