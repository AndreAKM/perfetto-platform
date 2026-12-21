-- Bosch CIP Inter-Process Communication (Binder IPC) Latency Analysis
-- Run with: trace_processor -q binder_latency.sql <trace_file>

INCLUDE PERFETTO MODULE android.binder;

-- 1. Top 20 Longest Synchronous Binder Transactions
SELECT
  client_process,
  client_thread,
  server_process,
  server_thread,
  is_sync,
  ROUND(client_dur / 1e6, 2) AS duration_ms
FROM android_binder_txns
WHERE is_sync = 1 AND client_dur IS NOT NULL
ORDER BY client_dur DESC
LIMIT 20;

-- 2. Binder Transaction Aggregates by Server Process (Identifying IPC Bottlenecks)
SELECT
  server_process,
  COUNT(*) AS total_calls,
  ROUND(SUM(client_dur) / 1e6, 2) AS total_server_time_ms,
  ROUND(AVG(client_dur) / 1e6, 2) AS avg_duration_ms,
  ROUND(MAX(client_dur) / 1e6, 2) AS max_duration_ms
FROM android_binder_txns
WHERE server_process IS NOT NULL AND client_dur IS NOT NULL
GROUP BY server_process
ORDER BY total_server_time_ms DESC
LIMIT 15;
