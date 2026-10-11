#!/usr/bin/env bash
# ==============================================================================
# Screenshot Script for Hyprland with Satty / Grim / Slurp
# Usage: screenshot.sh [satty|region|screen|delay [seconds]]
# ==============================================================================

set -eo pipefail

MODE="${1:-satty}"
DELAY_SEC="${2:-3}"

SCREENSHOT_DIR="${HOME}/Pictures/Screenshots"
mkdir -p "$SCREENSHOT_DIR"

FILE="${SCREENSHOT_DIR}/$(date +'%Y-%m-%d_%H-%M-%S').png"

cleanup() {
  [ -n "${TMP_FULL:-}" ] && [ -f "$TMP_FULL" ] && rm -f "$TMP_FULL"
}
trap cleanup EXIT

if [ "$MODE" = "delay" ]; then
  notify-send -t 1500 -a "Screenshot" "Screenshot Timer" "Capturing in ${DELAY_SEC} seconds..."
  sleep "$DELAY_SEC"
  MODE="satty"
fi

if [ "$MODE" = "screen" ]; then
  grim "$FILE" || exit 1
  wl-copy < "$FILE"
  notify-send -a "Screenshot" -i "$FILE" "Screenshot Saved" "Full screen copied to clipboard and saved to\n<b>${FILE##*/}</b>"
  exit 0
fi

# If Satty is installed, use Satty for seamless instant snapshot + post-crop/annotation.
# This completely eliminates dropdown/context-menu auto-dismiss issues because grim captures
# the frame before any GUI takes focus!
if command -v satty >/dev/null 2>&1 && [ "$MODE" = "satty" ]; then
  # Grab screen with compression level 0 (instant <50ms capture) into satty
  grim -l 0 -t png - | satty \
    --filename - \
    --fullscreen \
    --initial-tool crop \
    --early-exit \
    --copy-command wl-copy \
    --output-filename "$FILE" || exit 0
  exit 0
fi

# Fallback: Grim + Slurp region selection
TMP_FULL=$(mktemp /tmp/screenshot_full_XXXXXX.png)
grim "$TMP_FULL" || exit 1

GEOM=$(slurp -b "#1a1b26cc" -c "#7aa2f7" -s "#7aa2f722" -w 2 2>/dev/null || true)
if [ -z "$GEOM" ]; then
  exit 0
fi

X=$(echo "$GEOM" | cut -d' ' -f1 | cut -d',' -f1)
Y=$(echo "$GEOM" | cut -d' ' -f1 | cut -d',' -f2)
W=$(echo "$GEOM" | cut -d' ' -f2 | cut -d'x' -f1)
H=$(echo "$GEOM" | cut -d' ' -f2 | cut -d'x' -f2)

magick "$TMP_FULL" -crop "${W}x${H}+${X}+${Y}" +repage "$FILE" || exit 1

wl-copy < "$FILE"
notify-send \
  -a "Screenshot" \
  -i "$FILE" \
  "Screenshot Saved" \
  "Copied to clipboard and saved to\n<b>${FILE##*/}</b>"
