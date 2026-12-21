-- Bosch CIP System Power & Wakelock Analysis Queries
-- Run with: trace_processor_shell --query-file power_wakelocks.sql <trace_file>

-- 1. Kernel Wakelocks Holding System Awake (Sorted by Total Duration)
SELECT
  slice.name AS wakelock_name,
  COUNT(*) AS activation_count,
  ROUND(SUM(slice.dur) / 1e6, 2) AS total_hold_time_ms,
  ROUND(AVG(slice.dur) / 1e6, 2) AS avg_hold_time_ms,
  ROUND(MAX(slice.dur) / 1e6, 2) AS max_single_hold_ms
FROM slice
JOIN track ON slice.track_id = track.id
WHERE track.name = 'wakeup_sources'
GROUP BY wakelock_name
ORDER BY total_hold_time_ms DESC;

-- 2. Top System Processes Consuming CPU during Supposed Idle/Standby Period
SELECT
  process.name AS process_name,
  thread.name AS thread_name,
  COUNT(*) AS wake_count,
  ROUND(SUM(sched.dur) / 1e6, 2) AS cpu_consumed_ms
FROM sched
JOIN thread USING (utid)
JOIN process USING (upid)
WHERE process.name IS NOT NULL
GROUP BY process.name, thread.name
ORDER BY cpu_consumed_ms DESC
LIMIT 15;
