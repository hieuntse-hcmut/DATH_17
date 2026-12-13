package com.smartcampus.backend.learningcontent.repository;

import com.smartcampus.backend.learningcontent.entity.Lesson;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.List;

public interface LessonRepository extends JpaRepository<Lesson, Long> {

    List<Lesson> findByChapterIdOrderByOrderIndexAsc(Long chapterId);

    boolean existsByChapterIdAndOrderIndex(Long chapterId, int orderIndex);

    boolean existsByChapterIdAndOrderIndexAndIdNot(
            Long chapterId, int orderIndex, Long id);

    /** Progress and activity records are retained as academic evidence, so their lesson is not deletable. */
    @Query(value = """
            SELECT (SELECT COUNT(*) FROM learning_progress WHERE lesson_id = :lessonId)
                 + (SELECT COUNT(*) FROM learning_activities WHERE lesson_id = :lessonId)
            """, nativeQuery = true)
    long countLearningDataByLessonId(@Param("lessonId") Long lessonId);
}
