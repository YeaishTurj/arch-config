#!/usr/bin/env bash
# ==============================================================================
# Audio Sink Switcher using Fuzzel & wpctl
# Allows quick switching between Speakers, Bluetooth headsets, HDMI, etc.
# ==============================================================================

# Extract sinks list from wpctl status
SINKS_RAW=$(wpctl status | awk '/Sinks:/ {flag=1; next} /Sources:/ {flag=0} flag {print}' | grep -E '[0-9]+\.')

if [ -z "$SINKS_RAW" ]; then
  notify-send -a "Audio Switcher" "No audio sinks found"
  exit 1
fi

# Format options for Fuzzel:
# Clean leading symbols, keep '*' to indicate current default
FORMATTED_LIST=$(echo "$SINKS_RAW" | sed 's/^[│ ]*//')

SELECTED=$(echo "$FORMATTED_LIST" | fuzzel --dmenu --prompt "Audio Output > " --lines 6 --width 45)

[ -z "$SELECTED" ] && exit 0

# Extract Sink ID
SINK_ID=$(echo "$SELECTED" | grep -oE '[0-9]+' | head -n1)

if [ -n "$SINK_ID" ]; then
  wpctl set-default "$SINK_ID"
  
  # Clean name for notification
  DEVICE_NAME=$(echo "$SELECTED" | sed -E 's/^\*?[0-9]+\.\s*//; s/\[vol:.*\]//' | xargs)
  
  notify-send -a "Audio Switcher" \
    -i "audio-headphones" \
    "Audio Output Changed" \
    "Default sink set to: <b>${DEVICE_NAME}</b>"
fi
