#!/bin/bash

set -e

echo "==> Enabling system services..."

SCRIPT_DIR="${SCRIPT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"

# System services
sudo systemctl enable NetworkManager.service
sudo systemctl enable bluetooth.service
sudo systemctl enable sddm.service
sudo systemctl enable earlyoom.service 2>/dev/null || true

# Deploy sysctl optimizations for zram
if [ -d "$SCRIPT_DIR/../dotfiles/sysctl" ]; then
    echo "==> Deploying sysctl zram optimizations..."
    sudo mkdir -p /etc/sysctl.d
    sudo cp -r "$SCRIPT_DIR/../dotfiles/sysctl/"* /etc/sysctl.d/
    sudo sysctl --system >/dev/null 2>&1 || true
fi

# Deploy earlyoom configuration
if [ -f "$SCRIPT_DIR/../dotfiles/earlyoom/earlyoom" ]; then
    echo "==> Deploying earlyoom configuration..."
    sudo mkdir -p /etc/default
    sudo cp "$SCRIPT_DIR/../dotfiles/earlyoom/earlyoom" /etc/default/earlyoom
fi

# Deploy SDDM configuration and theme
if [ -d "$SCRIPT_DIR/../dotfiles/sddm/sddm.conf.d" ]; then
    echo "==> Deploying SDDM configuration..."
    sudo mkdir -p /etc/sddm.conf.d
    sudo cp -r "$SCRIPT_DIR/../dotfiles/sddm/sddm.conf.d/"* /etc/sddm.conf.d/
fi

if [ -d "$SCRIPT_DIR/../dotfiles/sddm/sugar-candy-theme" ]; then
    echo "==> Deploying SDDM Sugar-Candy avatar theme..."
    sudo mkdir -p /usr/share/sddm/themes/sugar-candy
    sudo cp -r "$SCRIPT_DIR/../dotfiles/sddm/sugar-candy-theme/"* /usr/share/sddm/themes/sugar-candy/
fi

sudo usermod -aG docker "$USER" 2>/dev/null || true

echo "==> Enabling user services..."

# User services (pipewire & wireplumber sockets/services)
systemctl --user enable pipewire.socket 2>/dev/null || true
systemctl --user enable pipewire-pulse.socket 2>/dev/null || true
systemctl --user enable wireplumber.service 2>/dev/null || true
systemctl --user enable hyprpolkitagent.service 2>/dev/null || true

echo "✓ Services enabled."
