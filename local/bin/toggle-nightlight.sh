#!/usr/bin/env bash
# ==============================================================================
# Night Light / Blue Light Filter Toggle Script using hyprsunset
# Usage: toggle-nightlight.sh [status|toggle|on|off]
# ==============================================================================

TEMP="4500"

is_active() {
  pgrep -x hyprsunset >/dev/null
}

case "${1:-toggle}" in
  status)
    if is_active; then
      echo '{"text":"󰃞","alt":"active","tooltip":"Night Light: Active ('"$TEMP"'K)\nClick to disable","class":"active"}'
    else
      echo '{"text":"󰃠","alt":"inactive","tooltip":"Night Light: Inactive\nClick to enable","class":"inactive"}'
    fi
    ;;
  on)
    if ! is_active; then
      hyprsunset --temperature "$TEMP" &
      notify-send -a "Night Light" -i "display" "Night Light Enabled" "Color temperature set to ${TEMP}K"
    fi
    pkill -RTMIN+8 waybar 2>/dev/null
    ;;
  off)
    if is_active; then
      pkill -x hyprsunset
      notify-send -a "Night Light" -i "display" "Night Light Disabled" "Color temperature restored to normal"
    fi
    pkill -RTMIN+8 waybar 2>/dev/null
    ;;
  toggle)
    if is_active; then
      pkill -x hyprsunset
      notify-send -a "Night Light" -i "display" "Night Light Disabled" "Color temperature restored to normal"
    else
      hyprsunset --temperature "$TEMP" &
      notify-send -a "Night Light" -i "display" "Night Light Enabled" "Color temperature set to ${TEMP}K"
    fi
    pkill -RTMIN+8 waybar 2>/dev/null
    ;;
esac
