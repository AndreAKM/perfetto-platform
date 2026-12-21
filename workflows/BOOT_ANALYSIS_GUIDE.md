# Bosch CIP Cold Boot Time Analysis Guide

This guide details the procedure for capturing and analyzing boot time metrics on the Bosch CIP Automotive platform across Cuttlefish CVD and physical hardware targets.

---

## 1. Automated Boot Trace Capture

Execute the automated capture script:
```bash
/mnt/disc3/perfetto-platform/scripts/capture_boot.sh
```

**Workflow:**
1. Enables persistent tracing: `setprop persist.traced.enable 1`.
2. Pushes `configs/boot_time.pbtxt` to `/data/misc/perfetto-configs/boottrace.pbtxt`.
3. Sets boot trigger flag: `setprop persist.perfetto.boottrace 1`.
4. Reboots target via `adb reboot`.
5. Awaits `sys.boot_completed=1` and post-boot buffer flush (15s).
6. Pulls trace to `/mnt/disc3/perfetto-platform/output/boot_<timestamp>.pftrace`.

---

## 2. Automated SQL Analysis

Generate the markdown summary:
```bash
/mnt/disc3/perfetto-platform/scripts/analyze_trace.sh \
  /mnt/disc3/perfetto-platform/output/boot_<timestamp>.pftrace boot
```

### Key Metrics to Inspect
* **SystemServerTiming phases:** Identify services exceeding budget during startup.
* **CarService initialization:** Ensure VHAL AIDL connects cleanly and VehicleProperties are registered.
* **D-State threads:** Review threads blocked in `Uninterruptible Sleep` waiting for storage I/O.
* **SurfaceFlinger early frame:** Verify time to first cluster/center screen render.

---

## 3. Interactive Web UI Analysis

```bash
trace_processor --run-ui /mnt/disc3/perfetto-platform/output/boot_<timestamp>.pftrace
```

In the UI:
1. Search slice names like `SystemServerTiming` or `CarServiceTiming`.
2. Review the `Actual Timeline` track for frame rendering deadlines.
3. Check `binder transaction` slices between `system_server` and automotive HALs.

## Capturing a clean boot trace (step-by-step)

The `capture_boot.sh` script automates the following steps:

1. **Prepare Device**:
   ```bash
   adb root
   adb shell setprop persist.traced.enable 1
   ```
2. **Push Configuration**:
   ```bash
   adb push /mnt/disc3/perfetto-platform/configs/boot_time.pbtxt /data/misc/perfetto-configs/boottrace.pbtxt
   ```
3. **Enable Boottrace**:
   ```bash
   adb shell setprop persist.perfetto.boottrace 1
   ```
4. **Reboot**:
   ```bash
   adb reboot
   ```
5. **Wait and Pull**:
   The script waits for `sys.boot_completed=1`, waits 15 seconds for the ring buffer to settle, and then pulls the trace:
   ```bash
   adb pull /data/misc/perfetto-traces/boottrace.pftrace ./boot_trace.pftrace
   ```
6. **Analyze**:
   ```bash
   /mnt/disc3/perfetto-platform/scripts/analyze_trace.sh ./boot_trace.pftrace boot
   ```
