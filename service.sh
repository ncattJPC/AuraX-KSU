#!/system/bin/sh
# AuraX Engine — late_start service hook (runs after boot)

MODDIR="${0%/*}"
export MODDIR
. "$MODDIR/scripts/common.sh"

init_data_dirs

# Trim log if larger than ~128KB
if [ -f "$LOG_FILE" ]; then
  SIZE="$(wc -c < "$LOG_FILE" 2>/dev/null || echo 0)"
  if [ "$SIZE" -gt 131072 ] 2>/dev/null; then
    tail -n 200 "$LOG_FILE" > "$LOG_FILE.tmp" && mv -f "$LOG_FILE.tmp" "$LOG_FILE"
  fi
fi

log_info "Service starting; waiting for sys.boot_completed=1"

# Wait for boot completion (max ~3 minutes)
WAIT=0
while [ "$(getprop sys.boot_completed 2>/dev/null)" != "1" ]; do
  sleep 2
  WAIT=$((WAIT + 2))
  [ "$WAIT" -ge 180 ] && break
done

# Give SystemUI / ActivityManager a moment to settle
sleep 8

ensure_config_keys
load_config

# Clear bootloop and reboot-needed flags once we reach a healthy boot
rm -f "$DATA_DIR/.bootloop_tripped" "$DATA_DIR/.reboot_needed" 2>/dev/null

# Backup original Android settings once before modifying
backup_settings_once

# Apply visual, performance profile, and system tweaks
log_info "Applying startup config (profile=$PROFILE, blur=$BLUR_MASTER/$BLUR_LEVEL, rom=$(detect_rom))"
sh "$MODDIR/scripts/apply_visual.sh"
sh "$MODDIR/scripts/apply_system.sh"
sh "$MODDIR/scripts/apply_profile.sh" "$PROFILE"

# Keep anti-bootloop counter armed briefly in case SystemUI crash-loops
sleep 20
echo "0" > "$BOOT_COUNT_FILE" 2>/dev/null
log_info "Boot confirmed healthy; anti-bootloop counter cleared"

# Update module.prop description with active status
update_module_desc

exit 0
