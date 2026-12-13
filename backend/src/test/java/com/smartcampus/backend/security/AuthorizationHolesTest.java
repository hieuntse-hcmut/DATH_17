package com.smartcampus.backend.security;

import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.jdbc.Sql;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;

import java.util.HashMap;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * Kiểm tra gọi API trái phép.
 *
 * Mỗi test mô tả hành vi ĐÚNG. Test nào đang ĐỎ là một lỗ hổng chưa vá.
 * Đăng nhập bằng JWT thật qua /api/auth/login để đi đúng filter chain như production
 * (CourseAccess cần principal là CustomUserDetails, nên không dùng user("...") của spring-security-test).
 *
 * Dữ liệu (week42-test-data.sql): student_a 9001, student_b 9002 (INACTIVE),
 * lecturer_a 9003 (chủ mọi course test), lecturer_b 9004 (không phụ trách course nào).
 * Course 9101 published+open (chapter 9201, 9202; lesson 9301 VIDEO, 9302 TEXT, 9303 PDF),
 * 9102 draft, 9103 published+closed.
 */
@SpringBootTest
@ActiveProfiles("test")
@Transactional
@Sql("/sql/week42-test-data.sql")
class AuthorizationHolesTest {

    private static final String STUDENT = "student_a";
    private static final String LECTURER_OWNER = "lecturer_a";
    private static final String LECTURER_OTHER = "lecturer_b";
    private static final MediaType JSON = MediaType.APPLICATION_JSON;

    private static final String PUBLISH_AND_OPEN = """
            {"title":"Hacked","publicationState":"PUBLISHED","enrollmentOpen":true}
            """;

    @Autowired private WebApplicationContext context;
    private MockMvc mvc;
    private final Map<String, String> tokens = new HashMap<>();

    @BeforeEach
    void setUp() {
        mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    }

    // ================================================================ course

    @Autowired private org.springframework.jdbc.core.JdbcTemplate jdbc;

    @org.junit.jupiter.params.ParameterizedTest
    @org.junit.jupiter.params.provider.CsvSource({
            "student_a,403", "student_c,403", "lecturer_b,403", "lecturer_a,201", "admin_a,201"
    })
    void onlyCourseManagersMayAddStudents(String actor, int expected) throws Exception {
        as(actor, post("/api/courses/9101/enrollments").contentType(JSON)
                .content("{\"studentId\":9001}")).andExpect(status().is(expected));
        assertEquals(expected == 201 ? 1 : 0, jdbc.queryForObject(
                "SELECT COUNT(*) FROM enrollments WHERE course_id=9101 AND student_id=9001", Integer.class));
    }

    @Test
    void assignedLecturerCanEnrollAndStudentCannotRejoinAlone() throws Exception {
        jdbc.update("INSERT INTO course_lecturers(course_id, lecturer_id) VALUES (9101, 9004)");
        as(LECTURER_OTHER, post("/api/courses/9101/enrollments").contentType(JSON)
                .content("{\"studentId\":9001}")).andExpect(status().isCreated());
        as(STUDENT, post("/api/courses/9101/withdraw")).andExpect(status().isOk());
        as(STUDENT, post("/api/courses/9101/enroll")).andExpect(status().isForbidden());
        assertEquals("WITHDRAWN", jdbc.queryForObject(
                "SELECT status FROM enrollments WHERE course_id=9101 AND student_id=9001", String.class));
    }

    @Test
    void draftVisibilityDependsOnAssignment() throws Exception {
        as(LECTURER_OTHER, get("/api/courses")).andExpect(jsonPath("$[?(@.id == 9102)]").isEmpty());
        as(LECTURER_OTHER, get("/api/courses/9102")).andExpect(status().isNotFound());
        as(LECTURER_OWNER, get("/api/courses/9102")).andExpect(status().isOk());
        jdbc.update("INSERT INTO course_lecturers(course_id, lecturer_id) VALUES (9102, 9004)");
        as(LECTURER_OTHER, get("/api/courses/9102")).andExpect(status().isOk());
    }

    @Test
    void deactivationRevokesOriginalAndRenewedSessionsEvenAfterReactivation() throws Exception {
        String body = as(STUDENT, post("/api/auth/renew")).andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        String renewed = "Bearer " + JsonPath.<String>read(body, "$.accessToken");
        mvc.perform(get("/api/auth/me").header("Authorization", renewed)).andExpect(status().isOk());
        for (String state : new String[]{"INACTIVE", "ACTIVE"}) {
            as("admin_a", patch("/api/admin/users/9001/status").contentType(JSON)
                    .content("{\"status\":\"" + state + "\"}")).andExpect(status().isOk());
            as(STUDENT, get("/api/auth/me")).andExpect(status().isUnauthorized());
            mvc.perform(post("/api/auth/renew").header("Authorization", renewed)).andExpect(status().isUnauthorized());
        }
        assertEquals(2, jdbc.queryForObject(
                "SELECT COUNT(*) FROM audit_logs WHERE acting_user_id=9005 AND target_user_id=9001", Integer.class));
        assertEquals(200, login(STUDENT, "123456").getResponse().getStatus());
    }

    @Test
    void roleChangeRevokesOldToken() throws Exception {
        token(STUDENT);
        as("admin_a", patch("/api/admin/users/9001/role").contentType(JSON)
                .content("{\"role\":\"LECTURER\"}")).andExpect(status().isOk());
        as(STUDENT, get("/api/auth/me")).andExpect(status().isUnauthorized());
    }

    @Test
    void statusRequiresAdminAndProtectsAdmins() throws Exception {
        as(STUDENT, patch("/api/admin/users/9006/status").contentType(JSON)
                .content("{\"status\":\"INACTIVE\"}")).andExpect(status().isForbidden());
        as("admin_a", patch("/api/admin/users/9005/status").contentType(JSON)
                .content("{\"status\":\"INACTIVE\"}")).andExpect(status().isBadRequest());
    }

    @Test
    void descriptionChecksBytesBeforeDatabaseWrite() throws Exception {
        as(LECTURER_OWNER, post("/api/courses").contentType(JSON)
                .content("{\"title\":\"Example\",\"description\":\"" + "ệ".repeat(22000) + "\"}"))
                .andExpect(status().isBadRequest());
    }

    @Test
    void quizActivityCountsTowardRiskEligibility() throws Exception {
        enrollStudent();
        jdbc.update("UPDATE enrollments SET enrolled_at=CURRENT_TIMESTAMP - INTERVAL 5 DAY WHERE student_id=9001");
        jdbc.update("INSERT INTO quiz_activity_days VALUES (9001,9101,CURRENT_DATE - INTERVAL 1 DAY),(9001,9101,CURRENT_DATE)");
        as(LECTURER_OWNER, post("/api/analytics/courses/9101/recompute"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.data").value(1));
        assertEquals(0, jdbc.queryForObject("""
                SELECT f.factor_value FROM risk_factors f JOIN risk_assessments r ON r.id=f.risk_assessment_id
                WHERE r.student_id=9001 AND r.course_id=9101 AND f.factor_type='INACTIVITY'
                ORDER BY r.id DESC LIMIT 1
                """, Integer.class));
    }

    @Test
    void student_cannotCreateCourse() throws Exception {
        as(STUDENT, post("/api/courses").contentType(JSON).content("""
                {"title":"Hack","createdBy":9003,"publicationState":"PUBLISHED","enrollmentOpen":true}
                """)).andExpect(status().isForbidden());
    }

    /** createdBy phải lấy từ JWT, không lấy từ body (sau khi bỏ field createdBy khỏi CreateCourseRequest). */
    @Test
    void createdBy_comesFromJwt_notFromRequestBody() throws Exception {
        as(LECTURER_OTHER, post("/api/courses").contentType(JSON).content("""
                {"title":"Spoofed","createdBy":9003}
                """))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.createdBy").value(9004));
    }

    @Test
    void student_cannotUpdateCourse() throws Exception {
        as(STUDENT, put("/api/courses/9101").contentType(JSON).content(PUBLISH_AND_OPEN))
                .andExpect(status().isForbidden());
    }

    @Test
    void unassignedLecturer_cannotUpdateCourse() throws Exception {
        as(LECTURER_OTHER, put("/api/courses/9101").contentType(JSON).content(PUBLISH_AND_OPEN))
                .andExpect(status().isForbidden());
    }

    /** Đối chứng: chủ khoá học vẫn sửa được. */
    @Test
    void assignedLecturer_canUpdateCourse() throws Exception {
        as(LECTURER_OWNER, put("/api/courses/9101").contentType(JSON).content(PUBLISH_AND_OPEN))
                .andExpect(status().isOk());
    }

    /** Chuỗi tấn công: student tự mở cửa sổ đăng ký của khoá đã đóng rồi tự enroll. */
    @Test
    void student_cannotReopenClosedCourse_thenSelfEnroll() throws Exception {
        as(STUDENT, put("/api/courses/9103").contentType(JSON).content(PUBLISH_AND_OPEN));
        as(STUDENT, post("/api/courses/9103/enroll"))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error_code").value("SELF_ENROLLMENT_DISABLED"));
    }

    /** Chuỗi tấn công: student tự publish khoá DRAFT rồi tự enroll. */
    @Test
    void student_cannotPublishDraftCourse_thenSelfEnroll() throws Exception {
        as(STUDENT, put("/api/courses/9102").contentType(JSON).content(PUBLISH_AND_OPEN));
        as(STUDENT, post("/api/courses/9102/enroll"))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error_code").value("SELF_ENROLLMENT_DISABLED"));
    }

    @Test
    void student_cannotSeeDraftCourse() throws Exception {
        as(STUDENT, get("/api/courses"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[?(@.id == 9102)]").isEmpty());
        as(STUDENT, get("/api/courses/9102")).andExpect(status().is4xxClientError());
    }

    // ====================================================== learning content

    @Test
    void notEnrolledStudent_cannotReadCourseContent() throws Exception {
        as(STUDENT, get("/api/courses/9101/chapters")).andExpect(status().isForbidden());
        as(STUDENT, get("/api/courses/9101/chapters/9201/lessons")).andExpect(status().isForbidden());
        as(STUDENT, get("/api/courses/9101/chapters/9201/lessons/9301/materials"))
                .andExpect(status().isForbidden());
    }

    @Test
    void unassignedLecturer_cannotReadCourseContent() throws Exception {
        as(LECTURER_OTHER, get("/api/courses/9101/chapters")).andExpect(status().isForbidden());
    }

    /** Đối chứng: student đã enroll vẫn đọc được nội dung. */
    @Test
    void enrolledStudent_canReadCourseContent() throws Exception {
        enrollStudent();
        as(STUDENT, get("/api/courses/9101/chapters"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(2));
    }

    // ===================================================== learning progress

    /** "Mark as done" chỉ dành cho nội dung không đo được (TEXT). Video/PDF phải qua PUT /progress. */
    @Test
    void student_cannotMarkVideoLessonDone_withoutWatching() throws Exception {
        enrollStudent();
        as(STUDENT, post("/api/lessons/9301/complete")).andExpect(status().isBadRequest());
        as(STUDENT, post("/api/lessons/9302/complete")).andExpect(status().isOk());
    }

    /** V5: độ dài bài lấy từ lessons.total_length (9301 = 600 giây), không lấy từ body. */
    @Test
    void student_cannotCompleteVideo_byFakingTotalLength() throws Exception {
        enrollStudent();
        as(STUDENT, put("/api/lessons/9301/progress").contentType(JSON)
                .content("{\"position\": 1, \"totalLength\": 1}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.completed").value(false));
        // Xem thật tới 90% của 600 giây thì hoàn thành
        as(STUDENT, put("/api/lessons/9301/progress").contentType(JSON)
                .content("{\"position\": 540}"))
                .andExpect(jsonPath("$.data.completed").value(true));
    }

    // ============================================================ assessment

    @Test
    void student_cannotReadQuizQuestions_beforeStartTime() throws Exception {
        String question = as(LECTURER_OWNER, post("/api/courses/9101/questions").contentType(JSON).content("""
                {"content":"2 + 2?","type":"SINGLE_CHOICE","options":[
                  {"content":"4","correct":true},{"content":"5","correct":false}]}
                """)).andExpect(status().isCreated()).andReturn().getResponse().getContentAsString();
        int questionId = JsonPath.read(question, "$.id");

        // MySQL TIMESTAMP tối đa 2038-01-19, nên dùng 2037
        String quiz = as(LECTURER_OWNER, post("/api/courses/9101/quizzes").contentType(JSON).content("""
                {"title":"Midterm","startTime":"2037-12-31T08:00:00","endTime":"2037-12-31T09:00:00",
                 "maxAttempts":1,"questions":[{"questionId":%d,"points":1}]}
                """.formatted(questionId))).andExpect(status().isCreated()).andReturn().getResponse().getContentAsString();
        int quizId = JsonPath.read(quiz, "$.quiz.id");
        as(LECTURER_OWNER, post("/api/courses/9101/quizzes/" + quizId + "/publish")).andExpect(status().isOk());

        enrollStudent();
        as(STUDENT, get("/api/courses/9101/quizzes/" + quizId)).andExpect(status().isForbidden());
    }

    // ================================================================= auth

    /** Tài khoản INACTIVE + sai mật khẩu phải trả về giống hệt tài khoản ACTIVE + sai mật khẩu. */
    @Test
    void login_inactiveAccount_isIndistinguishableFromWrongPassword() throws Exception {
        MvcResult active = login("student_a", "wrong-password");
        MvcResult inactive = login("student_b", "wrong-password");

        assertEquals(401, active.getResponse().getStatus());
        assertEquals(active.getResponse().getStatus(), inactive.getResponse().getStatus());
        assertEquals(active.getResponse().getContentAsString(), inactive.getResponse().getContentAsString());
    }

    // ============================================================== helpers

    private ResultActions as(String username, MockHttpServletRequestBuilder request) throws Exception {
        return mvc.perform(request.header("Authorization", token(username)));
    }

    private String token(String username) throws Exception {
        String cached = tokens.get(username);
        if (cached != null) {
            return cached;
        }
        String body = login(username, "123456").getResponse().getContentAsString();
        String token = "Bearer " + JsonPath.<String>read(body, "$.accessToken");
        tokens.put(username, token);
        return token;
    }

    private MvcResult login(String username, String password) throws Exception {
        return mvc.perform(post("/api/auth/login").contentType(JSON)
                .content("{\"username\":\"" + username + "\",\"password\":\"" + password + "\"}"))
                .andReturn();
    }

    private void enrollStudent() throws Exception {
        as(LECTURER_OWNER, post("/api/courses/9101/enrollments").contentType(JSON)
                .content("{\"studentId\":9001}")).andExpect(status().isCreated());
    }
}
