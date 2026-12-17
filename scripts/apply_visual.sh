#!/system/bin/sh
# AuraX Engine — live visual & blur settings (no reboot needed where supported)

: "${MODDIR:=/data/adb/modules/aura_x}"
. "$MODDIR/scripts/common.sh"

load_config
ROM_TYPE="$(detect_rom)"
SDK="$(get_sdk)"
RP="$(get_resetprop)"

# Determine effective blur state (respect optional gaming blur reduction)
EFF_BLUR="$BLUR_MASTER"
if [ "$BLUR_LEVEL" = "off" ]; then
  EFF_BLUR=0
fi
if [ "$PROFILE" = "gaming" ] && [ "$GAMING_REDUCE_BLUR" = "1" ]; then
  EFF_BLUR=0
fi

# 1. Window-level & live blur toggle
if [ "$EFF_BLUR" = "1" ]; then
  settings put global disable_window_blurs 0 >/dev/null 2>&1
  command -v wm >/dev/null 2>&1 && wm disable-blur 0 >/dev/null 2>&1
  settings put secure accessibility_reduce_transparency 0 >/dev/null 2>&1
  if [ "$ROM_TYPE" = "oneui" ]; then
    settings put system accessibility_reduce_transparency 0 >/dev/null 2>&1
    settings put system reduce_transparency 0 >/dev/null 2>&1
  fi
  if [ "$ROM_TYPE" = "miui" ] || [ "$ROM_TYPE" = "hyperos" ]; then
    settings put secure background_blur_enable 1 >/dev/null 2>&1
  fi
  if [ -n "$RP" ]; then
    "$RP" persist.sys.sf.disable_blurs 0 >/dev/null 2>&1
    "$RP" persist.sysui.disableBlur false >/dev/null 2>&1
    if [ "$LIVE_BLUR" = "1" ]; then
      "$RP" persist.sys.wm.disable_blur 0 >/dev/null 2>&1
      [ "$ROM_TYPE" = "miui" ] || [ "$ROM_TYPE" = "hyperos" ] && "$RP" persist.sys.background_blur_mode 0 >/dev/null 2>&1
    else
      [ "$ROM_TYPE" = "miui" ] || [ "$ROM_TYPE" = "hyperos" ] && "$RP" persist.sys.background_blur_mode 1 >/dev/null 2>&1
    fi
  fi
else
  settings put global disable_window_blurs 1 >/dev/null 2>&1
  command -v wm >/dev/null 2>&1 && wm disable-blur 1 >/dev/null 2>&1
  if [ "$ROM_TYPE" = "miui" ] || [ "$ROM_TYPE" = "hyperos" ]; then
    settings put secure background_blur_enable 0 >/dev/null 2>&1
  fi
  if [ -n "$RP" ]; then
    "$RP" persist.sys.sf.disable_blurs 1 >/dev/null 2>&1
    "$RP" persist.sysui.disableBlur true >/dev/null 2>&1
  fi
fi

# 1b. AOSP Material 3 Expressive blur flags (Android 15/16+, read-write aconfig flags only)
if [ "$ROM_TYPE" = "aosp" ] && [ "$SDK" -ge 35 ] 2>/dev/null && command -v device_config >/dev/null 2>&1; then
  if [ "$EFF_BLUR" = "1" ] && [ "$LIVE_BLUR" = "1" ] && [ "$EXPRESSIVE_BLUR" = "1" ]; then
    _exp="true"
  else
    _exp="false"
  fi
  device_config put systemui com.android.systemui.notification_shade_blur "$_exp" >/dev/null 2>&1
  device_config put systemui com.android.systemui.bouncer_ui_revamp "$_exp" >/dev/null 2>&1
  device_config put systemui com.android.systemui.glanceable_hub_blurred_background "$_exp" >/dev/null 2>&1
  device_config put launcher com.android.launcher3.all_apps_blur "$_exp" >/dev/null 2>&1
fi

# 2. Animation scales
case "$ANIM_SCALE" in
  0|0.25|0.5|0.75|0.85|1.0|1|1.2|1.5)
    settings put global window_animation_scale "$ANIM_SCALE" >/dev/null 2>&1
    settings put global transition_animation_scale "$ANIM_SCALE" >/dev/null 2>&1
    settings put global animator_duration_scale "$ANIM_SCALE" >/dev/null 2>&1
    ;;
esac

# 3. Refresh rate mode (safe: only applies numeric rates <= device peak if detectable)
case "$REFRESH_MODE" in
  auto)
    settings delete system min_refresh_rate >/dev/null 2>&1
    settings delete system peak_refresh_rate >/dev/null 2>&1
    ;;
  60|90|120)
    settings put system peak_refresh_rate "${REFRESH_MODE}.0" >/dev/null 2>&1
    if [ "$REFRESH_MODE" = "60" ]; then
      settings put system min_refresh_rate "60.0" >/dev/null 2>&1
    else
      settings put system min_refresh_rate "${REFRESH_MODE}.0" >/dev/null 2>&1
    fi
    ;;
esac

# 4. Disable HW overlays (optional; SurfaceFlinger transaction 1008)
if [ "$DISABLE_HW_OVERLAYS" = "1" ]; then
  service call SurfaceFlinger 1008 i32 1 >/dev/null 2>&1
else
  service call SurfaceFlinger 1008 i32 0 >/dev/null 2>&1
fi

log_info "Applied visual settings (eff_blur=$EFF_BLUR, live=$LIVE_BLUR, anim=$ANIM_SCALE, hz=$REFRESH_MODE, hw_ovl_off=$DISABLE_HW_OVERLAYS)"
