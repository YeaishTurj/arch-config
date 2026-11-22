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
  [ -n "${TMP_FILE:-}" ] && [ -f "$TMP_FILE" ] && rm -f "$TMP_FILE"
}
trap cleanup EXIT INT TERM

prompt_save() {
  local tmp="$1"
  local dest="$2"
  local label="$3"

  # Always copy immediately to clipboard
  wl-copy --type image/png < "$tmp"

  # Ask user via SwayNC notification action buttons
  local action
  action=$(notify-send \
    -a "Screenshot" \
    -i "$tmp" \
    -t 10000 \
    --action="save=💾 Save" \
    --action="close=❌ Close" \
    "${label} Copied" \
    "Image is in clipboard.\nClick <b>Save</b> to store in Pictures." 2>/dev/null || true)

  if [ "$action" = "save" ]; then
    mv "$tmp" "$dest"
    notify-send \
      -a "Screenshot" \
      -i "$dest" \
      -t 2500 \
      "Screenshot Saved" \
      "Saved to\n<b>${dest##*/}</b>"
  else
    rm -f "$tmp"
  fi
}

if [ "$MODE" = "delay" ]; then
  notify-send -t 1500 -a "Screenshot" "Screenshot Timer" "Capturing in ${DELAY_SEC} seconds..."
  sleep "$DELAY_SEC"
  MODE="region"
fi

if [ "$MODE" = "screen" ]; then
  TMP_FILE=$(mktemp /tmp/screenshot_XXXXXX.png)
  grim "$TMP_FILE" || exit 1
  prompt_save "$TMP_FILE" "$FILE" "Full Screen"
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

# Capture the exact geometry with grim into a temporary file
TMP_FILE=$(mktemp /tmp/screenshot_XXXXXX.png)
grim -g "$GEOM" "$TMP_FILE" || exit 1

prompt_save "$TMP_FILE" "$FILE" "Region Screenshot"
