#!/system/bin/sh
# AuraX Engine — clean uninstaller (restores original Android settings)

DATA_DIR="/data/adb/aura_x"
ORIG_SETTINGS="$DATA_DIR/backup/settings.orig"

if [ -f "$ORIG_SETTINGS" ]; then
  while IFS='|' read -r NS KEY VAL; do
    [ -z "$NS" ] || [ -z "$KEY" ] && continue
    if [ "$VAL" = "null" ] || [ -z "$VAL" ]; then
      settings delete "$NS" "$KEY" >/dev/null 2>&1
    else
      settings put "$NS" "$KEY" "$VAL" >/dev/null 2>&1
    fi
  done < "$ORIG_SETTINGS"
else
  # Safe fallback restore
  settings delete global disable_window_blurs >/dev/null 2>&1
  settings put global window_animation_scale 1.0 >/dev/null 2>&1
  settings put global transition_animation_scale 1.0 >/dev/null 2>&1
  settings put global animator_duration_scale 1.0 >/dev/null 2>&1
  settings delete system min_refresh_rate >/dev/null 2>&1
  settings delete system peak_refresh_rate >/dev/null 2>&1
fi

if command -v device_config >/dev/null 2>&1; then
  device_config delete systemui com.android.systemui.notification_shade_blur >/dev/null 2>&1
  device_config delete systemui com.android.systemui.bouncer_ui_revamp >/dev/null 2>&1
  device_config delete systemui com.android.systemui.glanceable_hub_blurred_background >/dev/null 2>&1
  device_config delete launcher com.android.launcher3.all_apps_blur >/dev/null 2>&1
fi

rm -rf "$DATA_DIR" 2>/dev/null
