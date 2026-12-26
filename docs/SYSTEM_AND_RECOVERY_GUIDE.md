# Arch Linux System Reference & Disaster Recovery Guide

This document is the complete technical reference for every system tweak, package, service, kernel parameter, custom binary, and dotfile in this setup. If anything fails after a fresh Arch Linux install, a system upgrade (`pacman -Syu`), or a configuration change, use the sections below to diagnose and repair it.

---

## Table of Contents

1. [Full Reinstall & Disaster Recovery Workflow](#1-full-reinstall--disaster-recovery-workflow)
2. [Storage, Swap, Zram & OOM Protection](#2-storage-swap-zram--oom-protection)
3. [Docker & Virtualization (QEMU / Libvirt)](#3-docker--virtualization-qemu--libvirt)
4. [Hyprland Lua Engine & Plugins](#4-hyprland-lua-engine--plugins)
5. [Waybar & Hyprland Lua IPC Bridge](#5-waybar--hyprland-lua-ipc-bridge)
6. [Idle Management, Lock Screen & ACPI/TPM Hardware Fixes](#6-idle-management-lock-screen--acpitpm-hardware-fixes)
7. [Networking, TCP BBR, Wi-Fi & Tailscale](#7-networking-tcp-bbr-wi-fi--tailscale)
8. [Theming: SDDM, GTK 3/4, Libadwaita & Fonts](#8-theming-sddm-gtk-34-libadwaita--fonts)
9. [Input (IBus Avro), Audio (PipeWire) & Notifications (SwayNC)](#9-input-ibus-avro-audio-pipewire--notifications-swaync)
10. [Companion Apps & Development Toolchains](#10-companion-apps--development-toolchains)
11. [Quick Health Check & Repair Cheat Sheet](#11-quick-health-check--repair-cheat-sheet)

---

## 1. Full Reinstall & Disaster Recovery Workflow

### Pre-Setup: Disk Partitions & Secondary Drive (`/mnt/hdd`)

Current storage architecture on this machine:
- **NVMe SSD**:
  - `/boot` (`vfat`, UEFI ESP)
  - `/` (`ext4`, root filesystem)
  - Swap partition (`4G` partition, used for hibernation / fallback swap)
- **Secondary HDD (`/mnt/hdd`)**:
  - Mounted at `/mnt/hdd` (`ext4`) via `/etc/fstab`
  - Stores Docker data (`data-root` at `/mnt/hdd/docker`) and heavy offline AppImages (e.g., `/mnt/hdd/Applications/tldraw/`)

> **Important:** Ensure `/mnt/hdd` is mounted in `/etc/fstab` **before** running `./scripts/setup.sh`, otherwise Docker will skip `/etc/docker/daemon.json` and initialize a fresh `/var/lib/docker` on your NVMe SSD.

### Automated Installation Pipeline

```bash
git clone https://github.com/YeaishTurj/arch-config.git ~/repos/arch-config
cd ~/repos/arch-config
./scripts/setup.sh
```

What `./scripts/setup.sh` runs in order:
1. `scripts/install.sh`:
   - Enables `Color`, `ILoveCandy`, `ParallelDownloads = 5`, and `[multilib]` in `/etc/pacman.conf` (required for `wine` and 32-bit packages).
   - Runs `sudo pacman -Syu` and installs all official packages in `packages.txt`.
   - Runs `install-yay.sh` (clones & builds `yay` if missing) and `install-aur.sh` (installs all AUR packages in `aur.txt`).
2. `scripts/link.sh`:
   - Symlinks all user configs into `~/.config/`, `~/.bashrc`, and `~/.local/bin/`.
   - Links GTK 4 files individually (`settings.ini`, `libadwaita.css`, `libadwaita-tweaks.css`) plus `adw-gtk3-dark` symlinks.
   - Clones `whatsapp-lite` and `messenger-lite` into `~/repos/` and executes their `install.sh` scripts.
   - Compiles `libwaybar-hyprland-ipc.so` and builds `dynamic-cursors.so` if missing.
   - Deploys the default wallpaper to `~/Pictures/Wallpapers/wallpaper.png`.
3. `scripts/services.sh`:
   - Copies `/etc/` overrides (`modules-load.d`, `sysctl.d`, `NetworkManager/conf.d`, `earlyoom`, `sddm.conf.d`, SDDM theme, `systemd` units/overrides, `zram-generator.conf`, `docker/daemon.json`).
   - Adds user to `docker`, `libvirt`, and `seat` groups.
   - Configures IBus engine switch hotkey (`Alt+Shift_L`).
   - Enables system and user systemd services/timers.
4. `scripts/finish.sh`: Prompts to reboot.

### Post-Install Manual Items (Not Stored in Git)
- **SSH Keys (`~/.ssh/`)**: Restore `id_ed25519` / `id_ed25519.pub` and run `chmod 600 ~/.ssh/id_ed25519`.
- **GitHub CLI Auth**: Run `gh auth login` (your `~/.gitconfig` uses `gh auth git-credential`).
- **Tailscale**: Run `sudo tailscale up` to authenticate this node.
- **Hibernation Resume (if needed)**: Ensure `resume` is in `/etc/mkinitcpio.conf` `HOOKS=(... resume fsck)` and `resume=UUID=<swap-uuid>` is in `/etc/default/grub` if using disk hibernate (`hibernate.sh`).

---

## 2. Storage, Swap, Zram & OOM Protection

### Applied Settings
| Component | Repo Source | System Target | Purpose |
| :--- | :--- | :--- | :--- |
| **Zram Device** | `dotfiles/systemd/zram-generator.conf` | `/etc/systemd/zram-generator.conf` | Creates `/dev/zram0` with `zstd` compression |
| **Zram Kernel Tuning** | `dotfiles/sysctl/99-zram.conf` | `/etc/sysctl.d/99-zram.conf` | `vm.swappiness=180`, `vm.watermark_boost_factor=0`, `vm.watermark_scale_factor=125`, `vm.page-cluster=0` |
| **EarlyOOM** | `dotfiles/earlyoom/earlyoom` | `/etc/default/earlyoom` | Prevents hard system freezes by killing runaway browsers/Electron apps before RAM hits 0% |

### EarlyOOM Policy
`EARLYOOM_ARGS="-m 5 -s 10 -r 60 --avoid '^(Hyprland|waybar|kitty|sshd|systemd)$' --prefer '^(brave|chrome|chromium|firefox|electron|slack|discord)$'"`
- Triggers when free RAM `< 5%` AND free swap `< 10%`.
- Protects compositor, bar, terminal, SSH, and systemd from being killed.

### Troubleshooting
- **Zram not active (`swapon --show` missing `/dev/zram0`)**:
  ```bash
  sudo cp ~/repos/arch-config/dotfiles/systemd/zram-generator.conf /etc/systemd/zram-generator.conf
  sudo systemctl daemon-reload
  sudo systemctl start systemd-zram-setup@zram0.service
  sudo sysctl --system
  ```
- **EarlyOOM not running**:
  ```bash
  sudo cp ~/repos/arch-config/dotfiles/earlyoom/earlyoom /etc/default/earlyoom
  sudo systemctl enable --now earlyoom.service
  ```

---

## 3. Docker & Virtualization (QEMU / Libvirt)

### Docker Setup & `/mnt/hdd/docker` Data Root
Docker is configured via `dotfiles/docker/daemon.json` -> `/etc/docker/daemon.json`:
```json
{
  "data-root": "/mnt/hdd/docker"
}
```
All containers, images, networks, and volumes live on `/mnt/hdd/docker` instead of `/var/lib/docker` so the NVMe SSD stays clean and existing container state survives an OS wipe.

#### If Docker Fails or Loses Containers After Reinstall
1. Verify `/mnt/hdd` is mounted: `ls -la /mnt/hdd/docker`
2. Verify `/etc/docker/daemon.json` exists and points to `/mnt/hdd/docker`.
3. Verify `docker.service` is running and user is in the `docker` group:
   ```bash
   sudo mkdir -p /etc/docker
   sudo cp ~/repos/arch-config/dotfiles/docker/daemon.json /etc/docker/daemon.json
   sudo usermod -aG docker "$USER"
   sudo systemctl enable --now docker.service
   ```
4. **If `permission denied` on `/var/run/docker.sock`**: You haven't refreshed group membership since `usermod`. Log out and log back in (or run `newgrp docker` in your terminal).
5. **Check Docker root**: Run `docker info | grep "Docker Root Dir"` — it must print `/mnt/hdd/docker`.

### Virtualization (`virt-manager` / QEMU / Libvirt)
Packages: `virt-manager`, `qemu-desktop`, `libvirt`, `edk2-ovmf`, `dnsmasq`.
- User must be in `libvirt` group: `sudo usermod -aG libvirt "$USER"`
- Enable service: `sudo systemctl enable --now libvirtd.service`
- If default NAT network fails to start in `virt-manager`:
  ```bash
  sudo virsh net-start default
  sudo virsh net-autostart default
  ```

---

## 4. Hyprland Lua Engine & Plugins

### Architecture Notice (Crucial!)
This setup runs **Hyprland with the Lua configuration engine** (`dotfiles/hypr/hyprland.lua` + 14 modules in `dotfiles/hypr/modules/`).

> **Why standard Hyprland commands fail:**  
> In Hyprland Lua, `hyprctl dispatch` evaluates arguments as **Lua**, not classic INI comma syntax.
> - ❌ Broken: `hyprctl dispatch dpms off` or `hyprctl dispatch workspace +1`
> - ✅ Correct: `hyprctl dispatch "hl.dsp.dpms('off')"` or `hyprctl dispatch "hl.dsp.focus({workspace='+1'})"`

### Broken `dynamic-cursors` Plugin After System Updates
**Symptom:** Red banner at top of screen after `pacman -Syu`:
```text
Your config has errors:
/home/yeaish/.config/hypr/modules/plugins.lua:11: unknown config key 'plugin.dynamic_cursors.enabled'
```
**Cause:** Hyprland or `hyprgraphics` updated, creating a C++ ABI version mismatch with `~/.local/lib/hyprland/dynamic-cursors.so`. `plugins.lua` wraps `hl.plugin.load(...)` in `pcall`, so the load fails silently and the subsequent `hl.config({ plugin = { dynamic_cursors = ... } })` errors out.

**Fix (1 command):**
```bash
~/.local/bin/install-dynamic-cursors.sh
hyprctl reload
```
This clones `VirtCode/hypr-dynamic-cursors`, compiles against your current Hyprland headers, installs to `~/.local/lib/hyprland/dynamic-cursors.so`, and loads it.

### Workspaces & Multi-Monitor Layout
- `dotfiles/hypr/modules/monitors.lua`:
  - `eDP-1` (Laptop primary): `1920x1080@60` at `0x0`, scale `1`
  - `HDMI-A-1` (External secondary, right): `1366x768@59.79` at `1920x0`, scale `1`
  - Fallback wildcard: `preferred`, `auto`, scale `1`
- `dotfiles/hypr/modules/workspaces.lua`:
  - Workspaces `1–5`: pinned to `eDP-1` with `persistent = true` (always shown on Waybar).
  - Workspaces `6–9`: mapped to `HDMI-A-1` (`default = (i == 6)`), **without** `persistent = true` so empty workspaces above 5 disappear automatically when you leave them.

---

## 5. Waybar & Hyprland Lua IPC Bridge

### How Waybar Works With Hyprland Lua
Waybar's C++ `hyprland/workspaces` module hardcodes classic IPC strings like `dispatch workspace 2` when clicked, which fails against Hyprland Lua.

To solve this transparently:
1. `local/lib/waybar-hyprland-ipc.c` compiles to `local/lib/libwaybar-hyprland-ipc.so`.
2. `~/.local/bin/waybar` (earlier in `$PATH` than `/usr/bin/waybar`) sets `LD_PRELOAD` to `libwaybar-hyprland-ipc.so` and execs `/usr/bin/waybar`.
3. The shared library intercepts `write()`/`send()` socket writes and rewrites:
   - `dispatch workspace N` ➔ `dispatch hl.dsp.focus({workspace=N})`
   - `dispatch focusworkspaceoncurrentmonitor N` ➔ `dispatch hl.dsp.focus({workspace=N})`
   - `dispatch togglespecialworkspace` ➔ `dispatch hl.dsp.workspace.toggle_special()`

### Troubleshooting Waybar
- **Clicking workspaces does nothing**: You launched `/usr/bin/waybar` directly without the wrapper! Always launch `waybar` via `~/.local/bin/waybar` (or ensure `$HOME/.local/bin` is first in `$PATH`):
  ```bash
  pkill waybar
  ~/.local/bin/waybar & disown
  ```
- **Need to rebuild the IPC bridge** (e.g., after GCC/glibc changes):
  ```bash
  gcc -shared -fPIC -O2 ~/repos/arch-config/local/lib/waybar-hyprland-ipc.c \
      -o ~/repos/arch-config/local/lib/libwaybar-hyprland-ipc.so -ldl
  ```
- **Scrolling on Waybar workspace numbers does nothing**: Ensure `dotfiles/waybar/config.jsonc` keeps the Lua dispatchers:
  ```json
  "on-scroll-up": "hyprctl dispatch 'hl.dsp.focus({workspace=\"-1\"})'",
  "on-scroll-down": "hyprctl dispatch 'hl.dsp.focus({workspace=\"+1\"})'"
  ```
- **Ghost workspace buttons remain in Waybar**: Check `hyprctl workspaces`. If Hyprland already destroyed them, reload Waybar (`pkill waybar && ~/.local/bin/waybar & disown`).

---

## 6. Idle Management, Lock Screen & ACPI/TPM Hardware Fixes

### Hypridle + Hyprlock (`dotfiles/hypr/hypridle.conf`)
Configured behavior:
- **On desktop (unlocked)**: Screen stays awake indefinitely when idle.
- **Locked (`Super + L`)**: After **10 seconds** of inactivity, `hypridle` checks `condition_cmd = pidof hyprlock` (`condition_retry = 1`) and executes `hyprctl dispatch "hl.dsp.dpms('off')"`. Moving the mouse or pressing any key immediately triggers `hyprctl dispatch "hl.dsp.dpms('on')"`.
- **Laptop lid**: Closing the physical lid suspends via `systemd-logind` default unless docked (`HandleLidSwitchDocked=ignore`).

**Troubleshooting `hypridle`:**
```bash
systemctl --user status hypridle
journalctl --user -u hypridle -n 30 --no-pager
systemctl --user restart hypridle
```
If `hypridle` fails with `No hypridle.conf file found`, verify `~/.config/hypr` is symlinked to `~/repos/arch-config/dotfiles/hypr`.

### Hardware Workarounds (`dotfiles/systemd/`)
1. **Spurious NVMe Wakeup (`disable-acpi-wakeup.service`)**:
   - Prevents ACPI device `RP13` from immediately waking the laptop back up after suspend/hibernate by toggling `RP13` in `/proc/acpi/wakeup`.
   - Target: `/etc/systemd/system/disable-acpi-wakeup.service`
2. **TPM Shutdown Reboot Bug (`systemd-pcrphase*.service.d/override.conf`)**:
   - Sets `FailureAction=none` on `systemd-pcrphase.service` and `systemd-pcrphase-sysinit.service` so TPM I/O errors during shutdown don't force an unwanted reboot instead of powering off.
   - Targets: `/etc/systemd/system/systemd-pcrphase.service.d/override.conf` and `/etc/systemd/system/systemd-pcrphase-sysinit.service.d/override.conf`

---

## 7. Networking, TCP BBR, Wi-Fi & Tailscale

| Setting | Source File | System Target | Effect |
| :--- | :--- | :--- | :--- |
| **BBR Module** | `dotfiles/modules-load/bbr.conf` | `/etc/modules-load.d/bbr.conf` | Loads `tcp_bbr` kernel module at boot |
| **Network Sysctl** | `dotfiles/sysctl/99-network.conf` | `/etc/sysctl.d/99-network.conf` | `fq` qdisc, `bbr` congestion control, `tcp_fastopen=3`, `tcp_mtu_probing=1`, 16MB socket buffers |
| **Wi-Fi Powersave** | `dotfiles/NetworkManager/conf.d/default-wifi-powersave-off.conf` | `/etc/NetworkManager/conf.d/...` | Sets `wifi.powersave = 2` (off) to avoid Wi-Fi latency spikes |

**Verify BBR & Wi-Fi settings:**
```bash
sysctl net.ipv4.tcp_congestion_control net.core.default_qdisc
# Expected: bbr and fq
```

**Tailscale:**
Enabled via `tailscaled.service`. After a fresh install, authenticate with:
```bash
sudo tailscale up
```

---

## 8. Theming: SDDM, GTK 3/4, Libadwaita & Fonts

### SDDM (`dotfiles/sddm/`)
- Theme: `sugar-candy` (`/usr/share/sddm/themes/sugar-candy`), configured via `/etc/sddm.conf.d/theme.conf` and `sugar-candy.conf`.
- Uses Tokyo Night palette (`#1a1b26`, `#7aa2f7`, `#c0caf5`), `JetBrainsMono Nerd Font`, and background `/home/yeaish/Pictures/Wallpapers/wallpaper.png`.
- **Important:** Because SDDM reads `/home/yeaish/Pictures/Wallpapers/wallpaper.png`, ensure `/home/yeaish` has `o+x` (`chmod 711 /home/yeaish` or `755`) if SDDM shows a black background instead of the wallpaper!

### GTK 3, GTK 4 & Libadwaita (`dotfiles/gtk-3.0/`, `dotfiles/gtk-4.0/`)
- Theme: `adw-gtk3-dark` + `Papirus-Dark` icons + `gtk-application-prefer-dark-theme=1`.
- Custom Tokyo Night Libadwaita overrides live in `dotfiles/gtk-4.0/libadwaita.css` and `libadwaita-tweaks.css`.
- **Note about `nwg-look`:** Running `nwg-look` and clicking "Apply" overwrites `~/.config/gtk-3.0/settings.ini` and `~/.config/gtk-4.0/settings.ini` with plain files (replacing symlinks). If you make changes in `nwg-look`, copy the updated `settings.ini` back into `dotfiles/gtk-3.0/` and `dotfiles/gtk-4.0/` or re-run `./scripts/link.sh`.

### MIME Defaults & User Directories
- `dotfiles/mimeapps.list` -> `~/.config/mimeapps.list` (Chrome for URLs, Zathura for PDFs, Loupe for images, Featherpad for text, PCManFM for directories, MPV for video).
- `dotfiles/user-dirs.dirs` -> `~/.config/user-dirs.dirs`.

---

## 9. Input (IBus Avro), Audio (PipeWire) & Notifications (SwayNC)

### IBus & Bangla (Avro)
- Package: `ibus-avro-git` (AUR), environment variables in `~/.config/environment.d/ibus.conf` (`GTK_IM_MODULE=wayland`, `XMODIFIERS=@im=ibus`, `QT_IM_MODULES=wayland;ibus`).
- Autostarted in `autostart.lua`: `ibus start --type wayland`.
- Hotkey to switch engine: `Alt+Shift_L` (set via `gsettings` in `scripts/services.sh`).
- **If Bangla typing stops working**: Verify `pgrep -a ibus-daemon` and test `gsettings get org.freedesktop.ibus.general.hotkey next-engine`.

### Audio (PipeWire + WirePlumber)
- User services: `pipewire.socket`, `pipewire-pulse.socket`, `wireplumber.service`.
- Mixer GUI: `pwvucontrol` (`Super + A`). Patchbay: `helvum`.
- Output switcher script: `~/.local/bin/audio-switcher.sh` (Middle-click Waybar volume widget).

### SwayNC Notifications (`dotfiles/swaync/config.json`)
- Normal timeout: `5s`, Low: `3s`, Critical: `0` (sticky until dismissed).
- **Note:** If a notification (e.g., from `whatsapp-lite` containing the word `"call"`) stays on screen permanently, it was sent with `urgency="critical"`. Either dismiss it manually, adjust `timeout-critical` in `dotfiles/swaync/config.json`, or add a `notification-visibility` rule with `"override-urgency": "normal"`.

---

## 10. Companion Apps & Development Toolchains

### Companion Desktop Clients (`whatsapp-lite` & `messenger-lite`)
- Source repos: `https://github.com/YeaishTurj/whatsapp-lite` and `https://github.com/YeaishTurj/messenger-lite`.
- Dependencies: `python-pyqt6`, `python-pyqt6-webengine` (in `packages.txt`).
- Installed by `scripts/link.sh` via each repo's `install.sh` (places symlinks in `~/.local/bin/`, icons in `~/.local/share/icons/`, and `.desktop` files in `~/.local/share/applications/`).

### On-Screen Keyboard (`wvkbd`)
- `local/bin/toggle-osk.sh` supports both `wvkbd` and `wvkbd-mobintl` (installed by AUR `wvkbd`).

### Shell & Dev Environment (`dotfiles/bash/.bashrc`)
- Prepends `~/.local/bin` to `$PATH`.
- Configures `JAVA_HOME` (`~/.local/share/jvm/jdk-17.0.21+9`) and Maven (`~/.local/share/maven/apache-maven-3.9.9/bin`) automatically if present on disk.
- Alias: `psc` for PostgreSQL inside Docker Compose (`cinemaseat`).

---

## 11. Quick Health Check & Repair Cheat Sheet

Run this single block to inspect the health of all critical subsystems:

```bash
# 1. Check Hyprland config, plugins & idle daemon
hyprctl reload
hyprctl plugin list
systemctl --user is-active hypridle pipewire wireplumber hyprpolkitagent

# 2. Check Waybar IPC wrapper
pgrep -a waybar
ls -l ~/.local/bin/waybar ~/.local/lib/libwaybar-hyprland-ipc.so

# 3. Check system services & timers
systemctl is-active NetworkManager bluetooth sddm earlyoom docker libvirtd power-profiles-daemon tailscaled

# 4. Check Docker root & user groups
docker info 2>/dev/null | grep "Docker Root Dir"
groups

# 5. Check Zram, Swap & BBR
swapon --show
sysctl net.ipv4.tcp_congestion_control net.core.default_qdisc vm.swappiness

# 6. Check broken symlinks in ~/.config and ~/.local/bin
find ~/.config ~/.local/bin -maxdepth 2 -xtype l
```

### Common Instant Repairs
- **Reload Hyprland + Waybar**: `hyprctl reload && pkill waybar && ~/.local/bin/waybar & disown`
- **Fix broken `dynamic-cursors` after update**: `~/.local/bin/install-dynamic-cursors.sh && hyprctl reload`
- **Re-link all dotfiles & companion apps**: `cd ~/repos/arch-config && ./scripts/link.sh`
- **Re-deploy all `/etc` configs & services**: `cd ~/repos/arch-config && ./scripts/services.sh`
