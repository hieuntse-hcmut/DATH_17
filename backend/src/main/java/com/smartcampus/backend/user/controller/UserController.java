package com.smartcampus.backend.user.controller;

import com.smartcampus.backend.auth.security.CustomUserDetails;
import com.smartcampus.backend.user.dto.UpdateRoleRequest;
import com.smartcampus.backend.user.dto.UpdateUserStatusRequest;
import com.smartcampus.backend.user.dto.UserResponse;
import com.smartcampus.backend.user.dto.UserStatisticsResponse;
import com.smartcampus.backend.user.dto.AuditLogResponse;
import com.smartcampus.backend.user.service.UserService;

import jakarta.validation.Valid;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/admin/users")
@PreAuthorize("hasRole('ADMIN')")
public class UserController {

    private final UserService userService;

    public UserController(UserService userService) {
        this.userService = userService;
    }

    @GetMapping
    public ResponseEntity<Page<UserResponse>> getAllUsers(
            Pageable pageable
    ) {
        return ResponseEntity.ok(
                userService.getAllUsers(pageable)
        );
    }

    @GetMapping("/statistics")
    public ResponseEntity<UserStatisticsResponse> getStatistics() {
        return ResponseEntity.ok(userService.getStatistics());
    }

    @GetMapping("/audit-logs")
    public ResponseEntity<java.util.List<AuditLogResponse>> getAuditLogs(
            @PageableDefault(size = 100) Pageable pageable
    ) {
        return ResponseEntity.ok(userService.getRecentAuditLogs(pageable));
    }

    @PatchMapping("/{id}/role")
    public ResponseEntity<UserResponse> updateRole(
            @PathVariable Long id,
            @Valid @RequestBody UpdateRoleRequest request,
            @AuthenticationPrincipal CustomUserDetails currentUser
    ) {
        return ResponseEntity.ok(
                userService.updateRole(
                        id,
                        request,
                        currentUser.getId()
                )
        );
    }

    @PatchMapping("/{id}/status")
    public ResponseEntity<UserResponse> updateStatus(
            @PathVariable Long id,
            @Valid @RequestBody UpdateUserStatusRequest request,
            @AuthenticationPrincipal CustomUserDetails currentUser
    ) {
        return ResponseEntity.ok(
                userService.updateStatus(id, request, currentUser.getId())
        );
    }
}
