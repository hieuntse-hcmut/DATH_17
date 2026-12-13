
package com.smartcampus.backend.learningcontent.controller;

import com.smartcampus.backend.auth.security.CustomUserDetails;
import com.smartcampus.backend.learningcontent.dto.*;
import com.smartcampus.backend.learningcontent.service.LearningMaterialService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import org.springframework.core.io.Resource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaTypeFactory;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping(
        "/api/courses/{courseId}/chapters/{chapterId}/lessons/{lessonId}/materials"
)
public class LearningMaterialController {

    private final LearningMaterialService materialService;

    public LearningMaterialController(
            LearningMaterialService materialService
    ) {
        this.materialService = materialService;
    }

    @GetMapping
    public List<LearningMaterialResponse> getMaterials(
            @PathVariable Long courseId,
            @PathVariable Long chapterId,
            @PathVariable Long lessonId,
            @AuthenticationPrincipal CustomUserDetails currentUser
    ) {
        return materialService.getMaterials(
                courseId, chapterId, lessonId, currentUser
        );
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'LECTURER')")
    @ResponseStatus(HttpStatus.CREATED)
    public LearningMaterialResponse createMaterial(
            @PathVariable Long courseId,
            @PathVariable Long chapterId,
            @PathVariable Long lessonId,
            @Valid @RequestBody CreateLearningMaterialRequest request,
            @AuthenticationPrincipal CustomUserDetails currentUser
    ) {
        return materialService.createMaterial(
                courseId, chapterId, lessonId,
                request, currentUser
        );
    }

    @PostMapping(value = "/upload", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @PreAuthorize("hasAnyRole('ADMIN', 'LECTURER')")
    @ResponseStatus(HttpStatus.CREATED)
    public LearningMaterialResponse uploadMaterial(
            @PathVariable Long courseId,
            @PathVariable Long chapterId,
            @PathVariable Long lessonId,
            @RequestParam String title,
            @RequestPart("file") MultipartFile file,
            @AuthenticationPrincipal CustomUserDetails currentUser
    ) {
        return materialService.uploadMaterial(courseId, chapterId, lessonId, null, title, file, currentUser);
    }

    @PutMapping(value = "/{materialId}/upload", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @PreAuthorize("hasAnyRole('ADMIN', 'LECTURER')")
    public LearningMaterialResponse replaceUploadedMaterial(
            @PathVariable Long courseId,
            @PathVariable Long chapterId,
            @PathVariable Long lessonId,
            @PathVariable Long materialId,
            @RequestParam String title,
            @RequestPart("file") MultipartFile file,
            @AuthenticationPrincipal CustomUserDetails currentUser
    ) {
        return materialService.uploadMaterial(courseId, chapterId, lessonId, materialId, title, file, currentUser);
    }

    @GetMapping("/{materialId}/file")
    public ResponseEntity<Resource> downloadMaterial(
            @PathVariable Long courseId,
            @PathVariable Long chapterId,
            @PathVariable Long lessonId,
            @PathVariable Long materialId,
            @AuthenticationPrincipal CustomUserDetails currentUser
    ) {
        Resource resource = materialService.downloadMaterial(
                courseId, chapterId, lessonId, materialId, currentUser);
        // Storage names are validated UUIDs with an allowlisted extension.
        String name = resource.getFilename();
        int dot = name == null ? -1 : name.lastIndexOf('.');
        String extension = dot < 0 ? "" : name.substring(dot);
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=material" + extension)
                .contentType(MediaTypeFactory.getMediaType(resource).orElse(MediaType.APPLICATION_OCTET_STREAM))
                .body(resource);
    }

    @PutMapping("/{materialId}")
    @PreAuthorize("hasAnyRole('ADMIN', 'LECTURER')")
    public LearningMaterialResponse updateMaterial(
            @PathVariable Long courseId,
            @PathVariable Long chapterId,
            @PathVariable Long lessonId,
            @PathVariable Long materialId,
            @Valid @RequestBody UpdateLearningMaterialRequest request,
            @AuthenticationPrincipal CustomUserDetails currentUser
    ) {
        return materialService.updateMaterial(
                courseId, chapterId, lessonId,
                materialId, request, currentUser
        );
    }

    @DeleteMapping("/{materialId}")
    @PreAuthorize("hasAnyRole('ADMIN', 'LECTURER')")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteMaterial(
            @PathVariable Long courseId,
            @PathVariable Long chapterId,
            @PathVariable Long lessonId,
            @PathVariable Long materialId,
            @AuthenticationPrincipal CustomUserDetails currentUser
    ) {
        materialService.deleteMaterial(
                courseId, chapterId, lessonId,
                materialId, currentUser
        );
    }
}
