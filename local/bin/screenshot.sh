#!/usr/bin/env bash
# ==============================================================================
# Screenshot Script for Hyprland with Instant Freeze & Region Selection
# ==============================================================================

set -eo pipefail

MODE="${1:-region}"
DELAY_SEC="${2:-3}"

SCREENSHOT_DIR="${HOME}/Pictures/Screenshots"
mkdir -p "$SCREENSHOT_DIR"

FILE="${SCREENSHOT_DIR}/$(date +'%Y-%m-%d_%H-%M-%S').png"

cleanup() {
  # Always ensure freeze process is killed if script exits or is cancelled
  if [ -n "${FREEZE_PID:-}" ]; then
    kill "$FREEZE_PID" 2>/dev/null || true
  fi
  # Safety cleanup for any rogue freeze process
  pidof -q hyprpicker && pkill hyprpicker 2>/dev/null || true
  [ -n "${TMP_FULL:-}" ] && [ -f "$TMP_FULL" ] && rm -f "$TMP_FULL"
}
trap cleanup EXIT INT TERM

if [ "$MODE" = "delay" ]; then
  notify-send -t 1500 -a "Screenshot" "Screenshot Timer" "Capturing in ${DELAY_SEC} seconds..."
  sleep "$DELAY_SEC"
  MODE="region"
fi

if [ "$MODE" = "screen" ]; then
  grim "$FILE" || exit 1
  wl-copy < "$FILE"
  notify-send -a "Screenshot" -i "$FILE" "Screenshot Saved" "Full screen copied to clipboard and saved to\n<b>${FILE##*/}</b>"
  exit 0
fi

# ==============================================================================
# Instant Region Capture:
# If hyprpicker is available, we freeze the screen in 0.01s so dropdown menus,
# tooltips, and hover states remain 100% frozen on screen while slurp runs!
# ==============================================================================
if command -v hyprpicker >/dev/null 2>&1; then
  # Freeze all monitors instantly without zoom overlay
  hyprpicker -r -z &
  FREEZE_PID=$!
  sleep 0.05
fi

# Slurp region selection with Tokyo Night styling
GEOM=$(slurp -b "#1a1b26cc" -c "#7aa2f7" -s "#7aa2f722" -w 2 2>/dev/null || true)

# Unfreeze immediately right after user finishes selection or cancels
if [ -n "${FREEZE_PID:-}" ]; then
  kill "$FREEZE_PID" 2>/dev/null || true
  unset FREEZE_PID
fi
pidof -q hyprpicker && pkill hyprpicker 2>/dev/null || true

# User pressed ESC or clicked away to cancel
if [ -z "$GEOM" ]; then
  exit 0
fi

# Capture the exact geometry with grim
grim -g "$GEOM" "$FILE" || exit 1

# Copy to clipboard
wl-copy < "$FILE"

# Send desktop notification
notify-send \
  -a "Screenshot" \
  -i "$FILE" \
  "Screenshot Saved" \
  "Copied to clipboard and saved to\n<b>${FILE##*/}</b>"
