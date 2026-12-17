#!/system/bin/sh
# AuraX Engine — KernelSU / APatch / Magisk installer script

ui_print ""
ui_print "  =========================================="
ui_print "     AuraX Engine v1.0.0  [Blur + Perf]"
ui_print "  =========================================="
ui_print ""

# Ensure permissions first
set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm_recursive "$MODPATH/scripts" 0 0 0755 0755
set_perm_recursive "$MODPATH/system/bin" 0 0 0755 0755
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/action.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755

export MODDIR="$MODPATH"
. "$MODPATH/scripts/common.sh"

init_data_dirs

# Detect environment
ROM_TYPE="$(detect_rom)"
SOC_TYPE="$(detect_soc)"
GPU_TYPE="$(detect_gpu)"
SDK="$(get_sdk)"
MODEL="$(getprop ro.product.model)"
[ -z "$MODEL" ] && MODEL="$(getprop ro.product.vendor.model)"
[ -z "$MODEL" ] && MODEL="Unknown"

ui_print "- Device   : $MODEL (SDK $SDK)"
ui_print "- ROM      : $ROM_TYPE"
ui_print "- SoC/GPU  : $SOC_TYPE / $GPU_TYPE"

if [ "$SDK" -lt 29 ] 2>/dev/null; then
  ui_print "! Warning: Android SDK $SDK is older than Android 10."
  ui_print "! Full background blur requires Android 12+ (SDK 31+)."
elif [ "$SDK" -lt 31 ] 2>/dev/null; then
  ui_print "! Note: Android 10/11 detected. Window blur is partial;"
  ui_print "! One UI / MIUI & performance tweaks will still work."
fi

# Initialize config if upgrading/fresh
if [ ! -f "$CONFIG_FILE" ]; then
  write_default_config
  ui_print "- Config   : Created balanced default config"
else
  ensure_config_keys
  ui_print "- Config   : Preserved existing config"
fi

# Reset bootloop counter on fresh install
echo "0" > "$BOOT_COUNT_FILE"
rm -f "$DATA_DIR/.bootloop_tripped"

# Backup original Samsung floating_feature.xml if present
if [ "$ROM_TYPE" = "oneui" ] && [ -f "/system/etc/floating_feature.xml" ]; then
  if [ ! -f "$BACKUP_DIR/floating_feature.xml.orig" ]; then
    cp -f "/system/etc/floating_feature.xml" "$BACKUP_DIR/floating_feature.xml.orig"
    ui_print "- One UI   : Backed up original floating_feature.xml"
  fi
fi

# Generate tailored system.prop and One UI floating_feature.xml overlay
ui_print "- Building : Tailored blur & graphics configuration..."
sh "$MODPATH/scripts/build_props.sh" "$MODPATH"
if [ -f "$MODPATH/system/etc/floating_feature.xml" ]; then
  set_perm "$MODPATH/system/etc/floating_feature.xml" 0 0 0644
  ui_print "- One UI   : Live blur & graphics overlay ready"
fi

ui_print ""
ui_print "- Done! Open WebUI in KernelSU Manager after reboot,"
ui_print "  tap Action to cycle profiles, or run: su -c aurax"
ui_print "- Anti-bootloop guard: enabled (auto-disable after 3 fails)"
ui_print ""
