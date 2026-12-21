#!/usr/bin/env bash
# Bosch CIP - System Power & Battery Tracing Capture Script
# Analyzes idle CPU states, wakelocks, and background wakeups
set -euo pipefail

DURATION_SEC="${1:-30}"
TARGET_SERIAL="${2:-${ANDROID_SERIAL:-emulator-5554}}"
ADB="adb -s ${TARGET_SERIAL}"
BASE_DIR="/mnt/disc3/perfetto-platform"
TIMESTAMP="$(date +"%Y%m%d_%H%M%S")"
OUTPUT_DIR="${BASE_DIR}/output"
TRACE_FILE="${OUTPUT_DIR}/power_${TIMESTAMP}.pftrace"
CONFIG_FILE="${BASE_DIR}/configs/system_power.pbtxt"

mkdir -p "${OUTPUT_DIR}"

echo "======================================================================"
echo " [Perfetto Platform] System Power & Battery Drain Trace"
echo " Target Device: ${TARGET_SERIAL}"
echo " Duration:      ${DURATION_SEC} seconds"
echo " Output file:   ${TRACE_FILE}"
echo "======================================================================"

echo "[1/4] Checking ADB connection (${TARGET_SERIAL})..."
${ADB} wait-for-device
if ${ADB} root 2>/dev/null; then
  echo "  -> Root access granted."
  sleep 2
  ${ADB} wait-for-device
else
  echo "  -> Note: Running with shell permissions."
fi

echo "[2/4] Starting power tracing session..."
${ADB} shell "perfetto --txt -c - -o /data/misc/perfetto-traces/power_trace.pftrace" < "${CONFIG_FILE}" &
PERFETTO_PID=$!

echo "[3/4] Recording power metrics for ${DURATION_SEC}s (keep device in target state)..."
sleep "${DURATION_SEC}"

echo "[4/4] Finalizing and pulling trace..."
wait "${PERFETTO_PID}" 2>/dev/null || true

${ADB} pull /data/misc/perfetto-traces/power_trace.pftrace "${TRACE_FILE}"
${ADB} shell "rm -f /data/misc/perfetto-traces/power_trace.pftrace" 2>/dev/null || true

echo "======================================================================"
echo " ✅ Power trace successfully captured: ${TRACE_FILE}"
echo " File size: $(du -h "${TRACE_FILE}" | cut -f1)"
echo ""
echo " To analyze wakelocks and C-states:"
echo "   ${BASE_DIR}/scripts/analyze_trace.sh ${TRACE_FILE} power"
echo "======================================================================"
