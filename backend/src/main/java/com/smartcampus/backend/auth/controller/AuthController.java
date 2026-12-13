package com.smartcampus.backend.auth.controller;

import com.smartcampus.backend.auth.dto.AuthResponse;
import com.smartcampus.backend.common.security.FailureWindow;
import com.smartcampus.backend.auth.security.JwtService;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.core.AuthenticationException;
import com.smartcampus.backend.auth.dto.LoginRequest;
import com.smartcampus.backend.auth.dto.RegisterRequest;
import org.springframework.http.HttpStatus;
import com.smartcampus.backend.auth.service.AuthService;
import com.smartcampus.backend.auth.dto.CurrentUserResponse;
import com.smartcampus.backend.auth.security.CustomUserDetails;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final AuthService authService;

    private final JwtService tokens;
    private final FailureWindow failures;

    public AuthController(AuthService authService, JwtService tokens, FailureWindow failures) {
        this.failures = failures;
        this.tokens = tokens;
        this.authService = authService;
    }

    @PostMapping("/renew")
    public java.util.Map<String, String> renew(@AuthenticationPrincipal CustomUserDetails user,
            @RequestHeader("Authorization") String header) {
        return java.util.Map.of("accessToken", tokens.renew(header.substring("Bearer ".length()), user));
    }

    @PostMapping("/login")
    public ResponseEntity<AuthResponse> login(
            @Valid @RequestBody LoginRequest request, jakarta.servlet.http.HttpServletRequest http
    ) {
        String account = "login:" + request.username().trim().toLowerCase(java.util.Locale.ROOT);
        String source = "source:" + http.getRemoteAddr();
        if (failures.blocked(account) || failures.blocked(source)) {
            throw new BadCredentialsException("Invalid credentials");
        }
        try {
            AuthResponse response = authService.login(request);
            failures.clear(account);
            return ResponseEntity.ok(response);
        } catch (AuthenticationException ex) {
            failures.failed(account);
            failures.failed(source);
            throw ex;
        }
    }
    @PostMapping("/register")
    public ResponseEntity<Void> register(@Valid @RequestBody RegisterRequest request) {
        authService.register(request);
        return ResponseEntity.status(HttpStatus.CREATED).build();
    }
    @GetMapping("/me")
    public ResponseEntity<CurrentUserResponse> me(
            @AuthenticationPrincipal CustomUserDetails currentUser
    ) {
        return ResponseEntity.ok(
                authService.getCurrentUser(currentUser)
        );
    }
}