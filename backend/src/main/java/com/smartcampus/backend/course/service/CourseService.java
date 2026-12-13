package com.smartcampus.backend.course.service;

import com.smartcampus.backend.auth.security.CustomUserDetails;
import com.smartcampus.backend.common.security.CourseAccess;
import com.smartcampus.backend.course.dto.CourseResponse;
import com.smartcampus.backend.course.dto.CreateCourseRequest;
import com.smartcampus.backend.course.dto.MyCourseResponse;
import com.smartcampus.backend.course.dto.UpdateCourseRequest;
import com.smartcampus.backend.course.entity.Course;
import com.smartcampus.backend.course.entity.PublicationState;
import com.smartcampus.backend.course.exception.CourseNotFoundException;
import com.smartcampus.backend.course.repository.CourseRepository;
import java.util.List;

import com.smartcampus.backend.user.entity.User;
import com.smartcampus.backend.user.entity.UserRole;
import com.smartcampus.backend.user.entity.UserStatus;
import com.smartcampus.backend.notification.entity.NotificationType;
import com.smartcampus.backend.notification.service.NotificationService;
import org.springframework.data.domain.Sort;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.smartcampus.backend.user.repository.UserRepository;
import com.smartcampus.backend.progress.repository.LearningProgressRepository;
import com.smartcampus.backend.progress.repository.projection.MyCourseProgressView;

@Service
public class CourseService {
    private static final Sort BY_ID = Sort.by("id");

    private final CourseRepository repository;
    private final LearningProgressRepository learningProgressRepository;
    private final UserRepository userRepository;
    private final CourseAccess access;
    private final NotificationService notificationService;

    public CourseService(
            CourseRepository repository,
            LearningProgressRepository learningProgressRepository,
            UserRepository userRepository,
            CourseAccess access,
            NotificationService notificationService
    ) {
        this.repository = repository;
        this.learningProgressRepository = learningProgressRepository;
        this.userRepository = userRepository;
        this.access = access;
        this.notificationService = notificationService;
    }

    /** Admins see every course; lecturers see managed courses; students see the published catalog. */
    @Transactional(readOnly = true)
    public List<CourseResponse> findAll() {
        List<Course> courses = access.hasRole("STUDENT")
                ? repository.findByPublicationState(PublicationState.PUBLISHED, BY_ID)
                : access.hasRole("LECTURER")
                    ? repository.findManagedByLecturerId(access.userId())
                    : repository.findAll(BY_ID);
        return courses.stream().map(CourseResponse::from).toList();
    }

    /** A DRAFT or ARCHIVED course does not exist for a student (404, not 403, so nothing leaks). */
    @Transactional(readOnly = true)
    public CourseResponse findById(Long id) {
        Course course = requireCourse(id);
        if (access.hasRole("STUDENT") && course.getPublicationState() != PublicationState.PUBLISHED) {
            throw new CourseNotFoundException(id);
        }
        return CourseResponse.from(course);
    }

    /** The creator is always the logged-in user (role checked by @PreAuthorize on the controller). */
    @Transactional
    public CourseResponse create(CreateCourseRequest request) {
        Long creatorId = access.userId();
        // A lecturer can only create a private draft. Publishing and opening enrollment need admin approval.
        Course course = new Course(request.title().trim(), request.description(), PublicationState.DRAFT, false, creatorId);
        return CourseResponse.from(repository.saveAndFlush(course));
    }

    /** 404 if the course does not exist, 403 unless admin or the course's lecturer (created_by / course_lecturers). */
    @Transactional
    public CourseResponse update(Long id, UpdateCourseRequest request) {
        access.requireStaff(id);
        Course course = requireCourse(id);
        PublicationState previousState = course.getPublicationState();
        boolean admin = access.hasRole("ADMIN");
        PublicationState targetState = request.publicationState();
        boolean targetEnrollmentOpen = request.enrollmentOpen();
        String reviewNote = request.reviewNote();

        if (!admin) {
            if (targetState != PublicationState.DRAFT && targetState != PublicationState.PENDING_REVIEW) {
                throw new ResponseStatusException(HttpStatus.FORBIDDEN,
                        "Only an administrator can publish or archive a course");
            }
            if (targetEnrollmentOpen) {
                throw new ResponseStatusException(HttpStatus.FORBIDDEN,
                        "Only an administrator can open course enrollment");
            }
            // Lecturer notes must not impersonate the administrator's review feedback.
            reviewNote = course.getReviewNote();
        } else if (targetState != PublicationState.PUBLISHED) {
            targetEnrollmentOpen = false;
        }

        course.update(request.title().trim(), request.description(), targetState,
                targetEnrollmentOpen, reviewNote);
        Course saved = repository.saveAndFlush(course);
        if (previousState != targetState) {
            String action = admin
                    ? "COURSE_" + targetState.name()
                    : "COURSE_SUBMITTED_FOR_REVIEW";
            repository.insertApprovalAudit(access.userId(), saved.getCreatedBy(), action, reviewNote);
            if (!admin && targetState == PublicationState.PENDING_REVIEW) {
                notifyAdministratorsOfReviewRequest(saved);
            }
        }
        return CourseResponse.from(saved);
    }

    private void notifyAdministratorsOfReviewRequest(Course course) {
        userRepository.findByRoleAndStatus(UserRole.ADMIN, UserStatus.ACTIVE)
                .forEach(admin -> notificationService.notify(
                        admin.getId(),
                        NotificationType.SYSTEM,
                        "Course awaiting approval",
                        "Lecturer submitted \"" + course.getTitle() + "\" for approval.",
                        "/admin/courses"
                ));
    }

    private Course requireCourse(Long id) {
        return repository.findById(id).orElseThrow(() -> new CourseNotFoundException(id));
    }

    @Transactional(readOnly = true)
    public List<MyCourseResponse> getMyCourses(
            CustomUserDetails currentUser) {

        Long userId = currentUser.getId();

        if (currentUser.getRole() == UserRole.STUDENT) {
            return getStudentCourses(userId);
        }

        if (currentUser.getRole() == UserRole.LECTURER) {
            return getLecturerCourses(userId);
        }

        throw new AccessDeniedException("Access denied");
    }

    private List<MyCourseResponse> getStudentCourses(Long studentId) {

        List<MyCourseProgressView> courses =
                learningProgressRepository.findMyCourseProgress(studentId);

        return courses.stream()
                .map(course -> {

                    long totalLesson = course.getTotalLessons();
                    long completeLesson = course.getCompletedLessons();

                    double progressPercent = totalLesson == 0
                            ? 0.0
                            : Math.min(
                            100.0,
                            completeLesson * 100.0 / totalLesson
                    );

                    return new MyCourseResponse(
                            course.getCourseId(),
                            course.getCourseTitle(),
                            course.getInstructorName(),
                            progressPercent,
                            totalLesson,
                            completeLesson
                    );
                })
                .toList();
    }

    private List<MyCourseResponse> getLecturerCourses(Long lecturerId) {

        List<Course> courses = repository.findManagedByLecturerId(lecturerId);

        String instructorName = userRepository.findById(lecturerId)
                .map(User::getFullName)
                .orElse("Unknown");

        return courses.stream()
                .map(course -> {

                    long totalLesson =
                            learningProgressRepository.countLessonsOfCourse(
                                    course.getId()
                            );

                    return new MyCourseResponse(
                            course.getId(),
                            course.getTitle(),
                            instructorName,
                            null,
                            totalLesson,
                            null
                    );
                })
                .toList();
    }
}
