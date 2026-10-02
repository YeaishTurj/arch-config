#!/bin/bash

set -e

echo "==> Enabling system services..."

# System services
sudo systemctl enable NetworkManager.service
sudo systemctl enable bluetooth.service
sudo systemctl enable sddm.service
sudo usermod -aG docker "$USER" 2>/dev/null || true

echo "==> Enabling user services..."

# User services (pipewire & wireplumber sockets/services)
systemctl --user enable pipewire.socket 2>/dev/null || true
systemctl --user enable pipewire-pulse.socket 2>/dev/null || true
systemctl --user enable wireplumber.service 2>/dev/null || true
systemctl --user enable hyprpolkitagent.service 2>/dev/null || true

echo "✓ Services enabled."
