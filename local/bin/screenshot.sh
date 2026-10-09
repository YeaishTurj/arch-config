#!/usr/bin/env bash
# ==============================================================================
# Screenshot Script for Hyprland with Tokyo Night notification and clipboard
# Usage: screenshot.sh [region|screen]
# ==============================================================================

MODE="${1:-region}"
SCREENSHOT_DIR="${HOME}/Pictures/Screenshots"
mkdir -p "$SCREENSHOT_DIR"

FILE="${SCREENSHOT_DIR}/$(date +'%Y-%m-%d_%H-%M-%S').png"

if [ "$MODE" = "screen" ]; then
  grim "$FILE" || exit 1
else
  GEOM=$(slurp 2>/dev/null)
  [ -z "$GEOM" ] && exit 0 # User cancelled selection
  grim -g "$GEOM" "$FILE" || exit 1
fi

# Copy image to clipboard
wl-copy < "$FILE"

# Send desktop notification with thumbnail
notify-send \
  -a "Screenshot" \
  -i "$FILE" \
  "Screenshot Saved" \
  "Copied to clipboard and saved to\n<b>${FILE##*/}</b>"
