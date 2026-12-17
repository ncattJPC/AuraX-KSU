#!/system/bin/sh
# AuraX Engine — generate tailored system.prop & Samsung floating_feature.xml overlay

TARGET_MODDIR="${1:-/data/adb/modules/aura_x}"
export MODDIR="$TARGET_MODDIR"
. "$TARGET_MODDIR/scripts/common.sh"

load_config
ROM_TYPE="$(detect_rom)"
SDK="$(get_sdk)"
PROP_FILE="$TARGET_MODDIR/system.prop"

{
  echo "# AuraX Engine — auto-generated system.prop (do not hand-edit; use WebUI or aurax)"
  echo "# ROM=$ROM_TYPE SDK=$SDK BLUR=$BLUR_MASTER/$BLUR_LEVEL LIVE_BLUR=$LIVE_BLUR EXPRESSIVE=$EXPRESSIVE_BLUR RENDERER=$HWUI_RENDERER"
  echo ""

  # --- Blur & SurfaceFlinger (AOSP Live Blur) ---
  if [ "$BLUR_MASTER" = "1" ] && [ "$BLUR_LEVEL" != "off" ]; then
    echo "ro.surface_flinger.supports_background_blur=1"
    echo "persist.sys.sf.disable_blurs=0"
    echo "persist.sysui.disableBlur=false"
    echo "ro.config.avoid_gfx_accel=false"
    echo "ro.custom.blur.enable=true"

    if [ "$LIVE_BLUR" = "1" ]; then
      echo "ro.sf.blurs_are_expensive=0"
      echo "persist.sys.wm.disable_blur=0"
      if [ "$BLUR_LEVEL" = "full" ]; then
        echo "ro.launcher.blur.appLaunch=1"
      else
        echo "ro.launcher.blur.appLaunch=0"
      fi
    else
      echo "ro.sf.blurs_are_expensive=1"
      echo "ro.launcher.blur.appLaunch=0"
    fi
  else
    echo "persist.sys.sf.disable_blurs=1"
    echo "persist.sysui.disableBlur=true"
    echo "ro.custom.blur.enable=false"
  fi

  # --- AOSP Material 3 Expressive Design (Android 15 QPR2 / Android 16+) ---
  if [ "$ROM_TYPE" = "aosp" ] && [ "$SDK" -ge 35 ] 2>/dev/null; then
    echo ""
    echo "# Material 3 Expressive Design"
    if [ "$EXPRESSIVE_BLUR" = "1" ]; then
      echo "is_expressive_design_enabled=true"
      echo "persist.sys.fflag.override.settings_is_expressive_design_enabled=true"
    else
      echo "is_expressive_design_enabled=false"
      echo "persist.sys.fflag.override.settings_is_expressive_design_enabled=false"
    fi
  fi

  # Frame pacing / triple buffering for smoother blur compositing
  if [ "$TRIPLE_BUFFER" = "1" ]; then
    echo "ro.surface_flinger.max_frame_buffer_acquired_buffers=3"
    echo "debug.sf.enable_gl_backpressure=1"
  fi

  # --- MIUI / HyperOS specific blur & Advanced Textures ---
  if [ "$ROM_TYPE" = "miui" ] || [ "$ROM_TYPE" = "hyperos" ]; then
    if [ "$BLUR_MASTER" = "1" ] && [ "$BLUR_LEVEL" != "off" ]; then
      echo ""
      echo "# MIUI / HyperOS Blur"
      echo "persist.sys.background_blur_supported=true"
      echo "persist.sys.background_blur_status_default=true"
      echo "ro.miui.has_blur=1"
      if [ "$LIVE_BLUR" = "1" ]; then
        echo "persist.sys.background_blur_mode=0"
        echo "ro.miui.has_real_blur=1"
        echo "ro.miui.blur.level=2"
        echo "ro.config.miui_activity_blur_enable=true"
      else
        echo "persist.sys.background_blur_mode=1"
        echo "ro.miui.has_real_blur=0"
        echo "ro.miui.blur.level=1"
      fi
      if [ "$ROM_TYPE" = "hyperos" ] || [ "$SDK" -ge 34 ] 2>/dev/null; then
        echo "persist.sys.background_blur_version=2"
        if [ "$MIUI_ADV_TEXTURES" = "1" ]; then
          if [ "$BLUR_LEVEL" = "lite" ]; then
            echo "persist.sys.advanced_visual_release=2"
          else
            echo "persist.sys.advanced_visual_release=3"
          fi
        fi
      fi
    fi
  fi

  # --- HWUI Renderer (opt-in; default auto avoids bootloops on older GPUs) ---
  case "$HWUI_RENDERER" in
    skiagl)
      echo ""
      echo "# Renderer: SkiaGL (user-selected)"
      echo "debug.hwui.renderer=skiagl"
      ;;
    skiavk)
      echo ""
      echo "# Renderer: SkiaVK (user-selected)"
      echo "debug.hwui.renderer=skiavk"
      ;;
  esac
} > "$PROP_FILE"

# --- Samsung One UI floating_feature.xml overlay ---
set_xml_tag() {
  _file="$1"
  _tag="$2"
  _val="$3"
  if grep -q "<${_tag}>" "$_file" 2>/dev/null; then
    sed "s|<${_tag}>[^<]*</${_tag}>|<${_tag}>${_val}</${_tag}>|g" "$_file" > "$_file.tmp" && mv -f "$_file.tmp" "$_file"
  elif grep -q "</SecFloatingFeatureSet>" "$_file" 2>/dev/null; then
    awk -v tag="$_tag" -v val="$_val" '
      /<\/SecFloatingFeatureSet>/ {
        print "    <" tag ">" val "</" tag ">"
      }
      { print }
    ' "$_file" > "$_file.tmp" && mv -f "$_file.tmp" "$_file"
  fi
}

FF_OVERLAY="$TARGET_MODDIR/system/etc/floating_feature.xml"
FF_ORIG="$BACKUP_DIR/floating_feature.xml.orig"

if [ "$ROM_TYPE" = "oneui" ]; then
  # Ensure we have an untouched source copy
  if [ ! -f "$FF_ORIG" ] && [ -f "/system/etc/floating_feature.xml" ]; then
    cp -f "/system/etc/floating_feature.xml" "$FF_ORIG"
  fi

  NEED_FF=0
  if [ "$BLUR_MASTER" = "1" ] && [ "$BLUR_LEVEL" != "off" ] && [ "$ONEUI_LIVE_BLUR" = "1" ]; then
    NEED_FF=1
  fi
  if [ "$ONEUI_HIGHEND_ANIM" = "1" ]; then
    NEED_FF=1
  fi

  if [ "$NEED_FF" = "1" ] && [ -f "$FF_ORIG" ]; then
    mkdir -p "$TARGET_MODDIR/system/etc"
    cp -f "$FF_ORIG" "$FF_OVERLAY"

    if [ "$BLUR_MASTER" = "1" ] && [ "$BLUR_LEVEL" != "off" ] && [ "$ONEUI_LIVE_BLUR" = "1" ]; then
      if [ "$LIVE_BLUR" = "1" ] && [ "$BLUR_LEVEL" != "lite" ]; then
        set_xml_tag "$FF_OVERLAY" "SEC_FLOATING_FEATURE_GRAPHICS_SUPPORT_3D_SURFACE_TRANSITION_FLAG" "TRUE"
        set_xml_tag "$FF_OVERLAY" "SEC_FLOATING_FEATURE_GRAPHICS_SUPPORT_PARTIAL_BLUR" "TRUE"
        set_xml_tag "$FF_OVERLAY" "SEC_FLOATING_FEATURE_GRAPHICS_SUPPORT_CAPTURED_BLUR" "TRUE"
        set_xml_tag "$FF_OVERLAY" "SEC_FLOATING_FEATURE_GRAPHICS_SUPPORT_REALTIME_BLUR" "TRUE"
        if grep -q "SEC_FLOATING_FEATURE_GRAPHICS_SUPPORT_CAPTURED_BLUR_ONLY" "$FF_OVERLAY" 2>/dev/null; then
          set_xml_tag "$FF_OVERLAY" "SEC_FLOATING_FEATURE_GRAPHICS_SUPPORT_CAPTURED_BLUR_ONLY" "FALSE"
        fi
      else
        # Static / captured blur fallback (lighter on GPU)
        set_xml_tag "$FF_OVERLAY" "SEC_FLOATING_FEATURE_GRAPHICS_SUPPORT_3D_SURFACE_TRANSITION_FLAG" "FALSE"
        set_xml_tag "$FF_OVERLAY" "SEC_FLOATING_FEATURE_GRAPHICS_SUPPORT_PARTIAL_BLUR" "FALSE"
        set_xml_tag "$FF_OVERLAY" "SEC_FLOATING_FEATURE_GRAPHICS_SUPPORT_CAPTURED_BLUR" "TRUE"
        if grep -q "SEC_FLOATING_FEATURE_GRAPHICS_SUPPORT_REALTIME_BLUR" "$FF_OVERLAY" 2>/dev/null; then
          set_xml_tag "$FF_OVERLAY" "SEC_FLOATING_FEATURE_GRAPHICS_SUPPORT_REALTIME_BLUR" "FALSE"
        fi
      fi
    fi

    if [ "$ONEUI_HIGHEND_ANIM" = "1" ]; then
      set_xml_tag "$FF_OVERLAY" "SEC_FLOATING_FEATURE_LAUNCHER_CONFIG_ANIMATION_TYPE" "HighEnd"
    fi

    chmod 0644 "$FF_OVERLAY" 2>/dev/null
    rm -f "$FF_OVERLAY.bak" 2>/dev/null
    log_info "Patched One UI floating_feature.xml overlay (blur=$BLUR_LEVEL, highend_anim=$ONEUI_HIGHEND_ANIM)"
  else
    rm -f "$FF_OVERLAY" "$FF_OVERLAY.bak" 2>/dev/null
  fi
fi

log_info "Rebuilt system.prop (rom=$ROM_TYPE, blur=$BLUR_MASTER/$BLUR_LEVEL, renderer=$HWUI_RENDERER)"
