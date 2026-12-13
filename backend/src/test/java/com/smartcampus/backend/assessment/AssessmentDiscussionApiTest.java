package com.smartcampus.backend.assessment;

import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.jdbc.Sql;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;

import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@ActiveProfiles("test")
@Transactional
@Sql("/sql/assessment-discussion-data.sql")
class AssessmentDiscussionApiTest {
    @Autowired WebApplicationContext context;
    private MockMvc mvc;

    @BeforeEach
    void setUp() { mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build(); }

    private String token(String username) throws Exception {
        String response = mvc.perform(post("/api/auth/login").contentType(MediaType.APPLICATION_JSON)
                .content("{\"username\":\"" + username + "\",\"password\":\"123456\"}"))
                .andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        java.util.List<String> tokens = JsonPath.read(response, "$..accessToken");
        return "Bearer " + tokens.getFirst();
    }

    @Autowired private org.springframework.jdbc.core.JdbcTemplate jdbc;

    private void seedQuestions() {
        jdbc.update("""
                INSERT INTO question_bank(id,course_id,content,question_type)
                VALUES (9921,9911,'First','SINGLE_CHOICE'),(9922,9911,'Second','SINGLE_CHOICE')
                """);
        jdbc.update("""
                INSERT INTO question_options(id,question_id,content,is_correct,order_index)
                VALUES (9931,9921,'A',true,0),(9932,9921,'B',false,1),
                       (9933,9922,'C',true,0),(9934,9922,'D',false,1)
                """);
    }

    @Autowired private AttemptService attempts;

    @Test
    void historyIsReadOnlyAndGradingWaitsForGracePeriod() throws Exception {
        seedQuestions();
        String student = token("assessment_student");
        jdbc.update("""
                INSERT INTO assessments(id,course_id,title,status,duration_minutes,max_attempts)
                VALUES (9941,9911,'Test','PUBLISHED',1,1)
                """);
        jdbc.update("INSERT INTO assessment_questions(assessment_id,question_id,order_index,points) VALUES (9941,9921,0,1)");
        String path = "/api/courses/9911/quizzes/9941/attempts";
        String body = mvc.perform(post(path).header("Authorization", student)).andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        int id = JsonPath.read(body, "$.attemptId");
        mvc.perform(put(path + "/" + id + "/answers").header("Authorization", student)
                .contentType(MediaType.APPLICATION_JSON).content("{\"answers\":{\"9921\":[9931]}}"))
                .andExpect(status().isNoContent());
        jdbc.update("UPDATE assessment_attempts SET start_time=? WHERE id=?", QuizTime.now().minusSeconds(65), id);
        attempts.gradeExpired();
        jdbc.update("UPDATE assessment_attempts SET start_time=? WHERE id=?", QuizTime.now().minusMinutes(3), id);
        mvc.perform(get("/api/courses/9911/my-attempts").header("Authorization", student))
                .andExpect(jsonPath("$[0].status").value("IN_PROGRESS"));
        attempts.gradeExpired();
        attempts.gradeExpired();
        mvc.perform(get("/api/courses/9911/my-attempts").header("Authorization", student))
                .andExpect(jsonPath("$[0].status").value("GRADED")).andExpect(jsonPath("$[0].score").value(1.0));
        org.junit.jupiter.api.Assertions.assertEquals(1, jdbc.queryForObject(
                "SELECT COUNT(*) FROM quiz_activity_days WHERE course_id=9911 AND student_id=9902", Integer.class));
    }

    @Test
    void publicationActionsRequireStaffAndRespectState() throws Exception {
        seedQuestions();
        String lecturer = token("assessment_lecturer");
        String student = token("assessment_student");
        jdbc.update("INSERT INTO assessments(id,course_id,title,status,max_attempts) VALUES (9941,9911,'Test','PUBLISHED',1)");
        String path = "/api/courses/9911/quizzes/9941";
        mvc.perform(post(path + "/close").header("Authorization", student)).andExpect(status().isForbidden());
        mvc.perform(delete(path).header("Authorization", lecturer)).andExpect(status().isConflict());
        mvc.perform(post(path + "/unpublish").header("Authorization", lecturer)).andExpect(status().isNoContent());
        mvc.perform(delete(path).header("Authorization", lecturer)).andExpect(status().isNoContent());
    }

    @Test
    void rejectLongQuizPasswordAndExpiredPublication() throws Exception {
        seedQuestions();
        String lecturer = token("assessment_lecturer");
        String body = """
                {"title":"Test","endTime":"2021-01-01T00:00:00","maxAttempts":1,
                 "password":"%s","questions":[{"questionId":9921,"points":1}]}
                """;
        String path = "/api/courses/9911/quizzes";
        mvc.perform(post(path).header("Authorization", lecturer).contentType(MediaType.APPLICATION_JSON)
                .content(body.formatted("ệ".repeat(25)))).andExpect(status().isBadRequest());
        String result = mvc.perform(post(path).header("Authorization", lecturer)
                .contentType(MediaType.APPLICATION_JSON).content(body.formatted("ok")))
                .andExpect(status().isCreated()).andReturn().getResponse().getContentAsString();
        int quizId = JsonPath.read(result, "$.quiz.id");
        mvc.perform(post(path + "/" + quizId + "/publish").header("Authorization", lecturer))
                .andExpect(status().isBadRequest());
    }

    @Test
    void campusWindowPartialAutosaveResumeAndIdempotentSubmission() throws Exception {
        seedQuestions();
        String student = token("assessment_student");
        var now = java.time.LocalDateTime.now(java.time.ZoneId.of("Asia/Ho_Chi_Minh"));
        jdbc.update("""
                INSERT INTO assessments(id,course_id,title,status,start_time,end_time,max_attempts)
                VALUES (9941,9911,'Test','PUBLISHED',?,?,1)
                """, now.minusMinutes(5), now.plusMinutes(10));
        jdbc.update("""
                INSERT INTO assessment_questions(assessment_id,question_id,order_index,points)
                VALUES (9941,9921,0,1),(9941,9922,1,1)
                """);
        String path = "/api/courses/9911/quizzes/9941/attempts";
        String start = mvc.perform(post(path).header("Authorization", student))
                .andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        int id = JsonPath.read(start, "$.attemptId");
        String url = path + "/" + id;
        for (String answer : new String[]{"\"9921\":[9931]", "\"9922\":[9933]"}) {
            mvc.perform(put(url + "/answers").header("Authorization", student)
                    .contentType(MediaType.APPLICATION_JSON).content("{\"answers\":{" + answer + "}}"))
                    .andExpect(status().isNoContent());
        }
        mvc.perform(post(path).header("Authorization", student)).andExpect(status().isOk())
                .andExpect(jsonPath("$.attemptId").value(id))
                .andExpect(jsonPath("$.savedAnswers['9921']").value("[9931]"))
                .andExpect(jsonPath("$.savedAnswers['9922']").value("[9933]"));
        mvc.perform(post(url + "/submit").header("Authorization", student)
                .contentType(MediaType.APPLICATION_JSON).content("{\"answers\":{\"9999\":[]}}"))
                .andExpect(status().isBadRequest());
        for (String payload : new String[]{"{\"answers\":{\"9922\":[9933]}}", "{\"answers\":{}}"}) {
            mvc.perform(post(url + "/submit").header("Authorization", student)
                    .contentType(MediaType.APPLICATION_JSON).content(payload))
                    .andExpect(status().isOk()).andExpect(jsonPath("$.status").value("GRADED"))
                    .andExpect(jsonPath("$.score").value(2.0));
        }
        mvc.perform(post(path).header("Authorization", student)).andExpect(status().isConflict());
    }

    @Test
    void quizLifecycle_hidesAnswerKeyAndBlocksUnenrolledStudent() throws Exception {
        String lecturer = token("assessment_lecturer");
        String student = token("assessment_student");
        String outsider = token("assessment_outsider");
        String question = mvc.perform(post("/api/courses/9911/questions")
                .header("Authorization", lecturer).contentType(MediaType.APPLICATION_JSON)
                .content("""
                        {"content":"2 + 2?","type":"SINGLE_CHOICE","options":[
                          {"content":"4","correct":true},{"content":"5","correct":false}]}
                        """))
                .andExpect(status().isCreated()).andExpect(jsonPath("$.options[0].correct").value(true))
                .andReturn().getResponse().getContentAsString();
        int questionId = JsonPath.read(question, "$.id");

        mvc.perform(post("/api/courses/9911/quizzes").header("Authorization", student)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"title\":\"Forbidden\",\"maxAttempts\":1,\"questions\":[{\"questionId\":"
                        + questionId + ",\"points\":2}]}"))
                .andExpect(status().isForbidden());

        String quiz = mvc.perform(post("/api/courses/9911/quizzes")
                .header("Authorization", lecturer).contentType(MediaType.APPLICATION_JSON)
                .content("{\"title\":\"Quiz 1\",\"maxAttempts\":1,\"questions\":[{\"questionId\":"
                        + questionId + ",\"points\":2}]}"))
                .andExpect(status().isCreated()).andExpect(jsonPath("$.quiz.status").value("DRAFT"))
                .andReturn().getResponse().getContentAsString();
        int quizId = JsonPath.read(quiz, "$.quiz.id");

        mvc.perform(get("/api/courses/9911/quizzes").header("Authorization", student))
                .andExpect(status().isOk()).andExpect(jsonPath("$.length()").value(0));
        mvc.perform(post("/api/courses/9911/quizzes/{id}/publish", quizId)
                .header("Authorization", lecturer)).andExpect(status().isOk());
        mvc.perform(get("/api/courses/9911/quizzes/{id}", quizId).header("Authorization", student))
                .andExpect(status().isOk()).andExpect(jsonPath("$.questions[0].question.options[0].correct").doesNotExist());
        mvc.perform(get("/api/courses/9911/quizzes/{id}", quizId).header("Authorization", outsider))
                .andExpect(status().isForbidden());
        mvc.perform(put("/api/courses/9911/questions/{id}", questionId).header("Authorization", lecturer)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"content\":\"Changed\",\"type\":\"SHORT_ANSWER\"}"))
                .andExpect(status().isConflict());
    }

    @Test
    void discussionSupportsRepliesAndPreservesDeletedThread() throws Exception {
        String student = token("assessment_student");
        String lecturer = token("assessment_lecturer");
        String outsider = token("assessment_outsider");
        String root = mvc.perform(post("/api/courses/9911/discussions")
                .header("Authorization", student).contentType(MediaType.APPLICATION_JSON)
                .content("{\"content\":\"Question about lesson\"}"))
                .andExpect(status().isCreated()).andReturn().getResponse().getContentAsString();
        int rootId = JsonPath.read(root, "$.id");

        mvc.perform(post("/api/courses/9912/discussions").header("Authorization", lecturer)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"content\":\"Cross course\",\"parentId\":" + rootId + "}"))
                .andExpect(status().isNotFound());
        mvc.perform(post("/api/courses/9911/discussions").header("Authorization", lecturer)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"content\":\"Here is the answer\",\"parentId\":" + rootId + "}"))
                .andExpect(status().isCreated()).andExpect(jsonPath("$.parentId").value(rootId));
        mvc.perform(get("/api/courses/9911/discussions").header("Authorization", outsider))
                .andExpect(status().isForbidden());
        mvc.perform(delete("/api/courses/9911/discussions/{id}", rootId)
                .header("Authorization", student)).andExpect(status().isNoContent());
        mvc.perform(get("/api/courses/9911/discussions").header("Authorization", student))
                .andExpect(status().isOk()).andExpect(jsonPath("$.length()").value(2))
                .andExpect(jsonPath("$[0].deleted").value(true))
                .andExpect(jsonPath("$[1].content").value("Here is the answer"));
    }
}
