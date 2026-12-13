-- DATH_17: additive, idempotent scenario enrichment for the expanded 12-course demo.
-- ONLY run against the reset-demo-expanded dataset, after backing up smart_campus.
-- No DROP/DELETE/TRUNCATE, no schema or Flyway changes.
SET NAMES utf8mb4;
START TRANSACTION;

-- A hard guard prevents accidental mutation of other databases or newer schemas.
CREATE TEMPORARY TABLE _scenario_guard (ok INT NOT NULL CHECK (ok = 1));
INSERT INTO _scenario_guard
SELECT IF(DATABASE() = 'smart_campus'
  AND (SELECT COUNT(*) FROM courses WHERE id BETWEEN 101 AND 112) = 12
  AND (SELECT COUNT(*) FROM chapters WHERE id BETWEEN 201 AND 236) = 36
  AND (SELECT COUNT(*) FROM lessons WHERE id BETWEEN 301 AND 408) = 108
  AND (SELECT COUNT(*) FROM assessments WHERE id BETWEEN 601 AND 624) = 24
  AND (SELECT COUNT(*) FROM question_bank WHERE id BETWEEN 701 AND 772) = 72
  AND (SELECT COUNT(*) FROM users WHERE username IN
       ('admin','lecturer01','lecturer02','lecturer03','student01','student02','student03','student04')) = 8,
  1, 0);
DROP TEMPORARY TABLE _scenario_guard;

-- One marker makes every following operation a no-op after the first successful run.
SET @demo_apply = NOT EXISTS (
    SELECT 1 FROM notifications
    WHERE recipient_id = 1001 AND title = '[DEMO-SCENARIOS-V2] Seed complete'
);
SET @student01 = (SELECT id FROM users WHERE username = 'student01');

-- Student02: fully completed three enrolled courses (101, 102, 109).
-- Existing partial progress is promoted only on the FIRST application.
UPDATE learning_progress p
JOIN lessons l ON l.id = p.lesson_id
JOIN chapters c ON c.id = l.chapter_id
SET p.is_completed = TRUE, p.last_position = l.total_length
WHERE @demo_apply AND p.student_id = 1012 AND c.course_id IN (101,102,109);

INSERT INTO learning_progress(student_id,lesson_id,is_completed,last_position)
SELECT 1012,l.id,TRUE,l.total_length
FROM lessons l JOIN chapters c ON c.id=l.chapter_id
WHERE @demo_apply AND c.course_id IN (101,102,109)
AND NOT EXISTS (SELECT 1 FROM learning_progress p WHERE p.student_id=1012 AND p.lesson_id=l.id);

-- Student03: one-third of microservices 103, rather than an all-or-nothing record.
INSERT INTO learning_progress(student_id,lesson_id,is_completed,last_position)
SELECT 1013,l.id,TRUE,l.total_length
FROM lessons l JOIN chapters c ON c.id=l.chapter_id
WHERE @demo_apply AND c.course_id=103 AND l.id IN (319,320,321)
AND NOT EXISTS (SELECT 1 FROM learning_progress p WHERE p.student_id=1013 AND p.lesson_id=l.id);

-- Student01: engaged but still in progress in course 101.
INSERT INTO learning_progress(student_id,lesson_id,is_completed,last_position)
SELECT @student01,l.id,TRUE,l.total_length
FROM lessons l WHERE @demo_apply AND l.id IN (302,303)
AND NOT EXISTS (SELECT 1 FROM learning_progress p WHERE p.student_id=@student01 AND p.lesson_id=l.id);

-- For risk scoring, two distinct activity dates are necessary. Avoid fake completion
-- events for the disengaged learner; these are historical low-activity events.
INSERT INTO learning_activities(student_id, lesson_id, event_type, current_position, total_length, created_at)
SELECT v.student_id, v.lesson_id, v.event_type, v.pos, v.length, NOW() - INTERVAL v.days_ago DAY
FROM (
    SELECT 1012 student_id, 302 lesson_id, 'LESSON_COMPLETED' event_type, 900 pos, 900 length, 1 days_ago
    UNION ALL SELECT 1012,303,'LESSON_COMPLETED',1200,1200,2
    UNION ALL SELECT 1013,301,'LESSON_PROGRESS',60,600,18
    UNION ALL SELECT 1013,302,'LESSON_PROGRESS',75,900,20
    UNION ALL SELECT 1014,310,'LESSON_PROGRESS',20,600,19
    UNION ALL SELECT 1014,311,'LESSON_PROGRESS',45,900,22
    UNION ALL SELECT 1013,319,'LESSON_COMPLETED',600,600,6
    UNION ALL SELECT 1013,320,'LESSON_COMPLETED',900,900,8
) v WHERE @demo_apply;

-- Diverse graded attempts with consistent scores (three questions x two points).
INSERT INTO assessment_attempts(id,assessment_id,student_id,attempt_number,start_time,submit_time,score,status)
SELECT v.id,v.assessment_id,v.student_id,1,
       NOW()-INTERVAL v.days_ago DAY,
       NOW()-INTERVAL v.days_ago DAY+INTERVAL 8 MINUTE,
       v.score,'GRADED'
FROM (
    SELECT 9010 id,603 assessment_id,1012 student_id,2 days_ago,6.00 score
    UNION ALL SELECT 9011,603,1014,3,0.00
    UNION ALL SELECT 9012,605,1013,3,2.00
    UNION ALL SELECT 9013,617,1012,4,6.00
    UNION ALL SELECT 9014,605,1014,5,2.00
) v
WHERE @demo_apply
AND NOT EXISTS(SELECT 1 FROM assessment_attempts a WHERE a.id=v.id);

-- Also backfill answer details of two GRADED attempts from the original reset seed.
-- For each attempt, the first N questions are answered correctly, remaining wrong.
-- Correct multi-choice answers include ALL correct option ids in JSON array form.
INSERT INTO attempt_answers(attempt_id,question_id,answer_data,is_correct,score,feedback)
SELECT a.id, aq.question_id,
       CASE WHEN aq.order_index < CASE a.id
           WHEN 9001 THEN 3 WHEN 9002 THEN 2 WHEN 9010 THEN 3
           WHEN 9011 THEN 0 WHEN 9012 THEN 1 WHEN 9013 THEN 3
           WHEN 9014 THEN 1 ELSE 0 END
         THEN (SELECT CAST(CONCAT('[',GROUP_CONCAT(o.id ORDER BY o.id SEPARATOR ','),']') AS JSON)
               FROM question_options o WHERE o.question_id=aq.question_id AND o.is_correct=TRUE)
         ELSE (SELECT JSON_ARRAY(o.id) FROM question_options o
               WHERE o.question_id=aq.question_id AND o.is_correct=FALSE ORDER BY o.id LIMIT 1)
       END,
       IF(aq.order_index < CASE a.id
           WHEN 9001 THEN 3 WHEN 9002 THEN 2 WHEN 9010 THEN 3
           WHEN 9011 THEN 0 WHEN 9012 THEN 1 WHEN 9013 THEN 3
           WHEN 9014 THEN 1 ELSE 0 END,TRUE,FALSE),
       IF(aq.order_index < CASE a.id
           WHEN 9001 THEN 3 WHEN 9002 THEN 2 WHEN 9010 THEN 3
           WHEN 9011 THEN 0 WHEN 9012 THEN 1 WHEN 9013 THEN 3
           WHEN 9014 THEN 1 ELSE 0 END,aq.points,0),
       'Demo graded answer'
FROM assessment_attempts a
JOIN assessment_questions aq ON aq.assessment_id=a.assessment_id
WHERE @demo_apply AND a.id IN (9001,9002,9010,9011,9012,9013,9014)
AND NOT EXISTS (SELECT 1 FROM attempt_answers aa WHERE aa.attempt_id=a.id AND aa.question_id=aq.question_id);

-- Compute risk with the same weights and normalization as Java RiskModel:
-- inactivity 40%, incomplete lessons 30%, low graded score 30%.
-- If there are no grades, normalize the first two weights by 0.7.
CREATE TEMPORARY TABLE _scenario_metrics AS
SELECT v.student_id, v.course_id,
       LEAST(100,GREATEST(0,DATEDIFF(NOW(),(
          SELECT MAX(a.created_at) FROM learning_activities a
          JOIN lessons l ON l.id=a.lesson_id JOIN chapters c ON c.id=l.chapter_id
          WHERE a.student_id=v.student_id AND c.course_id=v.course_id
       ))) * 100.0 / 14) AS inactivity,
       100.0 - (
          SELECT 100.0 * SUM(CASE WHEN p.is_completed THEN 1 ELSE 0 END) / NULLIF(COUNT(*),0)
          FROM lessons l JOIN chapters c ON c.id=l.chapter_id
          LEFT JOIN learning_progress p ON p.lesson_id=l.id AND p.student_id=v.student_id
          WHERE c.course_id=v.course_id
       ) AS incomplete,
       100.0 - (
          SELECT AVG(LEAST(100,100.0*t.score / x.total_points))
          FROM assessment_attempts t JOIN assessments a ON a.id=t.assessment_id
          JOIN (SELECT assessment_id,SUM(points) total_points FROM assessment_questions
                GROUP BY assessment_id HAVING SUM(points)>0) x ON x.assessment_id=a.id
          WHERE t.student_id=v.student_id AND a.course_id=v.course_id AND t.status='GRADED'
       ) AS assessment_risk
FROM (
    SELECT 1012 student_id,101 course_id
    UNION ALL SELECT 1013,101
    UNION ALL SELECT 1014,102
    UNION ALL SELECT 1013,103
) v;

CREATE TEMPORARY TABLE _scenario_scores AS
SELECT student_id,course_id,inactivity,incomplete,assessment_risk,
       ROUND(LEAST(100,GREATEST(0,
          IF(assessment_risk IS NULL,
             (0.4*inactivity+0.3*incomplete)/0.7,
             0.4*inactivity+0.3*incomplete+0.3*assessment_risk
          ))),2) AS score
FROM _scenario_metrics;

INSERT INTO risk_assessments(student_id,course_id,risk_score,risk_level)
SELECT s.student_id,s.course_id,s.score,
       CASE WHEN s.score>=70 THEN 'HIGH' WHEN s.score>=40 THEN 'MEDIUM' ELSE 'LOW' END
FROM _scenario_scores s WHERE @demo_apply
AND NOT EXISTS(SELECT 1 FROM risk_assessments r WHERE r.student_id=s.student_id AND r.course_id=s.course_id);

INSERT INTO risk_factors(risk_assessment_id,factor_type,factor_value,description)
SELECT r.id,'INACTIVITY',s.inactivity,'Days since last learning activity'
FROM risk_assessments r JOIN _scenario_scores s ON s.student_id=r.student_id AND s.course_id=r.course_id
WHERE @demo_apply;
INSERT INTO risk_factors(risk_assessment_id,factor_type,factor_value,description)
SELECT r.id,'INCOMPLETE_LESSONS',s.incomplete,'Uncompleted lesson percentage'
FROM risk_assessments r JOIN _scenario_scores s ON s.student_id=r.student_id AND s.course_id=r.course_id
WHERE @demo_apply;
INSERT INTO risk_factors(risk_assessment_id,factor_type,factor_value,description)
SELECT r.id,'ASSESSMENT',s.assessment_risk,'100 minus normalized graded attempt score'
FROM risk_assessments r JOIN _scenario_scores s ON s.student_id=r.student_id AND s.course_id=r.course_id
WHERE @demo_apply AND s.assessment_risk IS NOT NULL;

-- Intervention history for teacher analytics/detail screens; warnings follow real risk.
INSERT INTO interventions(risk_assessment_id,created_by,intervention_type,description,status)
SELECT r.id, c.created_by,'REMINDER',
       'Demo: sinh viên ít tham gia hoạt động học và cần được hỗ trợ.','OPEN'
FROM risk_assessments r JOIN courses c ON c.id=r.course_id
WHERE @demo_apply AND r.risk_level='HIGH'
AND r.student_id IN (1013,1014);

INSERT INTO notifications(recipient_id,type,title,message,link,is_read)
SELECT r.student_id,'INTERVENTION','Cảnh báo học tập (demo)',
       'Bạn có nguy cơ chậm tiến độ. Hãy xem lại bài học và liên hệ giảng viên.',
       CONCAT('/courses/',r.course_id,'/lessons'),FALSE
FROM risk_assessments r
WHERE @demo_apply AND r.risk_level='HIGH' AND r.student_id IN (1013,1014);

-- Marker inserted LAST in the same transaction.
INSERT INTO notifications(recipient_id,type,title,message,link,is_read)
SELECT 1001,'NEW_CONTENT','[DEMO-SCENARIOS-V2] Seed complete',
       'Internal marker: rich student learning and risk scenarios installed.',NULL,TRUE
WHERE @demo_apply;

DROP TEMPORARY TABLE _scenario_scores;
DROP TEMPORARY TABLE _scenario_metrics;
COMMIT;

SELECT u.username, ra.course_id, ra.risk_level, ra.risk_score
FROM risk_assessments ra JOIN users u ON u.id=ra.student_id
WHERE (u.username,ra.course_id) IN
(('student02',101),('student03',101),('student04',102),('student03',103))
ORDER BY ra.course_id, u.username;
SELECT 'completed lessons student02' AS metric, COUNT(*) AS total
FROM learning_progress p JOIN lessons l ON l.id=p.lesson_id JOIN chapters c ON c.id=l.chapter_id
WHERE p.student_id=1012 AND c.course_id IN (101,102,109) AND p.is_completed=TRUE;
