-- Restore video-type learning materials for the expanded demo dataset.
-- Safe to re-run: adds only missing VIDEO entries, leaves existing materials intact.
-- Uses the YouTube example URL from the original seed-local.sql.
-- The original sample URL is not verified as a playable/appropriate lecture video.
-- Replace it with licensed, working course-specific video URLs before presenting.
START TRANSACTION;

INSERT INTO learning_materials (lesson_id, title, file_url, file_type)
SELECT l.id, v.title, v.url, 'VIDEO'
FROM (
    SELECT 301 AS lesson_id, 'Video minh họa: Kiến trúc fullstack' AS title, 'https://www.youtube.com/watch?v=xuP4g7IDgDM' AS url
    UNION ALL SELECT 304, 'Video minh họa: REST API và bảo mật', 'https://www.youtube.com/watch?v=xuP4g7IDgDM'
    UNION ALL SELECT 307, 'Video minh họa: Giao diện React', 'https://www.youtube.com/watch?v=xuP4g7IDgDM'
    UNION ALL SELECT 310, 'Video minh họa: Phân tích Big-O', 'https://www.youtube.com/watch?v=xuP4g7IDgDM'
    UNION ALL SELECT 319, 'Video minh họa: Kiến trúc Microservices', 'https://www.youtube.com/watch?v=xuP4g7IDgDM'
) AS v
JOIN lessons l ON l.id = v.lesson_id
WHERE NOT EXISTS (
    SELECT 1 FROM learning_materials m
    WHERE m.lesson_id = l.id AND m.file_type = 'VIDEO'
);

COMMIT;

SELECT l.id AS lesson_id, l.title AS lesson_title, COUNT(m.id) AS video_count
FROM lessons l
JOIN learning_materials m ON m.lesson_id = l.id AND m.file_type = 'VIDEO'
WHERE l.id IN (301, 304, 307, 310, 319)
GROUP BY l.id, l.title
ORDER BY l.id;
