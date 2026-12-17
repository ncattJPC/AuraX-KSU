#!/system/bin/sh
# AuraX Engine — KernelSU / APatch / Magisk Action button
# Cycles performance profile: balanced -> performance -> gaming -> powersave -> balanced

MODDIR="${0%/*}"
export MODDIR
. "$MODDIR/scripts/common.sh"

ensure_config_keys
load_config

case "$PROFILE" in
  balanced)    NEXT="performance" ;;
  performance) NEXT="gaming" ;;
  gaming)      NEXT="powersave" ;;
  powersave)   NEXT="balanced" ;;
  *)           NEXT="balanced" ;;
esac

echo "AuraX Engine: switching profile $PROFILE -> $NEXT"
sh "$MODDIR/scripts/cli.sh" profile "$NEXT"
echo "Done! Current profile: $NEXT"
echo "Tip: Open WebUI in KernelSU Manager for full controls."
