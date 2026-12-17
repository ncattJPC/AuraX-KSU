#!/system/bin/sh
# AuraX Engine — memory (VM/ZRAM), I/O, and network baseline tweaks

: "${MODDIR:=/data/adb/modules/aura_x}"
. "$MODDIR/scripts/common.sh"

load_config
RAM_MB="$(get_ram_mb)"

# --- 1. VM & ZRAM tuning ---
if [ "$VM_TUNE" = "1" ]; then
  # Random read from ZRAM doesn't benefit from readahead clusters
  w 0 /proc/sys/vm/page-cluster
  w 100 /proc/sys/vm/vfs_cache_pressure
  w 0 /proc/sys/vm/oom_dump_tasks
  w 1 /proc/sys/vm/overcommit_memory
  w 50 /proc/sys/vm/overcommit_ratio
  w 10 /proc/sys/vm/stat_interval
  w 500 /proc/sys/vm/dirty_expire_centisecs
  w 100 /proc/sys/vm/dirty_writeback_centisecs

  if [ "$RAM_MB" -le 4096 ]; then
    # 3-4GB devices benefit from active ZRAM paging & slightly lower dirty backlog
    w 80 /proc/sys/vm/swappiness
    w 15 /proc/sys/vm/dirty_ratio
    w 5 /proc/sys/vm/dirty_background_ratio
  elif [ "$RAM_MB" -le 6144 ]; then
    w 60 /proc/sys/vm/swappiness
    w 20 /proc/sys/vm/dirty_ratio
    w 8 /proc/sys/vm/dirty_background_ratio
  else
    w 40 /proc/sys/vm/swappiness
    w 20 /proc/sys/vm/dirty_ratio
    w 10 /proc/sys/vm/dirty_background_ratio
  fi

  # Tune watermark_scale_factor if available (reduces kswapd stalls)
  w 125 /proc/sys/vm/watermark_scale_factor
fi

# --- 2. Storage I/O tuning ---
if [ "$IO_TUNE" = "1" ]; then
  for _q in /sys/block/mmcblk[0-9]/queue /sys/block/sd[a-f]/queue; do
    [ ! -d "$_q" ] && continue
    w 0 "$_q/iostats"
    w 0 "$_q/add_random"
    w 1 "$_q/rq_affinity"
    w 0 "$_q/nomerges"
    w 128 "$_q/read_ahead_kb"
    w 128 "$_q/nr_requests"

    # Prefer low-latency scheduler if available
    if [ -r "$_q/scheduler" ] && [ -w "$_q/scheduler" ]; then
      _avail="$(cat "$_q/scheduler" 2>/dev/null)"
      for _sched in kyber mq-deadline bfq noop none; do
        case " $_avail " in
          *" $_sched "*|*" [$_sched] "*)
            w "$_sched" "$_q/scheduler"
            break
            ;;
        esac
      done
    fi
  done
fi

# --- 3. Network latency & throughput ---
if [ "$NET_TUNE" = "1" ]; then
  w 3 /proc/sys/net/ipv4/tcp_fastopen
  w 1 /proc/sys/net/ipv4/tcp_low_latency
  w 1 /proc/sys/net/ipv4/tcp_sack
  w 1 /proc/sys/net/ipv4/tcp_ecn
  w 1 /proc/sys/net/ipv4/tcp_timestamps
  w 1 /proc/sys/net/ipv4/tcp_tw_reuse
  w 0 /proc/sys/net/ipv4/tcp_slow_start_after_idle
  w 1 /proc/sys/net/ipv4/tcp_window_scaling

  if [ "$NET_BBR" = "1" ] && [ -r /proc/sys/net/ipv4/tcp_available_congestion_control ]; then
    _cc="$(cat /proc/sys/net/ipv4/tcp_available_congestion_control 2>/dev/null)"
    case " $_cc " in
      *" bbr "*)
        w "fq" /proc/sys/net/core/default_qdisc
        w "bbr" /proc/sys/net/ipv4/tcp_congestion_control
        ;;
      *" westwood "*)
        w "westwood" /proc/sys/net/ipv4/tcp_congestion_control
        ;;
    esac
  fi
fi

log_info "Applied system tweaks (ram=${RAM_MB}MB, vm=$VM_TUNE, io=$IO_TUNE, net=$NET_TUNE)"
