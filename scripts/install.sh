#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

echo "==> Configuring pacman (Color, ParallelDownloads, multilib)..."
sudo sed -i 's/^#Color/Color/' /etc/pacman.conf
sudo sed -i 's/^#ParallelDownloads.*/ParallelDownloads = 5/' /etc/pacman.conf
if ! grep -q '^ILoveCandy' /etc/pacman.conf; then
    sudo sed -i '/^Color/a ILoveCandy' /etc/pacman.conf
fi
if grep -q '^#\[multilib\]' /etc/pacman.conf; then
    sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' /etc/pacman.conf
fi

echo "==> Updating package databases..."
sudo pacman -Syu --noconfirm

echo "==> Installing official packages..."

mapfile -t PACKAGES < <(grep -vE '^\s*#|^\s*$' "$ROOT_DIR/packages.txt")

sudo pacman -S --needed --noconfirm "${PACKAGES[@]}"

echo
echo "✓ Official packages installed successfully."

echo
echo "==> Installing yay..."
bash "$SCRIPT_DIR/install-yay.sh"

echo
echo "==> Installing AUR packages..."
bash "$SCRIPT_DIR/install-aur.sh"

echo
echo "✓ System setup complete."

echo
echo "Next step:"
echo "  ./scripts/link.sh"