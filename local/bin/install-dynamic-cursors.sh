#!/usr/bin/env bash
set -euo pipefail

echo "==> Cloning hypr-dynamic-cursors (shallow clone, ~50 KB)..."
BUILD_DIR=$(mktemp -d /tmp/dynamic-cursors-XXXXXX)
trap 'rm -rf "$BUILD_DIR"' EXIT

git clone --depth 1 https://github.com/VirtCode/hypr-dynamic-cursors.git "$BUILD_DIR"

echo "==> Compiling plugin with all CPU cores..."
cd "$BUILD_DIR"
make all -j"$(nproc)"

echo "==> Installing to ~/.local/lib/hyprland/dynamic-cursors.so..."
mkdir -p "$HOME/.local/lib/hyprland"
cp out/dynamic-cursors.so "$HOME/.local/lib/hyprland/"

if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    echo "==> Loading plugin into active Hyprland session..."
    hyprctl plugin load "$HOME/.local/lib/hyprland/dynamic-cursors.so" 2>/dev/null || true
fi

echo "==> Success! Shake your mouse to test the zoom effect."
