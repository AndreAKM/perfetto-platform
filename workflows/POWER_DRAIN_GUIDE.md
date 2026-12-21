# Bosch CIP System Power & Battery Drain Diagnosis Guide

This guide details the procedure for profiling power consumption, battery drain, and idle states across standby, garage mode, and deep sleep.

---

## 1. Capturing Idle Power Trace

Record 60 seconds of idle or standby system behavior:
```bash
/mnt/disc3/perfetto-platform/scripts/capture_power.sh 60
```

---

## 2. Running Analysis

Execute the power analysis suite:
```bash
/mnt/disc3/perfetto-platform/scripts/analyze_trace.sh \
  /mnt/disc3/perfetto-platform/output/power_<timestamp>.pftrace power
```

### Key Metrics to Inspect

1. **Kernel Wakelocks (`wakeup_sources`):**
   - Check which driver or subsystem prevents the CPU from entering low-power suspend.
   - Long hold times or high activation counts point to misconfigured timers or pending I/O.

2. **CPU C-States (`cpuidle`):**
   - Cores should spend the majority of idle time in deep sleep states (C2/C3).
   - If cores remain stuck in `Active (C0)` with no user activity, inspect background thread scheduling (`sched_switch`).

3. **Binder Chatter:**
   - Excessive IPC traffic (e.g. sensor or bus polling every 10ms) repeatedly wakes `system_server`.
   - Use `queries/binder_latency.sql` to identify noisy sender/receiver process pairs.

## Using capture_power.sh for idle power analysis

To capture power usage, C-states, and wakelocks during an idle period:

1. **Quick capture (10 seconds)**:
   ```bash
   /mnt/disc3/perfetto-platform/scripts/capture_power.sh 10
   ```
   *Expected size: ~3-5 MB. Good for basic idle checks.*

2. **Long capture (60 seconds)**:
   ```bash
   /mnt/disc3/perfetto-platform/scripts/capture_power.sh 60
   ```
   *Expected size: ~20 MB. Recommended for analyzing deep sleep transitions.*

3. **Generate Report**:
   ```bash
   /mnt/disc3/perfetto-platform/scripts/analyze_trace.sh /mnt/disc3/perfetto-platform/output/power_<timestamp>.pftrace power
   ```
