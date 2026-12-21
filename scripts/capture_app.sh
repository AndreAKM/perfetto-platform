#!/usr/bin/env bash
# Bosch CIP - Application Performance & UI Jank Tracing Capture Script
set -euo pipefail

PACKAGE="${1:-}"
DURATION_SEC="${2:-15}"
BASE_DIR="/mnt/disc3/perfetto-platform"
TIMESTAMP="$(date +"%Y%m%d_%H%M%S")"
OUTPUT_DIR="${BASE_DIR}/output"

if [ -z "${PACKAGE}" ]; then
  echo "Usage: $0 <package_name> [duration_seconds]"
  echo "Example: $0 com.bosch.automotive.settings 15"
  exit 1
fi

mkdir -p "${OUTPUT_DIR}"
TRACE_FILE="${OUTPUT_DIR}/app_${PACKAGE}_${TIMESTAMP}.pftrace"

echo "======================================================================"
echo " [Perfetto Platform] Application Performance Profiling"
echo " Target package: ${PACKAGE}"
echo " Duration: ${DURATION_SEC} seconds"
echo " Output file: ${TRACE_FILE}"
echo "======================================================================"

echo "[1/3] Checking ADB connection..."
adb wait-for-device

echo "[2/3] Recording app trace (FrameTimeline, Jank, RenderThread)..."
if command -v record_android_trace >/dev/null 2>&1; then
  record_android_trace \
    -o "${TRACE_FILE}" \
    -t "${DURATION_SEC}s" \
    -b 32mb \
    --app "${PACKAGE}" \
    sched freq gfx view wm am
else
  adb shell "perfetto -t ${DURATION_SEC}s -b 32mb -a ${PACKAGE} sched/sched_switch power/cpu_frequency gfx view wm am -o /data/misc/perfetto-traces/app.pftrace"
  adb pull /data/misc/perfetto-traces/app.pftrace "${TRACE_FILE}"
  adb shell "rm -f /data/misc/perfetto-traces/app.pftrace" 2>/dev/null || true
fi

echo "[3/3] Profiling complete."
echo "======================================================================"
echo " ✅ Application trace successfully captured: ${TRACE_FILE}"
echo " File size: $(du -h "${TRACE_FILE}" | cut -f1)"
echo ""
echo " To analyze frame jank:"
echo "   ${BASE_DIR}/scripts/analyze_trace.sh ${TRACE_FILE} app"
echo "======================================================================"
