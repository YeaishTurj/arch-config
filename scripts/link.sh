#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

echo "==> Linking dotfiles..."

mkdir -p "$HOME/.config"
mkdir -p "$HOME/.local/share"
mkdir -p "$HOME/.local/bin"

link_item() {
    local source="$1"
    local target="$2"

    # Nothing exists -> simply link
    if [ ! -e "$target" ] && [ ! -L "$target" ]; then
        ln -s "$source" "$target"
        echo "✓ Linked $target"
        return
    fi

    # Already the correct symlink
    if [ -L "$target" ] && [ "$(readlink -f "$target")" = "$(readlink -f "$source")" ]; then
        echo "✓ Already linked: $target"
        return
    fi

    echo
    echo "--------------------------------------------------"
    echo "Existing configuration found:"
    echo "  $target"
    echo
    echo "Choose an action:"
    echo "  1) Backup and replace (recommended)"
    echo "  2) Keep existing and install as ${target}.new"
    echo "  3) Overwrite existing"
    echo "  4) Skip"
    echo "  5) Abort"
    echo

    while true; do
        read -rp "Enter choice [1-5]: " choice

        case "$choice" in
            1)
                backup="${target}.backup.$(date +%Y%m%d-%H%M%S)"
                mv "$target" "$backup"
                echo "Backed up to:"
                echo "  $backup"
                ln -s "$source" "$target"
                echo "✓ Linked $target"
                break
                ;;

            2)
                new_target="${target}.new"

                if [ -e "$new_target" ] || [ -L "$new_target" ]; then
                    new_target="${new_target}.$(date +%Y%m%d-%H%M%S)"
                fi

                ln -s "$source" "$new_target"
                echo "✓ Installed as:"
                echo "  $new_target"
                break
                ;;

            3)
                echo
                echo "WARNING!"
                echo "This will permanently delete:"
                echo "  $target"
                read -rp 'Type "YES" to continue: ' confirm

                if [ "$confirm" = "YES" ]; then
                    rm -rf "$target"
                    ln -s "$source" "$target"
                    echo "✓ Linked $target"
                else
                    echo "Cancelled."
                fi
                break
                ;;

            4)
                echo "Skipped $target"
                break
                ;;

            5)
                echo "Installation aborted."
                exit 1
                ;;

            *)
                echo "Invalid choice. Please enter 1-5."
                ;;
        esac
    done
}

# -----------------------------
# ~/.config
# -----------------------------
link_item "$ROOT_DIR/dotfiles/hypr"          "$HOME/.config/hypr"
link_item "$ROOT_DIR/dotfiles/kitty"         "$HOME/.config/kitty"
link_item "$ROOT_DIR/dotfiles/waybar"        "$HOME/.config/waybar"
link_item "$ROOT_DIR/dotfiles/fuzzel"        "$HOME/.config/fuzzel"
link_item "$ROOT_DIR/dotfiles/mpv"           "$HOME/.config/mpv"
link_item "$ROOT_DIR/dotfiles/swaync"        "$HOME/.config/swaync"
link_item "$ROOT_DIR/dotfiles/wlogout"       "$HOME/.config/wlogout"
link_item "$ROOT_DIR/dotfiles/zathura"       "$HOME/.config/zathura"
link_item "$ROOT_DIR/dotfiles/fastfetch"     "$HOME/.config/fastfetch"
link_item "$ROOT_DIR/dotfiles/pcmanfm"       "$HOME/.config/pcmanfm"
link_item "$ROOT_DIR/dotfiles/yt-dlp"        "$HOME/.config/yt-dlp"
link_item "$ROOT_DIR/dotfiles/satty"         "$HOME/.config/satty"
link_item "$ROOT_DIR/dotfiles/mimeapps.list" "$HOME/.config/mimeapps.list"
link_item "$ROOT_DIR/dotfiles/user-dirs.dirs" "$HOME/.config/user-dirs.dirs"
link_item "$ROOT_DIR/dotfiles/gtk-3.0"       "$HOME/.config/gtk-3.0"

mkdir -p "$HOME/.config/gtk-4.0"
link_item "$ROOT_DIR/dotfiles/gtk-4.0/settings.ini"          "$HOME/.config/gtk-4.0/settings.ini"
link_item "$ROOT_DIR/dotfiles/gtk-4.0/libadwaita.css"        "$HOME/.config/gtk-4.0/libadwaita.css"
link_item "$ROOT_DIR/dotfiles/gtk-4.0/libadwaita-tweaks.css" "$HOME/.config/gtk-4.0/libadwaita-tweaks.css"
if [ -d "/usr/share/themes/adw-gtk3-dark/gtk-4.0" ]; then
    ln -sfn "/usr/share/themes/adw-gtk3-dark/gtk-4.0/assets"       "$HOME/.config/gtk-4.0/assets"
    ln -sfn "/usr/share/themes/adw-gtk3-dark/gtk-4.0/gtk.css"      "$HOME/.config/gtk-4.0/gtk.css"
    ln -sfn "/usr/share/themes/adw-gtk3-dark/gtk-4.0/gtk-dark.css" "$HOME/.config/gtk-4.0/gtk-dark.css"
fi

# -----------------------------
# ~/.config/environment.d
# -----------------------------
mkdir -p "$HOME/.config/environment.d"
link_item "$ROOT_DIR/dotfiles/ibus/ibus.conf" "$HOME/.config/environment.d/ibus.conf"

# -----------------------------
# Shell (~/.bashrc)
# -----------------------------
if [ -f "$ROOT_DIR/dotfiles/bash/.bashrc" ]; then
    link_item "$ROOT_DIR/dotfiles/bash/.bashrc" "$HOME/.bashrc"
fi

# -----------------------------
# ~/.local/bin
# -----------------------------
link_item "$ROOT_DIR/local/bin/hibernate.sh"           "$HOME/.local/bin/hibernate.sh"
link_item "$ROOT_DIR/local/bin/suspend.sh"             "$HOME/.local/bin/suspend.sh"
link_item "$ROOT_DIR/local/bin/waybar"                 "$HOME/.local/bin/waybar"
link_item "$ROOT_DIR/local/bin/volume-control.sh"      "$HOME/.local/bin/volume-control.sh"
link_item "$ROOT_DIR/local/bin/brightness-control.sh"  "$HOME/.local/bin/brightness-control.sh"
link_item "$ROOT_DIR/local/bin/clipboard-menu.sh"       "$HOME/.local/bin/clipboard-menu.sh"
link_item "$ROOT_DIR/local/bin/audio-switcher.sh"       "$HOME/.local/bin/audio-switcher.sh"
link_item "$ROOT_DIR/local/bin/screenshot.sh"           "$HOME/.local/bin/screenshot.sh"
link_item "$ROOT_DIR/local/bin/toggle-nightlight.sh"    "$HOME/.local/bin/toggle-nightlight.sh"
link_item "$ROOT_DIR/local/bin/toggle-osk.sh"           "$HOME/.local/bin/toggle-osk.sh"
link_item "$ROOT_DIR/local/bin/emoji-picker.sh"          "$HOME/.local/bin/emoji-picker.sh"
link_item "$ROOT_DIR/local/bin/wifi-menu.sh"              "$HOME/.local/bin/wifi-menu.sh"
link_item "$ROOT_DIR/local/bin/install-dynamic-cursors.sh" "$HOME/.local/bin/install-dynamic-cursors.sh"
if [ -f "$ROOT_DIR/resume_session.sh" ]; then
    link_item "$ROOT_DIR/resume_session.sh" "$HOME/.local/bin/resume-arch-config-chat"
fi

# -----------------------------
# Companion Apps (WhatsApp Lite & Messenger Lite)
# -----------------------------
mkdir -p "$HOME/repos"
if [ ! -d "$HOME/repos/whatsapp-lite" ]; then
    echo "==> Cloning whatsapp-lite..."
    git clone https://github.com/YeaishTurj/whatsapp-lite.git "$HOME/repos/whatsapp-lite" 2>/dev/null || true
fi
if [ -f "$HOME/repos/whatsapp-lite/install.sh" ]; then
    bash "$HOME/repos/whatsapp-lite/install.sh" 2>/dev/null || true
elif [ -f "$HOME/repos/whatsapp-lite/src/whatsapp-lite.py" ]; then
    link_item "$HOME/repos/whatsapp-lite/src/whatsapp-lite.py" "$HOME/.local/bin/whatsapp-lite"
fi

if [ ! -d "$HOME/repos/messenger-lite" ]; then
    echo "==> Cloning messenger-lite..."
    git clone https://github.com/YeaishTurj/messenger-lite.git "$HOME/repos/messenger-lite" 2>/dev/null || true
fi
if [ -f "$HOME/repos/messenger-lite/install.sh" ]; then
    bash "$HOME/repos/messenger-lite/install.sh" 2>/dev/null || true
elif [ -f "$HOME/repos/messenger-lite/src/messenger-lite.py" ]; then
    link_item "$HOME/repos/messenger-lite/src/messenger-lite.py" "$HOME/.local/bin/messenger-lite"
fi

# -----------------------------
# ~/.local/lib (IPC bridge & Hyprland plugins)
# -----------------------------
if [ -f "$ROOT_DIR/local/lib/waybar-hyprland-ipc.c" ]; then
    echo "==> Building Waybar Hyprland IPC bridge..."
    gcc -shared -fPIC -O2 "$ROOT_DIR/local/lib/waybar-hyprland-ipc.c" \
        -o "$ROOT_DIR/local/lib/libwaybar-hyprland-ipc.so" -ldl 2>/dev/null || true
    mkdir -p "$HOME/.local/lib"
    link_item "$ROOT_DIR/local/lib/libwaybar-hyprland-ipc.so" "$HOME/.local/lib/libwaybar-hyprland-ipc.so"
fi

# Build Hyprland dynamic-cursors plugin if missing
if [ ! -f "$HOME/.local/lib/hyprland/dynamic-cursors.so" ]; then
    echo "==> Building Hyprland dynamic-cursors plugin..."
    bash "$ROOT_DIR/local/bin/install-dynamic-cursors.sh" 2>/dev/null || true
fi

chmod +x "$ROOT_DIR"/local/bin/* 2>/dev/null || true

# -----------------------------
# ~/.local/share
# -----------------------------
link_item "$ROOT_DIR/local/share/power-menu" "$HOME/.local/share/power-menu"
link_item "$ROOT_DIR/local/share/wifi-menu"  "$HOME/.local/share/wifi-menu"

chmod +x "$ROOT_DIR"/local/share/power-menu/*.sh "$ROOT_DIR"/local/share/wifi-menu/*.sh 2>/dev/null || true

# -----------------------------
# ~/Pictures/Wallpapers
# -----------------------------
mkdir -p "$HOME/Pictures/Wallpapers"
if [ ! -f "$HOME/Pictures/Wallpapers/wallpaper.png" ] && [ -f "$ROOT_DIR/dotfiles/wallpapers/wallpaper.png" ]; then
    cp "$ROOT_DIR/dotfiles/wallpapers/wallpaper.png" "$HOME/Pictures/Wallpapers/wallpaper.png"
    echo "✓ Default wallpaper deployed to $HOME/Pictures/Wallpapers/wallpaper.png"
fi

echo
echo "======================================"
echo "✓ All requested links have been processed."
echo "======================================"
