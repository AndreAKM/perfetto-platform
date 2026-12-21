# Bosch CIP - Perfetto System Profiling Platform

Automated system profiling and performance analysis platform for **Bosch CIP (Android Automotive OS)** targeting Cuttlefish CVD and physical hardware targets.

---

## 📁 Directory Structure

* **`configs/`** — Pre-configured trace profiles (`.pbtxt`):
  - `boot_time.pbtxt` — Captures early boot phases: kernel init, Zygote, SystemServer, and CarService.
  - `system_power.pbtxt` — Power drain, wakelock, CPU C-state/frequency analysis for standby and sleep.
  - `app_profile.pbtxt` — Application rendering and UI jank analysis (FrameTimeline, RenderThread).
* **`scripts/`** — Automation and capture scripts:
  - `capture_boot.sh` — Automatic target reboot, boot trace recording, and trace extraction.
  - `capture_power.sh [duration_sec]` — Records system power metrics in idle/standby mode (default: 30s).
  - `capture_app.sh <package> [duration_sec]` — Profiles cold/warm start and UI jank for a specific package.
  - `analyze_trace.sh <trace.pftrace> [mode]` — Runs automated PerfettoSQL queries and generates a Markdown summary.
* **`queries/`** — Structured PerfettoSQL query library:
  - `boot_stages.sql` — SystemServer phase durations and threads blocked in D-state.
  - `power_wakelocks.sql` — Kernel/user wakeup sources and hold durations.
  - `power_cstates.sql` — CPU time distribution across C-states (active vs idle sleep depth).
  - `binder_latency.sql` — Top synchronous Binder IPC transactions.
  - `app_jank.sql` — Missed VSYNC deadlines and buffer stuffing detection.
* **`workflows/`** — Engineering guides:
  - `BOOT_ANALYSIS_GUIDE.md` — Methodology for measuring and optimizing cold boot time.
  - `POWER_DRAIN_GUIDE.md` — Methodology for tracking background battery drain and wakelocks.
* **`output/`** — Destination directory for captured `.pftrace` files and generated reports.

---

## 🚀 Quick Start

### 1. Capture Cold Boot Trace
```bash
/mnt/disc3/perfetto-platform/scripts/capture_boot.sh
```

### 2. Capture Idle Power & Battery Metrics
```bash
/mnt/disc3/perfetto-platform/scripts/capture_power.sh 60
```

### 3. Generate Analysis Report
```bash
/mnt/disc3/perfetto-platform/scripts/analyze_trace.sh \
  /mnt/disc3/perfetto-platform/output/boot_*.pftrace boot
```

### 4. Interactive Web UI
```bash
trace_processor --run-ui /mnt/disc3/perfetto-platform/output/boot_*.pftrace
```
*(Automatically starts a local RPC bridge and opens [https://ui.perfetto.dev/](https://ui.perfetto.dev/))*

## Setting up and launching the Cuttlefish Emulator for CIP

### 1. Host Preparation
Ensure KVM and TAP modules are loaded:
```bash
sudo modprobe kvm
sudo modprobe tun
ls /dev/kvm
```

### 2. Network Interfaces
Create TAP interfaces for the emulator network:
```bash
sudo ip tuntap add dev cvd-tap0 mode tap user $USER
sudo ip link set dev cvd-tap0 up
sudo ip tuntap add dev cvd-mtap0 mode tap user $USER
sudo ip link set dev cvd-mtap0 up
```

### 3. Build & Launch
Initialize the environment and launch the emulator from the AOSP root:
```bash
source build/envsetup.sh
lunch bosch_cip_cf_car_emulator-trunk_staging-userdebug
launch_cvd --config=auto
```

### 4. Verification
Verify the device is available and accessible via root:
```bash
adb devices       # Expected: 127.0.0.1:6520 device
adb root
adb shell getprop ro.build.fingerprint
```
