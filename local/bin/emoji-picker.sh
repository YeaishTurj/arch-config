#!/usr/bin/env bash
# ==============================================================================
# Emoji Picker for Hyprland using bemoji, Fuzzel & wtype
# Fully compatible with browsers (Brave, Chrome, Firefox), terminals, and GUI apps
# ==============================================================================

# Custom Fuzzel command with Tokyo Night styling and clear prompt
export BEMOJI_PICKER_CMD="fuzzel --dmenu --prompt '😀 Emoji: ' --placeholder 'Search emoji...' --width 45 --lines 12"

if ! command -v bemoji >/dev/null 2>&1; then
    notify-send -a "Emoji Picker" "bemoji is not installed" "Install it via: yay -S bemoji"
    exit 1
fi

# Detect currently focused window class before Fuzzel takes focus
target_class=$(hyprctl activewindow -j 2>/dev/null | jq -r '.class // empty')

# Pick emoji (-e outputs selected emoji to stdout)
emoji=$(bemoji -e)

# Exit if user cancelled selection
[ -z "$emoji" ] && exit 0

# Always copy to clipboard & primary selection for 100% paste reliability
printf "%s" "$emoji" | wl-copy
printf "%s" "$emoji" | wl-copy --primary

# Allow Fuzzel layer-shell to unmap and target window to smoothly regain Wayland focus
sleep 0.15

# Type or paste into the target window
case "$target_class" in
    kitty|Alacritty|foot|wezterm|ghostty)
        # Terminals handle direct UTF-8 virtual typing reliably
        wtype "$emoji" 2>/dev/null || wtype -M ctrl -M shift -k v -m shift -m ctrl
        ;;
    *)
        # Browsers (Brave, Chrome, Firefox) and GUI apps:
        # Chromium/Brave drops raw Wayland virtual-keyboard unicode keymaps,
        # but standard Ctrl+V paste is 100% reliable across all text fields.
        wtype -M ctrl -k v -m ctrl
        ;;
esac
