package com.smartcampus.backend.learningcontent;

import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.jdbc.Sql;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;

import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.user;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@ActiveProfiles("test")
@Transactional
@Sql("/sql/week42-test-data.sql")
class CampusRegressionTest {

    @Autowired
    private WebApplicationContext context;

    @Autowired
    private JdbcTemplate jdbcTemplate;

    @Autowired
    private UserDetailsService userDetailsService;

    @Autowired
    private EntityManager entityManager;

    private MockMvc mockMvc;

    @BeforeEach
    void setUp() {
        mockMvc = MockMvcBuilders
                .webAppContextSetup(context)
                .apply(springSecurity())
                .build();
    }

    private ResultActions call(
            String username,
            MockHttpServletRequestBuilder request
    ) throws Exception {
        return mockMvc.perform(
                request.with(user(
                        userDetailsService.loadUserByUsername(username)
                ))
        );
    }

    private int count(String sql, Object... args) {
        entityManager.flush();

        Integer value = jdbcTemplate.queryForObject(
                sql, Integer.class, args
        );

        return value == null ? 0 : value;
    }

    private String chaptersUrl() {
        return "/api/courses/9101/chapters";
    }

    @Test
    void usersRejectUnknownSortFields() throws Exception {
        call("admin_a", get("/api/admin/users?sort=missing")).andExpect(status().isBadRequest());
        call("admin_a", get("/api/admin/users?sort=createdAt,desc")).andExpect(status().isOk());
    }

    @Test
    void roleChangeRecordsActorAndTarget() throws Exception {
        call("admin_a", patch("/api/admin/users/9001/role").contentType(MediaType.APPLICATION_JSON)
                .content("{\"role\":\"LECTURER\"}")).andExpect(status().isOk());
        assertEquals(1, count("""
                SELECT COUNT(*) FROM audit_logs WHERE acting_user_id = 9005
                AND target_user_id = 9001 AND action = 'ROLE_CHANGED'
                """));
    }

    @Test
    void registrationValidatesTrimmedUsernameAndUtf8Bytes() throws Exception {
        register(" ab ", "abcdefgh").andExpect(status().isBadRequest());
        register("long_password", "ệ".repeat(25)).andExpect(status().isBadRequest());
        register("valid_password", "ệ".repeat(24)).andExpect(status().isCreated());
    }

    private ResultActions register(String username, String password) throws Exception {
        return mockMvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON)
                .content("""
                        {"username":"%s","password":"%s","fullName":"Test","email":"%s@example.org"}
                        """.formatted(username, password, username.trim())));
    }

    @Test
    void invalidPathVariablesReturnBadRequest() throws Exception {
        call("lecturer_a", get("/api/courses/0")).andExpect(status().isBadRequest());
        call("lecturer_a", get("/api/courses/-1/quizzes")).andExpect(status().isBadRequest());
    }

    @Test
    void assignedLecturerSeesCourseInMyCourses() throws Exception {
        jdbcTemplate.update("INSERT INTO course_lecturers(course_id, lecturer_id) VALUES (9101, 9004)");
        call("lecturer_b", get("/api/courses/me")).andExpect(status().isOk())
                .andExpect(jsonPath("$.data[0].id").value(9101));
    }

    @Test
    void stalePositionDoesNotUndoProgress() throws Exception {
        call("lecturer_a", post("/api/courses/9101/enrollments").contentType(MediaType.APPLICATION_JSON)
                .content("{\"studentId\":9001}")).andExpect(status().isCreated());
        for (int position : new int[]{500, 100, 540, 200}) {
            call("student_a", put("/api/lessons/9301/progress").contentType(MediaType.APPLICATION_JSON)
                    .content("{\"position\":" + position + "}"))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.data.lastPosition").value(position == 500 || position == 100 ? 500 : 540))
                    .andExpect(jsonPath("$.data.completed").value(position == 540 || position == 200));
        }
        call("student_a", get("/api/courses/me")).andExpect(jsonPath("$.data[0].progressPercent").value(33.3));
    }

    @Test
    void renamePreservesLessonLength() throws Exception {
        String path = chaptersUrl() + "/9201/lessons/9301";
        for (String body : new String[]{
                "{\"title\":\"Updated\",\"orderIndex\":0}",
                "{\"title\":\"Updated again\",\"orderIndex\":0,\"contentType\":\"VIDEO\"}"}) {
            call("lecturer_a", put(path).contentType(MediaType.APPLICATION_JSON).content(body))
                    .andExpect(status().isOk()).andExpect(jsonPath("$.totalLength").value(600));
        }
    }

    @Test
    void invalidLessonTypeRejectedEvenWithoutLength() throws Exception {
        call("lecturer_a", post(chaptersUrl() + "/9201/lessons").contentType(MediaType.APPLICATION_JSON)
                .content("""
                        {"title":"Invalid","orderIndex":99,"contentType":"abc"}
                        """)).andExpect(status().isBadRequest());
    }

    @Test
    void chaptersRejectMissingOrderAndOversizedTitles() throws Exception {
        call("lecturer_a", post(chaptersUrl()).contentType(MediaType.APPLICATION_JSON)
                .content("{\"title\":\"No order\"}")).andExpect(status().isBadRequest());
        call("lecturer_a", post(chaptersUrl()).contentType(MediaType.APPLICATION_JSON)
                .content("{\"title\":\"" + "a".repeat(256) + "\",\"orderIndex\":20}"))
                .andExpect(status().isBadRequest());
    }

    @Test
    void deletionExplainsWhyLearningHistoryIsProtected() throws Exception {
        call("lecturer_a", post("/api/courses/9101/enrollments").contentType(MediaType.APPLICATION_JSON)
                .content("{\"studentId\":9001}")).andExpect(status().isCreated());
        call("student_a", post("/api/lessons/9302/complete")).andExpect(status().isOk());
        for (String path : new String[]{"/9201/lessons/9302", "/9201"}) {
            call("lecturer_a", delete(chaptersUrl() + path)).andExpect(status().isConflict())
                    .andExpect(jsonPath("$.message").value("Cannot delete content with learning history"));
        }
    }
}
