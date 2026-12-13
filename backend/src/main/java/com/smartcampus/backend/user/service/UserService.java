package com.smartcampus.backend.user.service;

import com.smartcampus.backend.user.dto.UserResponse;
import com.smartcampus.backend.user.dto.UpdateRoleRequest;
import com.smartcampus.backend.user.dto.UpdateUserStatusRequest;
import com.smartcampus.backend.user.entity.User;
import com.smartcampus.backend.user.entity.UserRole;
import com.smartcampus.backend.user.entity.UserStatus;
import com.smartcampus.backend.user.dto.UserStatisticsResponse;
import com.smartcampus.backend.user.dto.AuditLogResponse;
import com.smartcampus.backend.user.repository.UserRepository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class UserService {

    private final UserRepository userRepository;

    public UserService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @Transactional(readOnly = true)
    public Page<UserResponse> getAllUsers(Pageable pageable) {
        return userRepository.findAll(pageable)
                .map(UserResponse::from);
    }

    @Transactional(readOnly = true)
    public UserStatisticsResponse getStatistics() {
        return new UserStatisticsResponse(
                userRepository.count(),
                userRepository.countByStatus(UserStatus.ACTIVE),
                userRepository.countByRole(UserRole.STUDENT),
                userRepository.countByRole(UserRole.LECTURER),
                userRepository.countByRole(UserRole.ADMIN)
        );
    }

    @Transactional(readOnly = true)
    public java.util.List<AuditLogResponse> getRecentAuditLogs(Pageable pageable) {
        return userRepository.findRecentAuditLogs(pageable).stream()
                .map(AuditLogResponse::from)
                .toList();
    }

    @Transactional
    public UserResponse updateRole(
            Long userId,
            UpdateRoleRequest request,
            Long currentAdminId
    ) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND, "User not found"
                ));

        // Không cho Admin tự sửa role của chính mình
        if (user.getId().equals(currentAdminId)) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Cannot change your own role"
            );
        }

        // Không cho sửa role của Admin khác
        if (user.getRole() == UserRole.ADMIN) {
            throw new AccessDeniedException(
                    "Cannot change another admin's role"
            );
        }

        UserRole previousRole = user.getRole();
        user.setRole(request.role());
        userRepository.insertAuditLog(currentAdminId, userId,
                "USER_ROLE_CHANGED", previousRole + " -> " + request.role());

        return UserResponse.from(user);
    }

    @Transactional
    public UserResponse updateStatus(
            Long userId,
            UpdateUserStatusRequest request,
            Long currentAdminId
    ) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND, "User not found"
                ));

        // An administrator must not be able to lock themselves out or disable another
        // administrator from this panel. These accounts require a separate recovery flow.
        if (user.getId().equals(currentAdminId)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "Cannot change your own account status");
        }
        if (user.getRole() == UserRole.ADMIN) {
            throw new AccessDeniedException(
                    "Cannot change another admin's account status"
            );
        }

        UserStatus previousStatus = user.getStatus();
        user.setStatus(request.status());
        userRepository.insertAuditLog(currentAdminId, userId,
                "USER_STATUS_CHANGED", previousStatus + " -> " + request.status());
        return UserResponse.from(user);
    }
}
