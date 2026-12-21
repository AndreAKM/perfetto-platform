#!/usr/bin/env bash
# Bosch CIP - Boot Time Tracing Capture Script
# Targets: Cuttlefish Automotive CVD & Hardware target
set -euo pipefail

BASE_DIR="/mnt/disc3/perfetto-platform"
TIMESTAMP="$(date +"%Y%m%d_%H%M%S")"
OUTPUT_DIR="${BASE_DIR}/output"
TRACE_FILE="${OUTPUT_DIR}/boot_${TIMESTAMP}.pftrace"
CONFIG_FILE="${BASE_DIR}/configs/boot_time.pbtxt"

# Support device serial argument or default to emulator-5554 / ANDROID_SERIAL
TARGET_SERIAL="${1:-${ANDROID_SERIAL:-emulator-5554}}"
ADB="adb -s ${TARGET_SERIAL}"

mkdir -p "${OUTPUT_DIR}"

echo "======================================================================"
echo " [Perfetto Platform] Starting Boot Time Trace Capture"
echo " Target Device: ${TARGET_SERIAL}"
echo " Timestamp:     ${TIMESTAMP}"
echo " Destination:   ${TRACE_FILE}"
echo "======================================================================"

# 1. Ensure device is available
echo "[1/6] Waiting for device over ADB (${TARGET_SERIAL})..."
${ADB} wait-for-device
if ${ADB} root 2>/dev/null; then
  echo "  -> adbd restarted as root."
  sleep 2
  ${ADB} wait-for-device
else
  echo "  -> Note: adbd could not restart as root (user build). Attempting standard shell access."
fi

# 2. Push config to target
echo "[2/6] Deploying boot tracing configuration..."
${ADB} shell "mkdir -p /data/misc/perfetto-configs /data/misc/perfetto-traces"
${ADB} push "${CONFIG_FILE}" /data/misc/perfetto-configs/boottrace.pbtxt

# 3. Configure system properties
echo "[3/6] Enabling persistent boot tracing flags..."
${ADB} shell "setprop persist.traced.enable 1"
${ADB} shell "setprop persist.debug.perfetto.boottrace 1"
${ADB} shell "setprop persist.perfetto.boottrace 1" 2>/dev/null || true

# Clean up any stale boot traces
${ADB} shell "rm -f /data/misc/perfetto-traces/boottrace.perfetto-trace /data/misc/perfetto-traces/boottrace.pftrace"

# 4. Reboot target
echo "[4/6] Rebooting target to record cold boot..."
${ADB} reboot

# 5. Wait for system to complete boot
echo "[5/6] Waiting for target to reconnect and complete boot..."
sleep 5
${ADB} wait-for-device

echo "  -> Waiting for sys.boot_completed=1..."
while [ "$(${ADB} shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" != "1" ]; do
  sleep 1
done
echo "  -> System reported boot_completed=1."

# Ensure boot completion trigger is fired to flush and stop tracing
${ADB} shell "/system/bin/trigger_perfetto boottrace_boot_completed 2>/dev/null || /system/bin/perfetto --trigger boottrace_boot_completed 2>/dev/null || true"

# Allow post-boot delay buffer (stop_delay_ms: 15000 in config)
echo "  -> Waiting for post-boot buffer flush (16s)..."
sleep 16

# 6. Retrieve trace
echo "[6/6] Pulling recorded boot trace from target..."
PULLED=false
for REMOTE_PATH in "/data/misc/perfetto-traces/boottrace.perfetto-trace" "/data/misc/perfetto-traces/boottrace.pftrace"; do
  if ${ADB} shell "[ -f ${REMOTE_PATH} ]" 2>/dev/null; then
    ${ADB} pull "${REMOTE_PATH}" "${TRACE_FILE}"
    PULLED=true
    break
  fi
done

if [ "${PULLED}" = "false" ]; then
  echo "❌ Error: Could not locate boot trace file on target in /data/misc/perfetto-traces/."
  exit 1
fi

echo "======================================================================"
echo " ✅ Boot trace successfully captured: ${TRACE_FILE}"
echo " File size: $(du -h "${TRACE_FILE}" | cut -f1)"
echo "======================================================================"

# Automatically run analysis report
if [ -x "${BASE_DIR}/scripts/analyze_trace.sh" ]; then
  echo ""
  echo "Running automated boot analysis report..."
  "${BASE_DIR}/scripts/analyze_trace.sh" "${TRACE_FILE}" boot
fi
