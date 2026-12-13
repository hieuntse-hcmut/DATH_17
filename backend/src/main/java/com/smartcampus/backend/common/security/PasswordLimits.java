package com.smartcampus.backend.common.security;

import java.nio.charset.StandardCharsets;

public final class PasswordLimits {
    private PasswordLimits() {}

    public static boolean exceedsBCryptLimit(String password) {
        return password != null && password.getBytes(StandardCharsets.UTF_8).length > 72;
    }
}
