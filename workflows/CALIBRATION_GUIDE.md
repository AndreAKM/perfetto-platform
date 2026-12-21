# Perfetto Calibration & Validation Guide

## 1. First-run calibration (Quick Smoke Test)

1. Ensure the emulator is running and `adb root` is active:
   ```bash
   adb devices
   adb root
   adb shell id   # Expected: uid=0(root)
   ```

2. Check Perfetto daemons:
   ```bash
   adb shell ps -A | grep -E "traced|perfetto"
   # Expected: traced, traced_probes
   ```

3. Run a quick 3-second calibration trace:
   ```bash
   adb shell perfetto --txt -c - -o /data/local/tmp/calibrate.pftrace -t 3s <<< '
   buffers: { size_kb: 4096 }
   data_sources: { config: { name: "linux.ftrace" ftrace_config: {} } }
   data_sources: { config: { name: "linux.process_stats" } }
   '
   ```

4. Pull and check file size:
   ```bash
   adb pull /data/local/tmp/calibrate.pftrace /tmp/calibrate.pftrace
   ls -lh /tmp/calibrate.pftrace   # Expected: > 100KB
   ```

## 2. Validate Configs

Check syntax without triggering full collection:
```bash
adb shell perfetto --txt --config 2>&1 < /mnt/disc3/perfetto-platform/configs/boot_time.pbtxt
adb shell perfetto --txt --config 2>&1 < /mnt/disc3/perfetto-platform/configs/system_power.pbtxt
```
*No syntax errors should be reported.*
