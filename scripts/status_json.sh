#!/system/bin/sh
# AuraX Engine — emits compact JSON status snapshot for WebUI

: "${MODDIR:=/data/adb/modules/aura_x}"
. "$MODDIR/scripts/common.sh"

load_config

MODEL="$(getprop ro.product.model 2>/dev/null)"
[ -z "$MODEL" ] && MODEL="$(getprop ro.product.vendor.model 2>/dev/null)"
[ -z "$MODEL" ] && MODEL="Android Device"
BRAND="$(getprop ro.product.brand 2>/dev/null)"
ANDROID_VER="$(getprop ro.build.version.release 2>/dev/null)"
SDK="$(get_sdk)"
KERNEL="$(uname -r 2>/dev/null)"
ROM="$(detect_rom)"
SOC="$(detect_soc)"
SOC_MODEL="$(getprop ro.soc.model 2>/dev/null)"
[ -z "$SOC_MODEL" ] && SOC_MODEL="$(getprop ro.board.platform 2>/dev/null)"
GPU="$(detect_gpu)"
ROOT_MGR="$(detect_root_mgr)"
VERSION="$(sed -n 's/^version=//p' "$MODDIR/module.prop" 2>/dev/null | head -n 1)"
[ -z "$VERSION" ] && VERSION="v1.0.0"

# RAM & ZRAM stats
RAM_TOTAL="$(awk '/^MemTotal:/ {print int($2/1024); exit}' /proc/meminfo 2>/dev/null)"
RAM_AVAIL="$(awk '/^MemAvailable:/ {print int($2/1024); exit}' /proc/meminfo 2>/dev/null)"
[ -z "$RAM_TOTAL" ] && RAM_TOTAL=0
[ -z "$RAM_AVAIL" ] && RAM_AVAIL=0
RAM_USED=$((RAM_TOTAL - RAM_AVAIL))
[ "$RAM_USED" -lt 0 ] && RAM_USED=0

SWAP_TOTAL="$(awk '/^SwapTotal:/ {print int($2/1024); exit}' /proc/meminfo 2>/dev/null)"
SWAP_FREE="$(awk '/^SwapFree:/ {print int($2/1024); exit}' /proc/meminfo 2>/dev/null)"
[ -z "$SWAP_TOTAL" ] && SWAP_TOTAL=0
[ -z "$SWAP_FREE" ] && SWAP_FREE=0
SWAP_USED=$((SWAP_TOTAL - SWAP_FREE))
[ "$SWAP_USED" -lt 0 ] && SWAP_USED=0

# CPU governor & first/big policy freq (MHz)
CPU_GOV="$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null)"
[ -z "$CPU_GOV" ] && CPU_GOV="unknown"
CPU_FREQ_KHZ="$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq 2>/dev/null)"
case "$CPU_FREQ_KHZ" in
  ''|*[!0-9]*) CPU_FREQ=0 ;;
  *) CPU_FREQ=$((CPU_FREQ_KHZ / 1000)) ;;
esac

# Max policy freq across cores
BIG_FREQ=0
for _p in /sys/devices/system/cpu/cpufreq/policy*/scaling_cur_freq; do
  [ ! -r "$_p" ] && continue
  _f="$(cat "$_p" 2>/dev/null)"
  case "$_f" in
    ''|*[!0-9]*) continue ;;
  esac
  _m=$((_f / 1000))
  [ "$_m" -gt "$BIG_FREQ" ] && BIG_FREQ="$_m"
done
[ "$BIG_FREQ" -eq 0 ] && BIG_FREQ="$CPU_FREQ"

# Battery temp (Celsius) & level
BATT_TEMP="0"
if [ -r /sys/class/power_supply/battery/temp ]; then
  _bt="$(cat /sys/class/power_supply/battery/temp 2>/dev/null)"
  case "$_bt" in
    ''|*[!0-9-]*) BATT_TEMP="0" ;;
    *) BATT_TEMP="$(awk -v t="$_bt" 'BEGIN {printf "%.1f", t/10}')" ;;
  esac
fi
BATT_CAP="$(cat /sys/class/power_supply/battery/capacity 2>/dev/null)"
case "$BATT_CAP" in
  ''|*[!0-9]*) BATT_CAP=0 ;;
esac

# Live blur prop check
SF_BLUR="$(getprop ro.surface_flinger.supports_background_blur 2>/dev/null)"
[ -z "$SF_BLUR" ] && SF_BLUR="0"
SF_EXPENSIVE="$(getprop ro.sf.blurs_are_expensive 2>/dev/null)"
[ -z "$SF_EXPENSIVE" ] && SF_EXPENSIVE="null"
SYSUI_DIS_BLUR="$(getprop persist.sysui.disableBlur 2>/dev/null)"
[ -z "$SYSUI_DIS_BLUR" ] && SYSUI_DIS_BLUR="false"
EXP_PROP="$(getprop is_expressive_design_enabled 2>/dev/null)"
[ -z "$EXP_PROP" ] && EXP_PROP="null"
WIN_BLUR_DIS="$(settings get global disable_window_blurs 2>/dev/null | tr -d '\r')"
[ -z "$WIN_BLUR_DIS" ] && WIN_BLUR_DIS="null"
TCP_CC="$(cat /proc/sys/net/ipv4/tcp_congestion_control 2>/dev/null)"
[ -z "$TCP_CC" ] && TCP_CC="cubic"

# Dexopt running?
DEX_RUNNING=0
if [ -f "$DEXOPT_PID_FILE" ]; then
  _dpid="$(cat "$DEXOPT_PID_FILE" 2>/dev/null)"
  if [ -n "$_dpid" ] && kill -0 "$_dpid" 2>/dev/null; then
    DEX_RUNNING=1
  else
    rm -f "$DEXOPT_PID_FILE" 2>/dev/null
  fi
fi

# Reboot needed flag
REBOOT_NEEDED=0
[ -f "$DATA_DIR/.reboot_needed" ] && REBOOT_NEEDED=1

printf '{'
printf '"version":"%s",' "$(json_escape "$VERSION")"
printf '"device":{'
printf '"model":"%s","brand":"%s","android":"%s","sdk":%s,"kernel":"%s","rom":"%s","soc":"%s","socModel":"%s","gpu":"%s","rootMgr":"%s"' \
  "$(json_escape "$MODEL")" \
  "$(json_escape "$BRAND")" \
  "$(json_escape "$ANDROID_VER")" \
  "$SDK" \
  "$(json_escape "$KERNEL")" \
  "$(json_escape "$ROM")" \
  "$(json_escape "$SOC")" \
  "$(json_escape "$SOC_MODEL")" \
  "$(json_escape "$GPU")" \
  "$(json_escape "$ROOT_MGR")"
printf '},'
printf '"telemetry":{'
printf '"ramUsed":%s,"ramTotal":%s,"swapUsed":%s,"swapTotal":%s,"cpuGov":"%s","cpuFreq":%s,"bigFreq":%s,"temp":%s,"battery":%s,"sfBlur":"%s","sfExpensive":"%s","sysuiDisableBlur":"%s","expressiveProp":"%s","winBlurDisabled":"%s","tcpCc":"%s","dexRunning":%s,"rebootNeeded":%s' \
  "$RAM_USED" "$RAM_TOTAL" "$SWAP_USED" "$SWAP_TOTAL" \
  "$(json_escape "$CPU_GOV")" "$CPU_FREQ" "$BIG_FREQ" \
  "$BATT_TEMP" "$BATT_CAP" \
  "$(json_escape "$SF_BLUR")" "$(json_escape "$SF_EXPENSIVE")" \
  "$(json_escape "$SYSUI_DIS_BLUR")" "$(json_escape "$EXP_PROP")" \
  "$(json_escape "$WIN_BLUR_DIS")" \
  "$(json_escape "$TCP_CC")" "$DEX_RUNNING" "$REBOOT_NEEDED"
printf '},'
printf '"config":{'
printf '"PROFILE":"%s","BLUR_MASTER":%s,"LIVE_BLUR":%s,"EXPRESSIVE_BLUR":%s,"BLUR_LEVEL":"%s","ONEUI_LIVE_BLUR":%s,"ONEUI_HIGHEND_ANIM":%s,"MIUI_ADV_TEXTURES":%s,"GAMING_REDUCE_BLUR":%s,"ANIM_SCALE":"%s","REFRESH_MODE":"%s","HWUI_RENDERER":"%s","TRIPLE_BUFFER":%s,"DISABLE_HW_OVERLAYS":%s,"VM_TUNE":%s,"IO_TUNE":%s,"NET_TUNE":%s,"NET_BBR":%s,"TOUCH_BOOST":%s' \
  "$PROFILE" "$BLUR_MASTER" "$LIVE_BLUR" "$EXPRESSIVE_BLUR" "$BLUR_LEVEL" "$ONEUI_LIVE_BLUR" "$ONEUI_HIGHEND_ANIM" \
  "$MIUI_ADV_TEXTURES" "$GAMING_REDUCE_BLUR" "$ANIM_SCALE" "$REFRESH_MODE" \
  "$HWUI_RENDERER" "$TRIPLE_BUFFER" "$DISABLE_HW_OVERLAYS" "$VM_TUNE" "$IO_TUNE" \
  "$NET_TUNE" "$NET_BBR" "$TOUCH_BOOST"
printf '}'
printf '}\n'
