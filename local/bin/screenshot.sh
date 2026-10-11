#!/usr/bin/env bash
# ==============================================================================
# Screenshot Script for Hyprland with Tokyo Night notification and clipboard
# Usage: screenshot.sh [region|screen|delay [seconds]]
# ==============================================================================

set -eo pipefail

MODE="${1:-region}"
DELAY_SEC="${2:-3}"

SCREENSHOT_DIR="${HOME}/Pictures/Screenshots"
mkdir -p "$SCREENSHOT_DIR"

FILE="${SCREENSHOT_DIR}/$(date +'%Y-%m-%d_%H-%M-%S').png"

cleanup() {
  [ -n "${TMP_FULL:-}" ] && [ -f "$TMP_FULL" ] && rm -f "$TMP_FULL"
}
trap cleanup EXIT

if [ "$MODE" = "delay" ]; then
  # Give user time to open dropdowns/menus
  notify-send -t 1500 -a "Screenshot" "Screenshot Timer" "Capturing in ${DELAY_SEC} seconds..."
  sleep "$DELAY_SEC"
  MODE="region"
fi

if [ "$MODE" = "screen" ]; then
  grim "$FILE" || exit 1
else
  # Instant Full-Screen Freeze & Crop:
  # Capture the full display into a temporary buffer FIRST (at t=0) before launching
  # slurp, ensuring any active dropdown menus, context menus, or tooltips are preserved!
  TMP_FULL=$(mktemp /tmp/screenshot_full_XXXXXX.png)
  grim "$TMP_FULL" || exit 1

  # Interactive region selection with Tokyo Night theme
  # #7aa2f7 (border/accent), #1a1b26 (background overlay)
  GEOM=$(slurp -b "#1a1b26cc" -c "#7aa2f7" -s "#7aa2f722" -w 2 2>/dev/null || true)

  if [ -z "$GEOM" ]; then
    # User cancelled selection (ESC or right click)
    exit 0
  fi

  # Parse geometry format: X,Y WxH
  X=$(echo "$GEOM" | cut -d' ' -f1 | cut -d',' -f1)
  Y=$(echo "$GEOM" | cut -d' ' -f1 | cut -d',' -f2)
  W=$(echo "$GEOM" | cut -d' ' -f2 | cut -d'x' -f1)
  H=$(echo "$GEOM" | cut -d' ' -f2 | cut -d'x' -f2)

  # Crop region from the pre-captured snapshot
  magick "$TMP_FULL" -crop "${W}x${H}+${X}+${Y}" +repage "$FILE" || exit 1
fi

# Copy image to clipboard
wl-copy < "$FILE"

# Send desktop notification with thumbnail
notify-send \
  -a "Screenshot" \
  -i "$FILE" \
  "Screenshot Saved" \
  "Copied to clipboard and saved to\n<b>${FILE##*/}</b>"
