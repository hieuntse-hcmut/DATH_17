
package com.smartcampus.backend.learningcontent.service;

import com.smartcampus.backend.auth.security.CustomUserDetails;
import com.smartcampus.backend.learningcontent.dto.*;
import com.smartcampus.backend.learningcontent.entity.*;
import com.smartcampus.backend.learningcontent.repository.*;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import org.springframework.core.io.Resource;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

@Service
public class LearningMaterialService {

    private final LearningMaterialRepository materialRepository;
    private final LessonRepository lessonRepository;
    private final ChapterRepository chapterRepository;
    private final CourseAccessService courseAccessService;
    private final MaterialFileStorage fileStorage;

    public LearningMaterialService(
            LearningMaterialRepository materialRepository,
            LessonRepository lessonRepository,
            ChapterRepository chapterRepository,
            CourseAccessService courseAccessService,
            MaterialFileStorage fileStorage
    ) {
        this.materialRepository = materialRepository;
        this.lessonRepository = lessonRepository;
        this.chapterRepository = chapterRepository;
        this.courseAccessService = courseAccessService;
        this.fileStorage = fileStorage;
    }

    @Transactional(readOnly = true)
    public List<LearningMaterialResponse> getMaterials(
            Long courseId,
            Long chapterId,
            Long lessonId,
            CustomUserDetails currentUser
    ) {
        courseAccessService.requireViewPermission(courseId, currentUser);
        requireLesson(courseId, chapterId, lessonId);

        return materialRepository
                .findByLessonIdOrderByIdAsc(lessonId)
                .stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional
    public LearningMaterialResponse createMaterial(
            Long courseId,
            Long chapterId,
            Long lessonId,
            CreateLearningMaterialRequest request,
            CustomUserDetails currentUser
    ) {
        courseAccessService.requireManagePermission(
                courseId, currentUser
        );

        Lesson lesson = requireLesson(courseId, chapterId, lessonId);
        requireExternalUrl(request.fileUrl());

        LearningMaterial material = new LearningMaterial(
                lessonId,
                request.title().trim(),
                request.fileUrl().trim(),
                request.fileType().trim()
        );

        saveMediaLength(lesson, request.fileType(), request.totalLength());
        return toResponse(materialRepository.save(material));
    }

    @Transactional
    public LearningMaterialResponse uploadMaterial(
            Long courseId, Long chapterId, Long lessonId,
            Long materialId, String title, MultipartFile file,
            CustomUserDetails currentUser
    ) {
        courseAccessService.requireManagePermission(courseId, currentUser);
        requireLesson(courseId, chapterId, lessonId);
        if (title == null || title.isBlank() || title.length() > 255) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Invalid material title");
        }
        LearningMaterial existing = materialId == null ? null : requireMaterial(lessonId, materialId);
        MaterialFileStorage.StoredFile stored = fileStorage.store(file);
        try {
            LearningMaterial result;
            if (existing == null) {
                result = materialRepository.save(new LearningMaterial(
                        lessonId, title.trim(), stored.url(), stored.type()));
            } else {
                String previous = existing.getFileUrl();
                existing.update(title.trim(), stored.url(), stored.type());
                result = materialRepository.save(existing);
                deleteAfterCommit(previous);
            }
            return toResponse(result);
        } catch (RuntimeException ex) {
            fileStorage.delete(stored.url());
            throw ex;
        }
    }

    @Transactional(readOnly = true)
    public Resource downloadMaterial(
            Long courseId, Long chapterId, Long lessonId,
            Long materialId, CustomUserDetails currentUser
    ) {
        courseAccessService.requireViewPermission(courseId, currentUser);
        requireLesson(courseId, chapterId, lessonId);
        return fileStorage.open(requireMaterial(lessonId, materialId).getFileUrl());
    }

    @Transactional
    public LearningMaterialResponse updateMaterial(
            Long courseId,
            Long chapterId,
            Long lessonId,
            Long materialId,
            UpdateLearningMaterialRequest request,
            CustomUserDetails currentUser
    ) {
        courseAccessService.requireManagePermission(
                courseId, currentUser
        );

        Lesson lesson = requireLesson(courseId, chapterId, lessonId);

        LearningMaterial material =
                requireMaterial(lessonId, materialId);
        requireExternalUrl(request.fileUrl());

        String previousFile = material.getFileUrl();
        material.update(
                request.title().trim(),
                request.fileUrl().trim(),
                request.fileType().trim()
        );

        saveMediaLength(lesson, request.fileType(), request.totalLength());
        if (!previousFile.equals(material.getFileUrl())) {
            deleteAfterCommit(previousFile);
        }
        return toResponse(material);
    }

    @Transactional
    public void deleteMaterial(
            Long courseId,
            Long chapterId,
            Long lessonId,
            Long materialId,
            CustomUserDetails currentUser
    ) {
        courseAccessService.requireManagePermission(
                courseId, currentUser
        );

        requireLesson(courseId, chapterId, lessonId);

        LearningMaterial material =
                requireMaterial(lessonId, materialId);

        materialRepository.delete(material);
        deleteAfterCommit(material.getFileUrl());
    }

    private void requireExternalUrl(String url) {
        try {
            java.net.URI uri = java.net.URI.create(url.trim());
            String scheme = uri.getScheme();
            if (uri.getHost() == null || scheme == null ||
                    !(scheme.equalsIgnoreCase("https") || scheme.equalsIgnoreCase("http"))) {
                throw new IllegalArgumentException("Invalid URL scheme");
            }
        } catch (RuntimeException ex) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "Material URL must be an HTTP(S) link", ex);
        }
    }

    private void deleteAfterCommit(String reference) {
        if (reference == null || !reference.startsWith("uploaded:")) return;
        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            @Override
            public void afterCommit() {
                fileStorage.delete(reference);
            }
        });
    }

    private void saveMediaLength(Lesson lesson, String fileType, Integer totalLength) {
        if (LessonService.MEASURABLE_TYPES.contains(fileType.trim().toUpperCase(java.util.Locale.ROOT)) && totalLength != null) {
            lesson.update(lesson.getTitle(), lesson.getOrderIndex(), totalLength);
        }
    }

    private Lesson requireLesson(
            Long courseId,
            Long chapterId,
            Long lessonId
    ) {
        Chapter chapter = chapterRepository.findById(chapterId)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "Chapter not found"
                ));

        if (!chapter.getCourseId().equals(courseId)) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    "Chapter not found in this course"
            );
        }

        Lesson lesson = lessonRepository.findById(lessonId)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "Lesson not found"
                ));

        if (!lesson.getChapterId().equals(chapterId)) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    "Lesson not found in this chapter"
            );
        }

        return lesson;
    }

    private LearningMaterial requireMaterial(
            Long lessonId,
            Long materialId
    ) {
        LearningMaterial material =
                materialRepository.findById(materialId)
                        .orElseThrow(() -> new ResponseStatusException(
                                HttpStatus.NOT_FOUND,
                                "Learning material not found"
                        ));

        if (!material.getLessonId().equals(lessonId)) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    "Material not found in this lesson"
            );
        }

        return material;
    }

    private LearningMaterialResponse toResponse(
            LearningMaterial material
    ) {
        return new LearningMaterialResponse(
                material.getId(),
                material.getLessonId(),
                material.getTitle(),
                material.getFileUrl(),
                material.getFileType()
        );
    }
}
