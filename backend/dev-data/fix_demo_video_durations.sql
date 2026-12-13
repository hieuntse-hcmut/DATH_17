-- Only repair 5 specific DEMO videos from add_demo_videos.sql.
-- The original example is a 10-second YouTube clip, while reset seed gave every lesson 600 seconds.
-- Back up your database before executing. This does not touch other lessons or progress.
START TRANSACTION;
UPDATE lessons AS l
JOIN learning_materials AS m ON m.lesson_id = l.id
SET l.total_length = 10
WHERE l.id IN (301, 304, 307, 310, 319)
  AND l.total_length = 600
  AND UPPER(m.file_type) = 'VIDEO'
  AND m.file_url = 'https://www.youtube.com/watch?v=xuP4g7IDgDM';
COMMIT;
SELECT l.id, l.title, l.total_length
FROM lessons AS l
WHERE l.id IN (301, 304, 307, 310, 319)
ORDER BY l.id;
