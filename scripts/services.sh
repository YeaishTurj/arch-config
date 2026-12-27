#!/bin/bash

set -e

echo "==> Enabling system services..."

SCRIPT_DIR="${SCRIPT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"

# System services
sudo systemctl enable NetworkManager.service
sudo systemctl enable bluetooth.service
sudo systemctl enable sddm.service
sudo systemctl enable earlyoom.service 2>/dev/null || true
sudo systemctl enable docker.service 2>/dev/null || true
sudo systemctl enable libvirtd.service 2>/dev/null || true
sudo systemctl enable power-profiles-daemon.service 2>/dev/null || true
sudo systemctl enable tailscaled.service 2>/dev/null || true
sudo systemctl enable avahi-daemon.service 2>/dev/null || true
sudo systemctl enable systemd-timesyncd.service 2>/dev/null || true
sudo systemctl enable fstrim.timer 2>/dev/null || true
sudo systemctl enable paccache.timer 2>/dev/null || true

# Deploy kernel modules load configuration
if [ -d "$SCRIPT_DIR/../dotfiles/modules-load" ]; then
    echo "==> Deploying kernel modules-load configuration..."
    sudo mkdir -p /etc/modules-load.d
    sudo cp -r "$SCRIPT_DIR/../dotfiles/modules-load/"* /etc/modules-load.d/
    sudo modprobe tcp_bbr 2>/dev/null || true
fi

# Deploy sysctl optimizations for zram and network
if [ -d "$SCRIPT_DIR/../dotfiles/sysctl" ]; then
    echo "==> Deploying sysctl optimizations..."
    sudo mkdir -p /etc/sysctl.d
    sudo cp -r "$SCRIPT_DIR/../dotfiles/sysctl/"* /etc/sysctl.d/
    sudo sysctl --system >/dev/null 2>&1 || true
fi

# Deploy NetworkManager configuration
if [ -d "$SCRIPT_DIR/../dotfiles/NetworkManager/conf.d" ]; then
    echo "==> Deploying NetworkManager configuration..."
    sudo mkdir -p /etc/NetworkManager/conf.d
    sudo cp -r "$SCRIPT_DIR/../dotfiles/NetworkManager/conf.d/"* /etc/NetworkManager/conf.d/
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

# Deploy ACPI wakeup fix and systemd overrides
if [ -d "$SCRIPT_DIR/../dotfiles/systemd" ]; then
    echo "==> Deploying systemd services and overrides..."
    if [ -f "$SCRIPT_DIR/../dotfiles/systemd/disable-acpi-wakeup.service" ]; then
        sudo cp "$SCRIPT_DIR/../dotfiles/systemd/disable-acpi-wakeup.service" /etc/systemd/system/
        sudo systemctl enable --now disable-acpi-wakeup.service 2>/dev/null || true
    fi
    # Prevent systemd-pcrphase from forcibly rebooting during shutdown on TPM I/O errors
    if [ -d "$SCRIPT_DIR/../dotfiles/systemd/systemd-pcrphase.service.d" ]; then
        sudo mkdir -p /etc/systemd/system/systemd-pcrphase.service.d
        sudo cp "$SCRIPT_DIR/../dotfiles/systemd/systemd-pcrphase.service.d/"* /etc/systemd/system/systemd-pcrphase.service.d/
    fi
    if [ -d "$SCRIPT_DIR/../dotfiles/systemd/systemd-pcrphase-sysinit.service.d" ]; then
        sudo mkdir -p /etc/systemd/system/systemd-pcrphase-sysinit.service.d
        sudo cp "$SCRIPT_DIR/../dotfiles/systemd/systemd-pcrphase-sysinit.service.d/"* /etc/systemd/system/systemd-pcrphase-sysinit.service.d/
    fi
    sudo systemctl daemon-reload
fi

# Deploy zram-generator configuration
if [ -f "$SCRIPT_DIR/../dotfiles/systemd/zram-generator.conf" ]; then
    echo "==> Deploying zram-generator configuration..."
    sudo mkdir -p /etc/systemd
    sudo cp "$SCRIPT_DIR/../dotfiles/systemd/zram-generator.conf" /etc/systemd/zram-generator.conf
fi

# Deploy journald size cap
if [ -d "$SCRIPT_DIR/../dotfiles/systemd/journald.conf.d" ]; then
    echo "==> Deploying journald configuration..."
    sudo mkdir -p /etc/systemd/journald.conf.d
    sudo cp -r "$SCRIPT_DIR/../dotfiles/systemd/journald.conf.d/"* /etc/systemd/journald.conf.d/
    sudo systemctl restart systemd-journald 2>/dev/null || true
fi

# Deploy pacman configuration
if [ -f "$SCRIPT_DIR/../dotfiles/pacman/pacman.conf" ]; then
    echo "==> Deploying pacman configuration..."
    sudo cp "$SCRIPT_DIR/../dotfiles/pacman/pacman.conf" /etc/pacman.conf
fi

# Deploy Docker data-root configuration if secondary HDD is mounted
if [ -f "$SCRIPT_DIR/../dotfiles/docker/daemon.json" ] && [ -d "/mnt/hdd" ]; then
    echo "==> Deploying Docker daemon.json (/mnt/hdd/docker)..."
    sudo mkdir -p /etc/docker /mnt/hdd/docker
    sudo cp "$SCRIPT_DIR/../dotfiles/docker/daemon.json" /etc/docker/daemon.json
fi

sudo usermod -aG docker,libvirt,seat "$USER" 2>/dev/null || true

# Set IBus engine switch shortcut (Alt+Shift_L) if gsettings is available
if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.freedesktop.ibus.general.hotkey next-engine "['Alt+Shift_L']" 2>/dev/null || true
    gsettings set org.freedesktop.ibus.general.hotkey next-engine-in-menu "['Alt+Shift_L']" 2>/dev/null || true
fi

echo "==> Enabling user services..."

# User services (pipewire & wireplumber sockets/services)
systemctl --user enable pipewire.socket 2>/dev/null || true
systemctl --user enable pipewire-pulse.socket 2>/dev/null || true
systemctl --user enable wireplumber.service 2>/dev/null || true
systemctl --user enable hyprpolkitagent.service 2>/dev/null || true
systemctl --user enable hypridle.service 2>/dev/null || true

echo "✓ Services enabled."
