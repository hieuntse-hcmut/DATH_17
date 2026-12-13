package com.smartcampus.backend.course.repository;

import com.smartcampus.backend.course.entity.Course;
import com.smartcampus.backend.course.entity.PublicationState;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface CourseRepository extends JpaRepository<Course, Long> {

    List<Course> findByCreatedBy(Long lecturerId);

    @Query(value = """
            SELECT DISTINCT c.* FROM courses c
            LEFT JOIN course_lecturers cl ON cl.course_id = c.id
            WHERE c.created_by = :lecturerId OR cl.lecturer_id = :lecturerId
            ORDER BY c.id
            """, nativeQuery = true)
    List<Course> findManagedByLecturerId(@Param("lecturerId") Long lecturerId);

    /** Course catalog for students: only courses in the given publication state. */
    List<Course> findByPublicationState(PublicationState publicationState, Sort sort);

    @Modifying
    @Query(value = """
            INSERT INTO audit_logs (acting_user_id, target_user_id, action, reason)
            VALUES (:actorId, :targetUserId, :action, :reason)
            """, nativeQuery = true)
    int insertApprovalAudit(@Param("actorId") Long actorId,
                            @Param("targetUserId") Long targetUserId,
                            @Param("action") String action,
                            @Param("reason") String reason);
}
