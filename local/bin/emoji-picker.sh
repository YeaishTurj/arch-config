#!/usr/bin/env bash
# ==============================================================================
# Emoji Picker for Hyprland using bemoji, Fuzzel & wtype
# Usage: emoji-picker.sh
# ==============================================================================

# Custom Fuzzel command with Tokyo Night styling and clear prompt
export BEMOJI_PICKER_CMD="fuzzel --dmenu --prompt '😀 Emoji: ' --placeholder 'Search emoji...' --width 45 --lines 12"

# Prefer wtype on Wayland to type directly into active focused window
if command -v bemoji >/dev/null 2>&1; then
  # -t types directly into the focused window, while also saving to clipboard and recent history
  bemoji -t
else
  notify-send -a "Emoji Picker" "bemoji is not installed" "Install it via: yay -S bemoji"
  exit 1
fi
