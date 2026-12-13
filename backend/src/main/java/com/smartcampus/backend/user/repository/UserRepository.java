package com.smartcampus.backend.user.repository;

import com.smartcampus.backend.user.entity.User;
import com.smartcampus.backend.user.entity.UserRole;
import com.smartcampus.backend.user.entity.UserStatus;
import com.smartcampus.backend.user.dto.AuditLogView;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;
import java.util.List;
import org.springframework.data.domain.Pageable;

public interface UserRepository extends JpaRepository<User, Long> {
    long countByRole(UserRole role);
    long countByStatus(UserStatus status);

    List<User> findByRoleAndStatus(UserRole role, UserStatus status);

    Optional<User> findByUsername(String username);

    Optional<User> findByEmail(String email);

    boolean existsByUsername(String username);

    boolean existsByEmail(String email);

    @Modifying
    @Query(value = "INSERT INTO audit_logs (acting_user_id, target_user_id, action, reason) VALUES (:actorId, :targetUserId, :action, :reason)", nativeQuery = true)
    void insertAuditLog(@Param("actorId") Long actorId,
                        @Param("targetUserId") Long targetUserId,
                        @Param("action") String action,
                        @Param("reason") String reason);

    @Query(value = """
            SELECT al.id AS id, al.acting_user_id AS actingUserId, al.target_user_id AS targetUserId,
                   actor.username AS actorUsername, target.username AS targetUsername,
                   al.action AS action, al.reason AS reason, al.created_at AS createdAt
            FROM audit_logs al
            JOIN users actor ON actor.id = al.acting_user_id
            LEFT JOIN users target ON target.id = al.target_user_id
            ORDER BY al.id DESC
            """, nativeQuery = true)
    List<AuditLogView> findRecentAuditLogs(Pageable pageable);
}
