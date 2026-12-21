-- Bosch CIP CPU C-States and Frequency Residency Analysis
-- Run with: trace_processor -q power_cstates.sql <trace_file>

INCLUDE PERFETTO MODULE linux.cpu.idle;
INCLUDE PERFETTO MODULE linux.cpu.frequency;

-- 1. Time Spent in CPU Idle States (C-States per Core)
SELECT
  cpu,
  CASE
    WHEN idle = -1 THEN 'Active (C0)'
    ELSE 'Idle (C' || (idle + 1) || ')'
  END AS c_state,
  ROUND(SUM(dur) / 1e6, 2) AS total_time_ms,
  ROUND(100.0 * SUM(dur) / SUM(SUM(dur)) OVER(PARTITION BY cpu), 2) AS time_pct
FROM cpu_idle_counters
GROUP BY cpu, c_state
ORDER BY cpu, total_time_ms DESC;

-- 2. Time Spent in CPU Frequency Steps (P-States Residency)
SELECT
  cpu,
  CAST(freq / 1000 AS INT) AS freq_mhz,
  ROUND(SUM(dur) / 1e6, 2) AS total_time_ms,
  ROUND(100.0 * SUM(dur) / SUM(SUM(dur)) OVER(PARTITION BY cpu), 2) AS time_pct
FROM cpu_frequency_counters
GROUP BY cpu, freq_mhz
ORDER BY cpu, total_time_ms DESC;
