#!/usr/bin/env bash
# ==============================================================================
# Virtual Keyboard Toggle Script for Wayland / Hyprland (Tokyo Night Styled)
# Uses wvkbd with Tokyo Night palette and toggles via SIGUSR1 / SIGUSR2 / kill
# ==============================================================================

OSK_BIN=$(command -v wvkbd || command -v wvkbd-mobintl || true)
if [ -z "$OSK_BIN" ]; then
  notify-send -u critical "Virtual Keyboard" "wvkbd is not installed."
  exit 1
fi

if pgrep -x "$(basename "$OSK_BIN")" >/dev/null; then
  pkill -x "$(basename "$OSK_BIN")"
else
  # Tokyo Night Palette:
  # Background: #1a1b26 (baseplate)
  # Keys (fg): #24283b (surface)
  # Special keys (fg-sp): #2f3549 (darker accent)
  # Text: #c0caf5 (foreground)
  # Special text: #7aa2f7 (blue accent)
  # Pressed: #7aa2f7 (blue active)
  # Pressed special: #bb9af7 (purple)
  "$OSK_BIN" \
    -l full \
    -H 320 \
    -R 8 \
    --bg 1a1b26 \
    --fg 24283b \
    --fg-sp 2f3549 \
    --text c0caf5 \
    --text-sp 7aa2f7 \
    --press 7aa2f7 \
    --press-sp bb9af7 \
    --text-press 1a1b26 \
    --text-press-sp 1a1b26 \
    --fn "JetBrainsMono Nerd Font 13" &
fi
