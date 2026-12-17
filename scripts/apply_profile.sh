#!/system/bin/sh
# AuraX Engine — live performance profiles (powersave / balanced / performance / gaming)
# Note: Never disables kernel thermal throttling for hardware safety.

: "${MODDIR:=/data/adb/modules/aura_x}"
. "$MODDIR/scripts/common.sh"

load_config
PROF="${1:-$PROFILE}"
SOC="$(detect_soc)"
GPU="$(detect_gpu)"

# Defaults per profile
case "$PROF" in
  powersave)
    STUNE_TOP=0
    UCLAMP_MIN=0
    UCLAMP_MAX=75
    PREFER_IDLE=0
    UP_RATE=4000
    DOWN_RATE=2000
    RA_KB=64
    GED_GAME=0
    GED_BOOST=0
    KGSL_THROTTLE=1
    KGSL_FORCE_CLK=0
    WIFI_LL=0
    SCHED_MIG=5000000
    ;;
  balanced)
    STUNE_TOP=10
    UCLAMP_MIN=10
    UCLAMP_MAX=100
    PREFER_IDLE=1
    UP_RATE=1000
    DOWN_RATE=8000
    RA_KB=128
    GED_GAME=0
    GED_BOOST=1
    KGSL_THROTTLE=1
    KGSL_FORCE_CLK=0
    WIFI_LL=0
    SCHED_MIG=2000000
    ;;
  performance)
    STUNE_TOP=25
    UCLAMP_MIN=25
    UCLAMP_MAX=100
    PREFER_IDLE=1
    UP_RATE=500
    DOWN_RATE=20000
    RA_KB=256
    GED_GAME=1
    GED_BOOST=1
    KGSL_THROTTLE=1
    KGSL_FORCE_CLK=0
    WIFI_LL=1
    SCHED_MIG=1000000
    ;;
  gaming)
    STUNE_TOP=45
    UCLAMP_MIN=45
    UCLAMP_MAX=100
    PREFER_IDLE=1
    UP_RATE=500
    DOWN_RATE=35000
    RA_KB=512
    GED_GAME=1
    GED_BOOST=1
    KGSL_THROTTLE=1
    KGSL_FORCE_CLK=1
    WIFI_LL=1
    SCHED_MIG=500000
    ;;
  *)
    log_warn "Unknown profile '$PROF', falling back to balanced"
    PROF="balanced"
    STUNE_TOP=10
    UCLAMP_MIN=10
    UCLAMP_MAX=100
    PREFER_IDLE=1
    UP_RATE=1000
    DOWN_RATE=8000
    RA_KB=128
    GED_GAME=0
    GED_BOOST=1
    KGSL_THROTTLE=1
    KGSL_FORCE_CLK=0
    WIFI_LL=0
    SCHED_MIG=2000000
    ;;
esac

# Respect user's TOUCH_BOOST toggle
if [ "$TOUCH_BOOST" = "0" ] && [ "$PROF" != "gaming" ]; then
  STUNE_TOP=0
  UCLAMP_MIN=0
fi

# --- 1. CPUFreq governor (schedutil / sugov_ext) ---
for _pol in /sys/devices/system/cpu/cpufreq/policy*; do
  [ ! -d "$_pol" ] && continue
  if [ -r "$_pol/scaling_available_governors" ]; then
    _govs="$(cat "$_pol/scaling_available_governors" 2>/dev/null)"
    case " $_govs " in
      *" schedutil "*)
        w "schedutil" "$_pol/scaling_governor"
        ;;
    esac
  fi

  # Tune schedutil rate limits if present
  for _dir in "$_pol/schedutil" "$_pol/sugov_ext" "$_pol/walt"; do
    [ ! -d "$_dir" ] && continue
    w "$UP_RATE" "$_dir/up_rate_limit_us"
    w "$DOWN_RATE" "$_dir/down_rate_limit_us"
    w "$UP_RATE" "$_dir/rate_limit_us"
  done
done

# --- 2. Kernel scheduler tuning ---
w "$SCHED_MIG" /proc/sys/kernel/sched_migration_cost_ns
w 0 /proc/sys/kernel/sched_schedstats
if [ "$PROF" = "gaming" ] || [ "$PROF" = "performance" ]; then
  w 1 /proc/sys/kernel/sched_child_runs_first
  w 0 /proc/sys/kernel/sched_autogroup_enabled
else
  w 0 /proc/sys/kernel/sched_child_runs_first
  w 1 /proc/sys/kernel/sched_autogroup_enabled
fi

# --- 3. Schedtune (4.14/4.19 EAS kernels) ---
if [ -d "/dev/stune/top-app" ]; then
  w "$STUNE_TOP" /dev/stune/top-app/schedtune.boost
  w "$PREFER_IDLE" /dev/stune/top-app/schedtune.prefer_idle
  w 0 /dev/stune/background/schedtune.boost
  w 0 /dev/stune/background/schedtune.prefer_idle
  if [ "$PROF" = "gaming" ] || [ "$PROF" = "performance" ]; then
    w 5 /dev/stune/foreground/schedtune.boost
  else
    w 0 /dev/stune/foreground/schedtune.boost
  fi
fi

# --- 4. UClamp (5.x / 6.x GKI kernels) ---
for _cg in /dev/cpuctl/top-app /sys/fs/cgroup/top-app; do
  if [ -d "$_cg" ]; then
    w "$UCLAMP_MIN" "$_cg/cpu.uclamp.min"
    w "$UCLAMP_MAX" "$_cg/cpu.uclamp.max"
    w "$PREFER_IDLE" "$_cg/cpu.uclamp.latency_sensitive"
  fi
done
for _cg in /dev/cpuctl/background /sys/fs/cgroup/background; do
  if [ -d "$_cg" ]; then
    w 0 "$_cg/cpu.uclamp.min"
    if [ "$PROF" = "powersave" ]; then
      w 30 "$_cg/cpu.uclamp.max"
    else
      w 50 "$_cg/cpu.uclamp.max"
    fi
  fi
done

# --- 5. I/O read-ahead per profile ---
if [ "$IO_TUNE" = "1" ]; then
  for _q in /sys/block/mmcblk[0-9]/queue /sys/block/sd[a-f]/queue; do
    [ -d "$_q" ] && w "$RA_KB" "$_q/read_ahead_kb"
  done
fi

# --- 6. GPU tuning (MediaTek GED / Mali / Adreno) ---
if [ "$SOC" = "mediatek" ] || [ -d "/sys/module/ged/parameters" ]; then
  w "$GED_GAME" /sys/module/ged/parameters/gx_game_mode
  w "$GED_BOOST" /sys/module/ged/parameters/gx_boost_on
  w "$GED_BOOST" /sys/module/ged/parameters/ged_boost_enable
  w 1 /sys/module/ged/parameters/gpu_dvfs_enable
  if [ "$PROF" = "gaming" ]; then
    w 1 /sys/module/ged/parameters/boost_gpu_enable
  else
    w 0 /sys/module/ged/parameters/boost_gpu_enable
  fi
fi

if [ "$GPU" = "adreno" ]; then
  KGSL="/sys/class/kgsl/kgsl-3d0"
  w "$KGSL_THROTTLE" "$KGSL/throttling"
  w "$KGSL_FORCE_CLK" "$KGSL/force_clk_on"
  w "$KGSL_FORCE_CLK" "$KGSL/force_bus_on"
  w "$KGSL_FORCE_CLK" "$KGSL/force_rail_on"
  if [ "$PROF" = "gaming" ]; then
    w 0 "$KGSL/bus_split"
  else
    w 1 "$KGSL/bus_split"
  fi
fi

# --- 7. Wi-Fi low latency (if supported) ---
if command -v cmd >/dev/null 2>&1; then
  if [ "$WIFI_LL" = "1" ]; then
    cmd wifi force-low-latency-mode enabled >/dev/null 2>&1
  else
    cmd wifi force-low-latency-mode disabled >/dev/null 2>&1
  fi
fi

# Persist if invoked directly and refresh visual if gaming_reduce_blur is on
if [ "$PROFILE" != "$PROF" ]; then
  save_config_key "PROFILE" "$PROF"
fi

if [ "$GAMING_REDUCE_BLUR" = "1" ]; then
  sh "$MODDIR/scripts/apply_visual.sh"
fi

update_module_desc
log_info "Applied profile '$PROF' (soc=$SOC, gpu=$GPU, stune=$STUNE_TOP, uclamp=$UCLAMP_MIN..$UCLAMP_MAX)"
