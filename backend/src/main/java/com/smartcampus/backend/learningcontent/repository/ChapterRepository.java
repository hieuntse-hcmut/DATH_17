package com.smartcampus.backend.learningcontent.repository;

import com.smartcampus.backend.learningcontent.entity.Chapter;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.List;

public interface ChapterRepository extends JpaRepository<Chapter, Long> {

    List<Chapter> findByCourseIdOrderByOrderIndexAsc(Long courseId);

    boolean existsByCourseIdAndOrderIndex(Long courseId, int orderIndex);

    boolean existsByCourseIdAndOrderIndexAndIdNot(
            Long courseId, int orderIndex, Long id);

    /** Includes data attached to every lesson that would be removed by the chapter cascade. */
    @Query(value = """
            SELECT (SELECT COUNT(*) FROM learning_progress lp
                    JOIN lessons l ON l.id = lp.lesson_id WHERE l.chapter_id = :chapterId)
                 + (SELECT COUNT(*) FROM learning_activities la
                    JOIN lessons l ON l.id = la.lesson_id WHERE l.chapter_id = :chapterId)
            """, nativeQuery = true)
    long countLearningDataByChapterId(@Param("chapterId") Long chapterId);
}
