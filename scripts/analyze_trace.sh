#!/usr/bin/env bash
# Bosch CIP - Trace Analysis and Report Generation Script
# Runs PerfettoSQL queries via trace_processor_shell and generates a Markdown summary.
set -euo pipefail

TRACE_FILE="${1:-}"
MODE="${2:-boot}"
BASE_DIR="/mnt/disc3/perfetto-platform"
OUTPUT_DIR="${BASE_DIR}/output"
QUERIES_DIR="${BASE_DIR}/queries"

if [ -z "${TRACE_FILE}" ] || [ ! -f "${TRACE_FILE}" ]; then
  echo "Usage: $0 <trace_file.pftrace> [boot|power|app|binder|all]"
  exit 1
fi

REPORT_FILE="${OUTPUT_DIR}/report_$(basename "${TRACE_FILE}" .pftrace).md"

# Resolve trace_processor binary
TP_BIN=""
if command -v trace_processor_shell >/dev/null 2>&1; then
  TP_BIN="trace_processor_shell"
elif command -v trace_processor >/dev/null 2>&1; then
  TP_BIN="trace_processor"
elif [ -x "/mnt/disc3/project/bosch_cip/android/qssi/prebuilts/tools/linux-x86_64/perfetto/trace_processor_shell" ]; then
  TP_BIN="/mnt/disc3/project/bosch_cip/android/qssi/prebuilts/tools/linux-x86_64/perfetto/trace_processor_shell"
else
  echo "❌ Error: trace_processor / trace_processor_shell binary not found."
  exit 1
fi

echo "======================================================================"
echo " [Perfetto Platform] Running SQL Analysis on Trace"
echo " Trace file: ${TRACE_FILE}"
echo " Mode: ${MODE}"
echo " Processor: $("${TP_BIN}" --version 2>&1 | head -n 1)"
echo " Report file: ${REPORT_FILE}"
echo "======================================================================"

cat << EOF > "${REPORT_FILE}"
# Perfetto Trace Analysis Report

- **Trace file:** \`$(basename "${TRACE_FILE}")\`
- **Analysis mode:** \`${MODE}\`
- **Generated on:** $(date -u +"%Y-%m-%d %H:%M:%S UTC")
- **Engine:** \`$("${TP_BIN}" --version 2>&1 | head -n 1)\`

---

EOF

run_query() {
  local title="$1"
  local sql_file="$2"

  if [ -f "${sql_file}" ]; then
    echo "  -> Executing: ${title}..."
    echo "## ${title}" >> "${REPORT_FILE}"
    echo "" >> "${REPORT_FILE}"
    echo '```text' >> "${REPORT_FILE}"
    "${TP_BIN}" -q "${sql_file}" "${TRACE_FILE}" >> "${REPORT_FILE}" 2>&1 || echo "Query failed or returned no data." >> "${REPORT_FILE}"
    echo '```' >> "${REPORT_FILE}"
    echo "" >> "${REPORT_FILE}"
  fi
}

case "${MODE}" in
  boot)
    run_query "Boot Stages & SystemServer Timing" "${QUERIES_DIR}/boot_stages.sql"
    run_query "Top Binder IPC Calls During Boot" "${QUERIES_DIR}/binder_latency.sql"
    ;;
  power)
    run_query "Kernel & User Wakelocks" "${QUERIES_DIR}/power_wakelocks.sql"
    run_query "CPU C-State Distribution (Sleep vs Active)" "${QUERIES_DIR}/power_cstates.sql"
    run_query "Top Binder IPC Transactions" "${QUERIES_DIR}/binder_latency.sql"
    ;;
  app)
    run_query "UI Jank and Frame Timeline Analysis" "${QUERIES_DIR}/app_jank.sql"
    run_query "Binder IPC Overhead" "${QUERIES_DIR}/binder_latency.sql"
    ;;
  binder)
    run_query "Synchronous Binder Transactions" "${QUERIES_DIR}/binder_latency.sql"
    ;;
  all)
    run_query "Boot Stages & SystemServer Timing" "${QUERIES_DIR}/boot_stages.sql"
    run_query "Kernel & User Wakelocks" "${QUERIES_DIR}/power_wakelocks.sql"
    run_query "CPU C-State Distribution" "${QUERIES_DIR}/power_cstates.sql"
    run_query "UI Jank and Frame Timeline Analysis" "${QUERIES_DIR}/app_jank.sql"
    run_query "Binder IPC Overhead" "${QUERIES_DIR}/binder_latency.sql"
    ;;
  *)
    echo "Unknown mode: ${MODE}. Available: boot, power, app, binder, all"
    exit 1
    ;;
esac

echo "======================================================================"
echo " ✅ Analysis complete. Report generated at:"
echo "   ${REPORT_FILE}"
echo "======================================================================"
