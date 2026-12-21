-- Bosch CIP UI Performance & Jank Analysis Queries
-- Run with: trace_processor_shell --query-file app_jank.sql <trace_file>

INCLUDE PERFETTO MODULE android.frames.timeline;

-- 1. All Janky Frames Sorted by Duration
SELECT
  process_name,
  ROUND(dur / 1e6, 2) AS duration_ms,
  jank_type,
  on_time_finish
FROM android_frames
WHERE is_jank = 1
ORDER BY dur DESC
LIMIT 25;

-- 2. Aggregated Frame Statistics by Application Process
SELECT
  process_name,
  COUNT(*) AS total_frames,
  SUM(CASE WHEN is_jank = 1 THEN 1 ELSE 0 END) AS janky_frames_count,
  ROUND(100.0 * SUM(CASE WHEN is_jank = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS jank_percentage,
  ROUND(AVG(dur) / 1e6, 2) AS avg_frame_ms,
  ROUND(MAX(dur) / 1e6, 2) AS max_frame_ms
FROM android_frames
WHERE process_name IS NOT NULL
GROUP BY process_name
ORDER BY janky_frames_count DESC;
