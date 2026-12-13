package com.smartcampus.backend.course;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.smartcampus.backend.common.security.CourseAccess;
import com.smartcampus.backend.course.dto.CreateCourseRequest;
import com.smartcampus.backend.course.dto.UpdateCourseRequest;
import com.smartcampus.backend.course.entity.Course;
import com.smartcampus.backend.course.entity.PublicationState;
import com.smartcampus.backend.course.exception.CourseNotFoundException;
import com.smartcampus.backend.course.repository.CourseRepository;
import com.smartcampus.backend.course.service.CourseService;
import com.smartcampus.backend.notification.service.NotificationService;
import com.smartcampus.backend.notification.entity.NotificationType;
import com.smartcampus.backend.user.entity.User;
import com.smartcampus.backend.user.entity.UserRole;
import com.smartcampus.backend.user.entity.UserStatus;
import com.smartcampus.backend.user.repository.UserRepository;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.domain.Sort;
import org.springframework.test.util.ReflectionTestUtils;

@ExtendWith(MockitoExtension.class)
class CourseServiceTest {
    @Mock CourseRepository repository;
    @Mock UserRepository userRepository;
    @Mock CourseAccess access;
    @Mock NotificationService notificationService;
    @InjectMocks CourseService service;

    @Test
    void listsCoursesInIdOrder() {
        Course course = course(1L);
        when(repository.findAll(Sort.by("id"))).thenReturn(List.of(course));

        assertThat(service.findAll()).extracting(response -> response.id()).containsExactly(1L);
    }

    @Test
    void studentSeesOnlyPublishedCourses() {
        when(access.hasRole("STUDENT")).thenReturn(true);
        when(repository.findByPublicationState(PublicationState.PUBLISHED, Sort.by("id"))).thenReturn(List.of());

        assertThat(service.findAll()).isEmpty();
    }

    @Test
    void readsCourseAndReportsMissingCourse() {
        when(repository.findById(1L)).thenReturn(Optional.of(course(1L)));
        when(repository.findById(2L)).thenReturn(Optional.empty());

        assertThat(service.findById(1L).title()).isEqualTo("Intro");
        assertThatThrownBy(() -> service.findById(2L))
                .isInstanceOf(CourseNotFoundException.class);
    }

    @Test
    void studentCannotReadDraftCourse() {
        when(access.hasRole("STUDENT")).thenReturn(true);
        when(repository.findById(1L)).thenReturn(Optional.of(course(1L))); // DRAFT

        assertThatThrownBy(() -> service.findById(1L))
                .isInstanceOf(CourseNotFoundException.class);
    }

    @Test
    void createsDraftWithClosedEnrollmentByDefault_creatorIsLoggedInUser() {
        when(access.userId()).thenReturn(7L);
        when(repository.saveAndFlush(any(Course.class))).thenAnswer(invocation -> {
            Course saved = invocation.getArgument(0);
            ReflectionTestUtils.setField(saved, "id", 3L);
            return saved;
        });

        // Even a crafted client request cannot create a public, open course without approval.
        var response = service.create(new CreateCourseRequest(" Intro ", null, PublicationState.PUBLISHED, true));

        assertThat(response.id()).isEqualTo(3L);
        assertThat(response.title()).isEqualTo("Intro");
        assertThat(response.publicationState()).isEqualTo(PublicationState.DRAFT);
        assertThat(response.enrollmentOpen()).isFalse();
        assertThat(response.createdBy()).isEqualTo(7L);
    }

    @Test
    void updatesCourseWithoutChangingCreator_afterCheckingCourseStaff() {
        Course course = course(1L);
        when(repository.findById(1L)).thenReturn(Optional.of(course));
        when(repository.saveAndFlush(course)).thenReturn(course);
        when(access.hasRole("ADMIN")).thenReturn(true);

        var response = service.update(1L,
                new UpdateCourseRequest(" Advanced ", "Details", PublicationState.PUBLISHED, true, null));

        verify(access).requireStaff(1L);
        assertThat(response.title()).isEqualTo("Advanced");
        assertThat(response.description()).isEqualTo("Details");
        assertThat(response.publicationState()).isEqualTo(PublicationState.PUBLISHED);
        assertThat(response.enrollmentOpen()).isTrue();
        assertThat(response.createdBy()).isEqualTo(7L);
        verify(repository).saveAndFlush(course);
    }

    @Test
    void lecturerSubmittingForReview_notifiesEveryActiveAdministrator() {
        Course course = course(1L);
        User admin = new User("admin", "hash", "Admin", "admin@test.local", UserRole.ADMIN, UserStatus.ACTIVE);
        ReflectionTestUtils.setField(admin, "id", 99L);
        when(repository.findById(1L)).thenReturn(Optional.of(course));
        when(repository.saveAndFlush(course)).thenReturn(course);
        when(access.userId()).thenReturn(7L);
        when(userRepository.findByRoleAndStatus(UserRole.ADMIN, UserStatus.ACTIVE)).thenReturn(List.of(admin));

        service.update(1L, new UpdateCourseRequest("Intro", null,
                PublicationState.PENDING_REVIEW, false, null));

        verify(notificationService).notify(99L, NotificationType.SYSTEM,
                "Course awaiting approval", "Lecturer submitted \"Intro\" for approval.", "/admin/courses");
    }

    private Course course(Long id) {
        Course course = new Course("Intro", null, PublicationState.DRAFT, false, 7L);
        ReflectionTestUtils.setField(course, "id", id);
        return course;
    }
}
