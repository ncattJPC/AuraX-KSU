#!/system/bin/sh
# AuraX Engine — post-fs-data hook (anti-bootloop guard, must stay fast!)

MODDIR="${0%/*}"
DATA_DIR="/data/adb/aura_x"
BOOT_COUNT_FILE="$DATA_DIR/.boot_count"
LOG_FILE="$DATA_DIR/aura_x.log"

mkdir -p "$DATA_DIR" 2>/dev/null

# If user disabled module, bail out
[ -f "$MODDIR/disable" ] && exit 0

COUNT=0
if [ -f "$BOOT_COUNT_FILE" ]; then
  COUNT="$(cat "$BOOT_COUNT_FILE" 2>/dev/null)"
fi
case "$COUNT" in
  ''|*[!0-9]*) COUNT=0 ;;
esac

COUNT=$((COUNT + 1))
echo "$COUNT" > "$BOOT_COUNT_FILE" 2>/dev/null

if [ "$COUNT" -ge 3 ]; then
  # Bootloop detected: disarm immediately so the device boots cleanly
  touch "$MODDIR/disable" 2>/dev/null
  touch "$DATA_DIR/.bootloop_tripped" 2>/dev/null
  rm -f "$MODDIR/system.prop" 2>/dev/null
  if [ -f "$MODDIR/system/etc/floating_feature.xml" ]; then
    mv -f "$MODDIR/system/etc/floating_feature.xml" "$MODDIR/system/etc/floating_feature.xml.bak" 2>/dev/null
  fi
  echo "0" > "$BOOT_COUNT_FILE" 2>/dev/null
  echo "[post-fs-data] Anti-bootloop triggered after $COUNT incomplete boots. Module disabled." >> "$LOG_FILE" 2>/dev/null
  exit 0
fi

# Restore system.prop if it was previously removed and user re-enabled the module
if [ ! -f "$MODDIR/system.prop" ] && [ -x "$MODDIR/scripts/build_props.sh" ]; then
  sh "$MODDIR/scripts/build_props.sh" "$MODDIR" >/dev/null 2>&1
fi

exit 0
