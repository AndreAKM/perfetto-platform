-- Bosch CIP Boot Time Analysis Queries
-- Run with: trace_processor_shell --query-file boot_stages.sql <trace_file>

-- 1. Top 20 Longest SystemServer and CarService Initialization Stages
SELECT
  slice.name AS stage_name,
  ROUND(slice.dur / 1e6, 2) AS duration_ms,
  ROUND((slice.ts - trace_start.start_ts) / 1e6, 2) AS offset_from_start_ms
FROM slice,
(SELECT MIN(ts) AS start_ts FROM slice) AS trace_start
WHERE slice.name LIKE 'SystemServerTiming:%'
   OR slice.name LIKE 'CarServiceTiming:%'
   OR slice.name LIKE 'Init:%'
ORDER BY slice.dur DESC
LIMIT 20;

-- 2. Threads Most Blocked in Uninterruptible Sleep (I/O Wait / D-State) during Boot
SELECT
  thread.name AS thread_name,
  process.name AS process_name,
  COUNT(*) AS blocked_events_count,
  ROUND(SUM(thread_state.dur) / 1e6, 2) AS total_d_state_ms,
  ROUND(MAX(thread_state.dur) / 1e6, 2) AS max_single_block_ms
FROM thread_state
JOIN thread USING (utid)
JOIN process USING (upid)
WHERE thread_state.state = 'D'
GROUP BY thread.name, process.name
ORDER BY total_d_state_ms DESC
LIMIT 15;

-- 3. Top 15 Processes by Total Scheduled CPU Time during Boot
SELECT
  process.name AS process_name,
  COUNT(*) AS context_switches,
  ROUND(SUM(sched.dur) / 1e6, 2) AS total_cpu_time_ms
FROM sched
JOIN thread USING (utid)
JOIN process USING (upid)
WHERE process.name IS NOT NULL
GROUP BY process.name
ORDER BY total_cpu_time_ms DESC
LIMIT 15;
