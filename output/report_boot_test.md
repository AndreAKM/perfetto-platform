# Perfetto Trace Analysis Report

- **Trace file:** `boot_test.pftrace`
- **Analysis mode:** `boot`
- **Generated on:** 2026-12-21 10:51:59 UTC
- **Engine:** `Perfetto v59.1-1e9c61e98 (1e9c61e9844affd7dccd3d42d9ea9f3a3d10cf6d)`

---

## Boot Stages & SystemServer Timing

```text
Trace loaded: 6.39 MB in 0.14s (45.4 MB/s)
Query executed in 3 ms
"stage_name","duration_ms","offset_from_start_ms"

"thread_name","process_name","blocked_events_count","total_d_state_ms","max_single_block_ms"
"trigger_perfett","trigger_perfett",3,2.340000,1.440000
"jbd2/dm-34-8","jbd2/dm-34-8",10,2.040000,0.370000
"binder:499_15","system_server",3,1.540000,0.910000
"binder:499_D","system_server",5,1.520000,0.790000
"system_server","system_server",8,1.480000,0.430000
"android.fg","system_server",3,1.240000,0.540000
"kworker/u8:3","kworker/u8:3",9,1.180000,0.240000
"hwrng","hwrng",1,1.080000,1.080000
"lowpool[0]","com.google.android.gms.ui",5,1.070000,0.970000
"binder:499_13","system_server",2,0.970000,0.880000
"binder:499_1B","system_server",1,0.900000,0.900000
"binder:357_3","/system/bin/surfaceflinger",1,0.740000,0.740000
"netd","/system/bin/netd",1,0.560000,0.560000
"Jit thread pool","com.google.android.gms.persistent",1,0.540000,0.540000
"ActivityManager","system_server",3,0.520000,0.320000

"process_name","context_switches","total_cpu_time_ms"
"/system/bin/traced_probes",400,504.150000
"system_server",4880,453.380000
"/vendor/bin/hw/android.hardware.sensors@2.1-service.multihal",2952,215.400000
"/vendor/bin/hw/android.hardware.graphics.composer@2.4-service",5020,108.860000
"kworker/1:2",1723,87.160000
"kcompactd0",164,80.440000
"com.android.phone",686,64.550000
"/apex/com.android.adbd/bin/adbd",320,51.540000
"com.android.systemui",146,49.890000
"com.google.android.dialer",156,44.250000
"com.google.android.gms.persistent",115,38.690000
"kworker/u8:3",374,37.800000
"/system/bin/traced",202,34.600000
"ps",5,27.850000
"kswapd0",10,24.410000
```

## Top Binder IPC Calls During Boot

```text
Trace loaded: 6.39 MB in 0.14s (46.6 MB/s)
Query executed in 32 ms
"client_process","client_thread","server_process","server_thread","is_sync","duration_ms"
"/system/bin/surfaceflinger","surfaceflinger","/vendor/bin/hw/android.hardware.graphics.composer@2.4-service","HwBinder:322_1",1,10.560000
"com.google.android.dialer","VvmTaskExecutor","com.android.phone","binder:865_B",1,3.700000
"com.google.android.gms.ui","GoogleApiHandle","com.google.android.gms.persistent","binder:1098_B",1,3.090000
"com.google.android.gms.persistent","GoogleApiHandle","system_server","binder:499_D",1,2.490000
"com.google.android.gms.persistent",".gms.persistent","system_server","binder:499_15",1,2.040000
"com.google.android.dialer","GoogleApiHandle","com.google.android.gms.persistent","binder:1098_B",1,1.780000
"com.android.phone","m.android.phone","system_server","binder:499_D",1,1.570000
"com.google.android.gms.ui",".android.gms.ui","system_server","binder:499_D",1,1.420000
"com.google.android.gms.unstable","id.gms.unstable","system_server","binder:499_1A",1,1.360000
"com.google.android.gms.ui","GoogleApiHandle","system_server","binder:499_1B",1,1.300000
"com.android.phone","binder:865_B","system_server","binder:499_D",1,1.200000
"com.android.systemui","BroadcastRunnin","system_server","binder:499_1B",1,1.130000
"com.android.phone","m.android.phone","system_server","binder:499_D",1,1.120000
"com.google.android.dialer","VvmTaskExecutor","com.android.phone","binder:865_B",1,1.110000
"/system/bin/surfaceflinger","surfaceflinger","/vendor/bin/hw/android.hardware.graphics.composer@2.4-service","HwBinder:322_1",1,1.070000
"com.android.phone","m.android.phone","system_server","binder:499_D",1,1.020000
"com.google.android.gms.persistent","lowpool[7]","system_server","binder:499_13",1,1.020000
"com.google.android.dialer","Blocking Thread","com.android.phone","binder:865_B",1,0.980000
"system_server","PowerStatsServi","/vendor/bin/hw/android.hardware.power.stats@1.0-service.mock","stats@1.0-servi",1,0.910000
"com.android.phone","m.android.phone","system_server","binder:499_1B",1,0.910000

"server_process","total_calls","total_server_time_ms","avg_duration_ms","max_duration_ms"
"system_server",567,85.220000,0.150000,2.490000
"com.android.phone",107,20.570000,0.190000,3.700000
"/vendor/bin/hw/android.hardware.graphics.composer@2.4-service",12,14.390000,1.200000,10.560000
"com.google.android.gms.persistent",14,5.550000,0.400000,3.090000
"/system/bin/servicemanager",19,1.020000,0.050000,0.210000
"/vendor/bin/hw/android.hardware.power.stats@1.0-service.mock",1,0.910000,0.910000,0.910000
"/system/bin/vold",3,0.770000,0.260000,0.320000
"com.google.android.gms.ui",3,0.660000,0.220000,0.660000
"com.google.android.dialer",7,0.190000,0.030000,0.190000
"/vendor/bin/hw/android.hardware.health@2.1-service",1,0.130000,0.130000,0.130000
"com.google.android.ims",5,0.000000,0.000000,0.000000
"com.google.android.gms.unstable",4,0.000000,0.000000,0.000000
"com.google.android.bluetooth",1,0.000000,0.000000,0.000000
"com.google.android.as",1,0.000000,0.000000,0.000000
"com.google.android.apps.nexuslauncher",1,0.000000,0.000000,0.000000
```

