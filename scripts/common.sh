#!/system/bin/sh
# AuraX Engine — shared helpers & config management (POSIX sh / mksh safe)

: "${MODDIR:=/data/adb/modules/aura_x}"
DATA_DIR="/data/adb/aura_x"
BACKUP_DIR="$DATA_DIR/backup"
CONFIG_FILE="$DATA_DIR/config.conf"
LOG_FILE="$DATA_DIR/aura_x.log"
BOOT_COUNT_FILE="$DATA_DIR/.boot_count"
ORIG_SETTINGS="$BACKUP_DIR/settings.orig"
DEXOPT_PID_FILE="$DATA_DIR/.dexopt.pid"

init_data_dirs() {
  mkdir -p "$DATA_DIR" "$BACKUP_DIR" 2>/dev/null
}

log_info() {
  init_data_dirs
  TS="$(date '+%m-%d %H:%M:%S' 2>/dev/null || echo '00-00 00:00:00')"
  printf '[%s] [INFO] %s\n' "$TS" "$*" >> "$LOG_FILE" 2>/dev/null
}

log_warn() {
  init_data_dirs
  TS="$(date '+%m-%d %H:%M:%S' 2>/dev/null || echo '00-00 00:00:00')"
  printf '[%s] [WARN] %s\n' "$TS" "$*" >> "$LOG_FILE" 2>/dev/null
}

# Safe write to sysfs/proc node (silently skips if missing or read-only)
w() {
  _val="$1"
  _path="$2"
  if [ -e "$_path" ] && [ -w "$_path" ]; then
    printf '%s' "$_val" > "$_path" 2>/dev/null
    return $?
  fi
  return 1
}

# Safe write with chmod +w attempt for root-owned 0444 nodes
wf() {
  _val="$1"
  _path="$2"
  if [ -e "$_path" ]; then
    if [ ! -w "$_path" ]; then
      chmod 0644 "$_path" 2>/dev/null
    fi
    printf '%s' "$_val" > "$_path" 2>/dev/null
    return $?
  fi
  return 1
}

get_sdk() {
  _sdk="$(getprop ro.build.version.sdk 2>/dev/null)"
  case "$_sdk" in
    ''|*[!0-9]*) echo "0" ;;
    *) echo "$_sdk" ;;
  esac
}

detect_rom() {
  if [ -n "$(getprop ro.build.version.oneui 2>/dev/null)" ] || [ -f "/system/etc/floating_feature.xml" ]; then
    echo "oneui"
  elif [ -n "$(getprop ro.mi.os.version.name 2>/dev/null)" ]; then
    echo "hyperos"
  elif [ -n "$(getprop ro.miui.ui.version.name 2>/dev/null)" ]; then
    echo "miui"
  elif [ -n "$(getprop ro.build.version.oplusrom 2>/dev/null)" ]; then
    echo "oplus"
  elif [ -n "$(getprop ro.build.version.emui 2>/dev/null)" ]; then
    echo "emui"
  else
    echo "aosp"
  fi
}

detect_soc() {
  _hw="$(getprop ro.hardware 2>/dev/null)"
  _plat="$(getprop ro.board.platform 2>/dev/null)"
  _soc="$(getprop ro.soc.model 2>/dev/null)"
  _comb="$(printf '%s %s %s' "$_hw" "$_plat" "$_soc" | tr 'A-Z' 'a-z')"
  case "$_comb" in
    *mt[0-9]*|*mediatek*|*helio*|*dimensity*) echo "mediatek" ;;
    *qcom*|*msm*|*sdm*|*sm[0-9]*|*lahaina*|*taro*|*kalama*|*bengal*|*trinket*) echo "qualcomm" ;;
    *exynos*|*s5e*|*universal[0-9]*) echo "exynos" ;;
    *gs[0-9]*|*tensor*|*zuma*) echo "tensor" ;;
    *kirin*|*hi[0-9]*) echo "kirin" ;;
    *unisoc*|*sprd*|*ums*) echo "unisoc" ;;
    *) echo "generic" ;;
  esac
}

detect_gpu() {
  if [ -d "/sys/class/kgsl/kgsl-3d0" ]; then
    echo "adreno"
  elif ls /sys/class/devfreq/*mali* >/dev/null 2>&1 || [ -d "/sys/module/ged" ] || [ -d "/proc/mali" ]; then
    echo "mali"
  elif ls /sys/class/devfreq/*gpu* >/dev/null 2>&1; then
    echo "gpu_devfreq"
  else
    echo "generic"
  fi
}

detect_root_mgr() {
  if [ "$KSU" = "true" ] || [ -d "/data/adb/ksu" ]; then
    echo "KernelSU"
  elif [ "$APATCH" = "true" ] || [ -d "/data/adb/ap" ]; then
    echo "APatch"
  elif [ -d "/data/adb/magisk" ]; then
    echo "Magisk"
  else
    echo "Root"
  fi
}

get_ram_mb() {
  _kb="$(awk '/^MemTotal:/ {print $2; exit}' /proc/meminfo 2>/dev/null)"
  case "$_kb" in
    ''|*[!0-9]*) echo "4096" ;;
    *) echo $((_kb / 1024)) ;;
  esac
}

get_resetprop() {
  if command -v resetprop >/dev/null 2>&1; then
    echo "resetprop"
  elif [ -x "/data/adb/ksu/bin/resetprop" ]; then
    echo "/data/adb/ksu/bin/resetprop"
  elif [ -x "/data/adb/ap/bin/resetprop" ]; then
    echo "/data/adb/ap/bin/resetprop"
  elif [ -x "/data/adb/magisk/resetprop" ]; then
    echo "/data/adb/magisk/resetprop"
  else
    echo ""
  fi
}

write_default_config() {
  init_data_dirs
  cat <<'EOF' > "$CONFIG_FILE"
# AuraX Engine configuration
PROFILE=balanced
BLUR_MASTER=1
LIVE_BLUR=1
EXPRESSIVE_BLUR=1
BLUR_LEVEL=full
ONEUI_LIVE_BLUR=1
ONEUI_HIGHEND_ANIM=1
MIUI_ADV_TEXTURES=1
GAMING_REDUCE_BLUR=0
ANIM_SCALE=0.85
REFRESH_MODE=auto
HWUI_RENDERER=auto
TRIPLE_BUFFER=1
DISABLE_HW_OVERLAYS=0
VM_TUNE=1
IO_TUNE=1
NET_TUNE=1
NET_BBR=1
TOUCH_BOOST=1
EOF
}

ensure_config_keys() {
  init_data_dirs
  if [ ! -f "$CONFIG_FILE" ]; then
    write_default_config
    return
  fi
  for _epair in \
    "PROFILE=balanced" \
    "BLUR_MASTER=1" \
    "LIVE_BLUR=1" \
    "EXPRESSIVE_BLUR=1" \
    "BLUR_LEVEL=full" \
    "ONEUI_LIVE_BLUR=1" \
    "ONEUI_HIGHEND_ANIM=1" \
    "MIUI_ADV_TEXTURES=1" \
    "GAMING_REDUCE_BLUR=0" \
    "ANIM_SCALE=0.85" \
    "REFRESH_MODE=auto" \
    "HWUI_RENDERER=auto" \
    "TRIPLE_BUFFER=1" \
    "DISABLE_HW_OVERLAYS=0" \
    "VM_TUNE=1" \
    "IO_TUNE=1" \
    "NET_TUNE=1" \
    "NET_BBR=1" \
    "TOUCH_BOOST=1"
  do
    _ek="${_epair%%=*}"
    if ! grep -q "^${_ek}=" "$CONFIG_FILE" 2>/dev/null; then
      echo "$_epair" >> "$CONFIG_FILE"
    fi
  done
}

load_config() {
  ensure_config_keys
  # Defaults
  PROFILE=balanced
  BLUR_MASTER=1
  LIVE_BLUR=1
  EXPRESSIVE_BLUR=1
  BLUR_LEVEL=full
  ONEUI_LIVE_BLUR=1
  ONEUI_HIGHEND_ANIM=1
  MIUI_ADV_TEXTURES=1
  GAMING_REDUCE_BLUR=0
  ANIM_SCALE=0.85
  REFRESH_MODE=auto
  HWUI_RENDERER=auto
  TRIPLE_BUFFER=1
  DISABLE_HW_OVERLAYS=0
  VM_TUNE=1
  IO_TUNE=1
  NET_TUNE=1
  NET_BBR=1
  TOUCH_BOOST=1

  while IFS='=' read -r _k _v; do
    case "$_k" in
      ''|'#'*) continue ;;
      PROFILE|BLUR_MASTER|LIVE_BLUR|EXPRESSIVE_BLUR|BLUR_LEVEL|ONEUI_LIVE_BLUR|ONEUI_HIGHEND_ANIM|MIUI_ADV_TEXTURES|GAMING_REDUCE_BLUR|ANIM_SCALE|REFRESH_MODE|HWUI_RENDERER|TRIPLE_BUFFER|DISABLE_HW_OVERLAYS|VM_TUNE|IO_TUNE|NET_TUNE|NET_BBR|TOUCH_BOOST)
        # Strip CR if any
        _v="$(printf '%s' "$_v" | tr -d '\r')"
        eval "${_k}=\"${_v}\""
        ;;
    esac
  done < "$CONFIG_FILE"
}

save_config_key() {
  _sk="$1"
  _sv="$2"
  ensure_config_keys
  if grep -q "^${_sk}=" "$CONFIG_FILE" 2>/dev/null; then
    sed "s|^${_sk}=.*|${_sk}=${_sv}|" "$CONFIG_FILE" > "$CONFIG_FILE.tmp" && mv -f "$CONFIG_FILE.tmp" "$CONFIG_FILE"
  else
    echo "${_sk}=${_sv}" >> "$CONFIG_FILE"
  fi
}

backup_settings_once() {
  init_data_dirs
  [ -f "$ORIG_SETTINGS" ] && return 0
  : > "$ORIG_SETTINGS"
  for _item in \
    "global|disable_window_blurs" \
    "global|window_animation_scale" \
    "global|transition_animation_scale" \
    "global|animator_duration_scale" \
    "secure|accessibility_reduce_transparency" \
    "system|accessibility_reduce_transparency" \
    "system|reduce_transparency" \
    "secure|background_blur_enable" \
    "system|min_refresh_rate" \
    "system|peak_refresh_rate"
  do
    _ns="${_item%%|*}"
    _key="${_item#*|}"
    _val="$(settings get "$_ns" "$_key" 2>/dev/null | tr -d '\r')"
    [ -z "$_val" ] && _val="null"
    printf '%s|%s|%s\n' "$_ns" "$_key" "$_val" >> "$ORIG_SETTINGS"
  done
  log_info "Backed up original Android settings to $ORIG_SETTINGS"
}

update_module_desc() {
  _um_prop="$MODDIR/module.prop"
  [ ! -f "$_um_prop" ] && return
  load_config
  if [ "$BLUR_MASTER" = "1" ] && [ "$BLUR_LEVEL" != "off" ]; then
    if [ "$LIVE_BLUR" = "1" ]; then
      _um_blur="LiveBlur:${BLUR_LEVEL}"
    else
      _um_blur="Blur:${BLUR_LEVEL}"
    fi
  else
    _um_blur="Blur:off"
  fi
  _um_rom="$(detect_rom)"
  _um_desc="[${PROFILE} | ${_um_blur} | ${_um_rom}] Balanced Full Blur, UI polish \\& performance suite for KernelSU. Open WebUI or run su -c aurax."
  sed "s#^description=.*#description=${_um_desc}#" "$_um_prop" > "$_um_prop.tmp" && mv -f "$_um_prop.tmp" "$_um_prop"
}

json_escape() {
  printf '%s' "$1" | tr '\r\n\t' '   ' | sed 's/\\/\\\\/g; s/"/\\"/g'
}
