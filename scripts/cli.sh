#!/system/bin/sh
# AuraX Engine — unified CLI (used by WebUI, action.sh, and `su -c aurax`)

: "${MODDIR:=/data/adb/modules/aura_x}"
. "$MODDIR/scripts/common.sh"

CMD="${1:-help}"
shift 2>/dev/null || true

validate_bool() {
  [ "$1" = "0" ] || [ "$1" = "1" ]
}

case "$CMD" in
  status)
    exec sh "$MODDIR/scripts/status_json.sh"
    ;;

  info)
    load_config
    echo "AuraX Engine"
    echo "  ROM     : $(detect_rom) | SoC: $(detect_soc) | GPU: $(detect_gpu)"
    echo "  Profile : $PROFILE"
    echo "  Blur    : master=$BLUR_MASTER live=$LIVE_BLUR expressive=$EXPRESSIVE_BLUR level=$BLUR_LEVEL"
    echo "  Anim    : ${ANIM_SCALE}x | Refresh: $REFRESH_MODE | Renderer: $HWUI_RENDERER"
    ;;

  profile)
    PROF="$1"
    case "$PROF" in
      powersave|balanced|performance|gaming)
        save_config_key "PROFILE" "$PROF"
        sh "$MODDIR/scripts/apply_profile.sh" "$PROF"
        echo "OK:$PROF"
        ;;
      *)
        echo "ERR: invalid profile (use powersave|balanced|performance|gaming)" >&2
        exit 1
        ;;
    esac
    ;;

  liveblur)
    case "$1" in
      on|1|true)
        save_config_key "BLUR_MASTER" "1"
        save_config_key "LIVE_BLUR" "1"
        save_config_key "EXPRESSIVE_BLUR" "1"
        [ "$(detect_rom)" = "oneui" ] && save_config_key "ONEUI_LIVE_BLUR" "1"
        load_config
        if [ "$BLUR_LEVEL" = "off" ] || [ "$BLUR_LEVEL" = "lite" ]; then
          save_config_key "BLUR_LEVEL" "full"
        fi
        sh "$MODDIR/scripts/build_props.sh" "$MODDIR"
        touch "$DATA_DIR/.reboot_needed"
        sh "$MODDIR/scripts/apply_visual.sh"
        update_module_desc
        echo "OK:liveblur_on"
        ;;
      off|0|false)
        save_config_key "LIVE_BLUR" "0"
        sh "$MODDIR/scripts/build_props.sh" "$MODDIR"
        touch "$DATA_DIR/.reboot_needed"
        sh "$MODDIR/scripts/apply_visual.sh"
        update_module_desc
        echo "OK:liveblur_off"
        ;;
      *)
        echo "ERR: use 'aurax liveblur on' or 'aurax liveblur off'" >&2
        exit 1
        ;;
    esac
    ;;

  set)
    KEY="$1"
    VAL="$2"
    NEEDS_REBUILD=0
    NEEDS_VISUAL=0
    NEEDS_SYSTEM=0
    NEEDS_PROFILE=0

    case "$KEY" in
      PROFILE)
        case "$VAL" in
          powersave|balanced|performance|gaming) NEEDS_PROFILE=1 ;;
          *) echo "ERR: invalid PROFILE" >&2; exit 1 ;;
        esac
        ;;
      BLUR_MASTER|LIVE_BLUR|EXPRESSIVE_BLUR)
        validate_bool "$VAL" || { echo "ERR: bool required" >&2; exit 1; }
        NEEDS_REBUILD=1; NEEDS_VISUAL=1
        ;;
      BLUR_LEVEL)
        case "$VAL" in
          full|smooth|lite|off) NEEDS_REBUILD=1; NEEDS_VISUAL=1 ;;
          *) echo "ERR: invalid BLUR_LEVEL" >&2; exit 1 ;;
        esac
        ;;
      ONEUI_LIVE_BLUR|ONEUI_HIGHEND_ANIM|MIUI_ADV_TEXTURES|TRIPLE_BUFFER)
        validate_bool "$VAL" || { echo "ERR: bool required" >&2; exit 1; }
        NEEDS_REBUILD=1
        ;;
      GAMING_REDUCE_BLUR|DISABLE_HW_OVERLAYS)
        validate_bool "$VAL" || { echo "ERR: bool required" >&2; exit 1; }
        NEEDS_VISUAL=1
        ;;
      ANIM_SCALE)
        case "$VAL" in
          0|0.25|0.5|0.75|0.85|1.0|1|1.2|1.5) NEEDS_VISUAL=1 ;;
          *) echo "ERR: invalid ANIM_SCALE" >&2; exit 1 ;;
        esac
        ;;
      REFRESH_MODE)
        case "$VAL" in
          auto|60|90|120) NEEDS_VISUAL=1 ;;
          *) echo "ERR: invalid REFRESH_MODE" >&2; exit 1 ;;
        esac
        ;;
      HWUI_RENDERER)
        case "$VAL" in
          auto|skiagl|skiavk) NEEDS_REBUILD=1 ;;
          *) echo "ERR: invalid HWUI_RENDERER" >&2; exit 1 ;;
        esac
        ;;
      VM_TUNE|IO_TUNE|NET_TUNE|NET_BBR)
        validate_bool "$VAL" || { echo "ERR: bool required" >&2; exit 1; }
        NEEDS_SYSTEM=1
        ;;
      TOUCH_BOOST)
        validate_bool "$VAL" || { echo "ERR: bool required" >&2; exit 1; }
        NEEDS_PROFILE=1
        ;;
      *)
        echo "ERR: unknown key '$KEY'" >&2
        exit 1
        ;;
    esac

    save_config_key "$KEY" "$VAL"
    [ "$NEEDS_REBUILD" = "1" ] && {
      sh "$MODDIR/scripts/build_props.sh" "$MODDIR"
      touch "$DATA_DIR/.reboot_needed"
    }
    [ "$NEEDS_VISUAL" = "1" ] && sh "$MODDIR/scripts/apply_visual.sh"
    [ "$NEEDS_SYSTEM" = "1" ] && sh "$MODDIR/scripts/apply_system.sh"
    [ "$NEEDS_PROFILE" = "1" ] && sh "$MODDIR/scripts/apply_profile.sh"
    update_module_desc
    echo "OK:${KEY}=${VAL}"
    ;;

  apply)
    load_config
    sh "$MODDIR/scripts/apply_visual.sh"
    sh "$MODDIR/scripts/apply_system.sh"
    sh "$MODDIR/scripts/apply_profile.sh" "$PROFILE"
    update_module_desc
    echo "OK:applied"
    ;;

  rebuild)
    sh "$MODDIR/scripts/build_props.sh" "$MODDIR"
    touch "$DATA_DIR/.reboot_needed"
    echo "OK:rebuilt"
    ;;

  drop_cache)
    sync
    w 3 /proc/sys/vm/drop_caches
    log_info "Dropped kernel page/dentry/inode caches"
    echo "OK:cache_dropped"
    ;;

  trim)
    if command -v sm >/dev/null 2>&1; then
      sm fstrim >/dev/null 2>&1 &
      log_info "Triggered Android sm fstrim"
      echo "OK:fstrim_started"
    else
      echo "ERR: sm command unavailable" >&2
      exit 1
    fi
    ;;

  dexopt)
    if [ -f "$DEXOPT_PID_FILE" ]; then
      _dpid="$(cat "$DEXOPT_PID_FILE" 2>/dev/null)"
      if [ -n "$_dpid" ] && kill -0 "$_dpid" 2>/dev/null; then
        echo "OK:already_running"
        exit 0
      fi
    fi
    log_info "Starting background dexopt (speed-profile)"
    (
      cmd package bg-dexopt-job >/dev/null 2>&1 || cmd package compile -m speed-profile -a >/dev/null 2>&1
      rm -f "$DEXOPT_PID_FILE" 2>/dev/null
      echo "[$(date '+%m-%d %H:%M:%S' 2>/dev/null)] [INFO] Background dexopt finished" >> "$LOG_FILE" 2>/dev/null
    ) </dev/null >/dev/null 2>&1 &
    echo "$!" > "$DEXOPT_PID_FILE"
    echo "OK:dexopt_started"
    ;;

  restart_ui)
    log_info "Restarting SystemUI on user request"
    pkill -f com.android.systemui >/dev/null 2>&1 || killall com.android.systemui >/dev/null 2>&1
    echo "OK:systemui_restarted"
    ;;

  reset)
    write_default_config
    sh "$MODDIR/scripts/build_props.sh" "$MODDIR"
    touch "$DATA_DIR/.reboot_needed"
    sh "$MODDIR/scripts/apply_visual.sh"
    sh "$MODDIR/scripts/apply_system.sh"
    sh "$MODDIR/scripts/apply_profile.sh" balanced
    log_info "Reset configuration to balanced defaults"
    echo "OK:reset"
    ;;

  logs)
    LINES="${1:-80}"
    case "$LINES" in
      ''|*[!0-9]*) LINES=80 ;;
    esac
    if [ -f "$LOG_FILE" ]; then
      tail -n "$LINES" "$LOG_FILE"
    else
      echo "(no logs yet)"
    fi
    ;;

  clear_logs)
    : > "$LOG_FILE" 2>/dev/null
    echo "OK:logs_cleared"
    ;;

  help|*)
    cat <<'EOF'
AuraX Engine CLI — usage:
  aurax info                 Show current summary
  aurax status               Emit JSON status
  aurax profile <name>       powersave | balanced | performance | gaming
  aurax liveblur on|off      Enable or disable realtime live blur
  aurax set <KEY> <VALUE>    Update & apply a config option
  aurax apply                Re-apply all live tweaks
  aurax rebuild              Regenerate system.prop & One UI overlay
  aurax drop_cache           Flush & drop RAM caches
  aurax trim                 Run storage fstrim
  aurax dexopt               Run background speed-profile app compile
  aurax restart_ui           Restart SystemUI
  aurax reset                Reset to balanced defaults
  aurax logs [n]             Show last n log lines
EOF
    ;;
esac
