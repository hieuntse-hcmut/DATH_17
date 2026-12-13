package com.smartcampus.backend.course.repository;

import com.smartcampus.backend.course.entity.Course;
import com.smartcampus.backend.course.entity.PublicationState;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import org.springframework.data.jpa.repository.Query;

public interface CourseRepository extends JpaRepository<Course, Long> {

    @Query(value = """
            SELECT c.* FROM courses c
            WHERE c.created_by = :lecturerId OR EXISTS (
                SELECT 1 FROM course_lecturers cl
                WHERE cl.course_id = c.id AND cl.lecturer_id = :lecturerId
            )
            ORDER BY c.id
            """, nativeQuery = true)
    List<Course> findManagedBy(Long lecturerId);

    @Query(value = """
            SELECT c.* FROM courses c
            WHERE c.publication_state = 'PUBLISHED' OR c.created_by = :lecturerId
               OR EXISTS (SELECT 1 FROM course_lecturers cl
                          WHERE cl.course_id = c.id AND cl.lecturer_id = :lecturerId)
            ORDER BY c.id
            """, nativeQuery = true)
    List<Course> findVisibleToLecturer(Long lecturerId);

    /** Course catalog for students: only courses in the given publication state. */
    List<Course> findByPublicationState(PublicationState publicationState, Sort sort);
}
