# Arch Config — Agent Guide

Personal Arch Linux + Hyprland dotfiles, helper scripts, and disaster-recovery automation. All user configs in `~/.config/` and `~/.local/` are **symlinked directly** into this repository (`~/repos/arch-config`).

> Deep troubleshooting & system tweak reference: [`docs/SYSTEM_AND_RECOVERY_GUIDE.md`](docs/SYSTEM_AND_RECOVERY_GUIDE.md)

## System Snapshot

- **OS / Kernel:** Arch Linux (rolling), kernel `7.3.10-arch1-1`
- **Hardware:** Intel Core i5-10210U (8 threads), Intel UHD Graphics (CometLake-U GT2)
- **Compositor:** **Hyprland 0.57.2** using the **Lua configuration engine**
- **Displays:**
  - `eDP-1` (primary laptop): `1920x1080@60` at `0x0`, scale `1` (workspaces `1–5`, persistent)
  - `HDMI-A-1` (secondary, right): `1366x768@59.79` at `1920x0`, scale `1` (workspaces `6–9`, non-persistent, default `6`)
- **Theme:** Tokyo Night across Hyprland, Waybar, SwayNC, SDDM (`sugar-candy`), GTK 3/4, Libadwaita, Kitty
- **Core Stack:** `waybar`, `hyprpaper`, `hyprlock`, `hypridle`, `hyprsunset`, `swaync`, `fuzzel`, `wlogout`, `kitty`, `pcmanfm`, `zathura`, `mpv`, `satty` + `grim` + `slurp`, `cliphist` + `wl-clip-persist`, `ibus` (Avro/Bangla), `pipewire` + `wireplumber`, `yay`

## Crucial Gotchas

### 1. Hyprland Uses Lua (Not Classic INI Syntax)
`dotfiles/hypr/hyprland.lua` loads 14 modular files from `dotfiles/hypr/modules/`.
`hyprctl dispatch` evaluates arguments as **Lua**:
- **Wrong:** `hyprctl dispatch dpms off` / `hyprctl dispatch workspace +1`
- **Right:** `hyprctl dispatch "hl.dsp.dpms('off')"` / `hyprctl dispatch "hl.dsp.focus({workspace='+1'})"`

After editing Hyprland Lua configs, reload with `hyprctl reload` (or `Super + Shift + R`).

### 2. Waybar Requires the IPC Bridge Wrapper
Waybar's `hyprland/workspaces` module hardcodes classic IPC strings. This repo solves it via an `LD_PRELOAD` shim:
- Source: `local/lib/waybar-hyprland-ipc.c` → compiled to `local/lib/libwaybar-hyprland-ipc.so`
- Wrapper: `local/bin/waybar` (symlinked to `~/.local/bin/waybar`, earlier in `$PATH` than `/usr/bin/waybar`)
- **Never** launch `/usr/bin/waybar` directly when testing/restarting; always run:
  ```bash
  pkill waybar; ~/.local/bin/waybar & disown
  ```
- Rebuild shim if needed:
  ```bash
  gcc -shared -fPIC -O2 ~/repos/arch-config/local/lib/waybar-hyprland-ipc.c \
      -o ~/repos/arch-config/local/lib/libwaybar-hyprland-ipc.so -ldl
  ```

### 3. Live Symlinks
Editing files under `dotfiles/` or `local/` immediately affects the live desktop. Don't copy configs into `~/.config/` — edit the repo files and verify symlinks via `scripts/link.sh`.

### 4. Hyprland Plugins (`dynamic-cursors`)
`dotfiles/hypr/modules/plugins.lua` currently has `enable_dynamic_cursors = false` (preserving the tuning config behind an early return). If re-enabled after a Hyprland/hyprgraphics update and a C++ ABI mismatch error appears, rebuild with:
```bash
~/.local/bin/install-dynamic-cursors.sh && hyprctl reload
```

### 5. Lock Screen & DPMS
`dotfiles/hypr/hypridle.conf` turns DPMS off after **10s** of inactivity *only when `hyprlock` is running* (`condition_cmd = pidof hyprlock`), and wakes on key/mouse (`key_press_enables_dpms = true`, `mouse_move_enables_dpms = true` in `misc.lua`).

## Repository Layout

| Path | Purpose |
| :--- | :--- |
| `dotfiles/hypr/hyprland.lua` | Entry point requiring `modules/*.lua` |
| `dotfiles/hypr/modules/` | `monitors`, `programs`, `autostart`, `environment`, `permissions`, `appearance`, `animations`, `layouts`, `input`, `keybinds`, `rules`, `misc`, `workspaces`, `plugins` |
| `dotfiles/hypr/*.conf` | `hypridle.conf`, `hyprlock.conf`, `hyprpaper.conf`, `hyprsunset.conf` |
| `dotfiles/waybar/` | `config.jsonc`, `style.css` (uses Lua workspace scroll dispatchers) |
| `dotfiles/swaync/`, `fuzzel/`, `wlogout/`, `satty/` | Notification center, launcher, power menu, screenshot annotator |
| `dotfiles/kitty/`, `mpv/`, `zathura/`, `pcmanfm/`, `fastfetch/` | App configs |
| `dotfiles/gtk-3.0/`, `gtk-4.0/` | Tokyo Night GTK & Libadwaita overrides |
| `dotfiles/bash/.bashrc` | Symlinked to `~/.bashrc`; `$PATH`, aliases, dev toolchains |
| `dotfiles/mimeapps.list`, `user-dirs.dirs` | Default apps and XDG dirs |
| `dotfiles/sysctl/`, `modules-load/`, `systemd/`, `earlyoom/`, `NetworkManager/`, `docker/`, `sddm/` | System-level configs copied by `scripts/services.sh` (not symlinked) |
| `local/bin/` | Helper scripts symlinked to `~/.local/bin/` (`waybar`, `screenshot.sh`, `clipboard-menu.sh`, `volume-control.sh`, `brightness-control.sh`, `audio-switcher.sh`, `emoji-picker.sh`, `toggle-nightlight.sh`, `toggle-osk.sh`, `wifi-menu.sh`, `suspend.sh`, `hibernate.sh`, `install-dynamic-cursors.sh`) |
| `local/lib/` | `waybar-hyprland-ipc.c` and compiled `.so` |
| `local/share/` | `power-menu/`, `wifi-menu/` helpers |
| `scripts/` | `setup.sh` runs `install.sh` → `link.sh` → `services.sh` → `finish.sh` |
| `packages.txt`, `aur.txt` | Official pacman and AUR package lists |

## Common Conventions & Workflows

- **Modifying dotfiles:** Edit the file in `dotfiles/`, then reload only the affected component (e.g., `hyprctl reload`, `pkill waybar && ~/.local/bin/waybar & disown`, `swaync-client -R && swaync-client -rs`, `systemctl --user restart hypridle`).
- **System-level configs** (`sysctl`, `systemd`, `earlyoom`, `sddm`, `docker`, `NetworkManager`): Copied into `/etc` or `/usr/share` by `scripts/services.sh` (require `sudo` to redeploy).
- **Adding a new dotfile or script:** Add it under `dotfiles/` or `local/bin/`, and register a `link_item` entry in `scripts/link.sh`.
- **Adding packages:** Keep official repo packages in `packages.txt` and AUR packages in `aur.txt`.
- **Waybar scroll/click actions:** Keep Lua dispatch syntax in `dotfiles/waybar/config.jsonc`.
- **Shell scripts:** `local/bin/*` scripts should stay POSIX/bash portable and avoid hardcoded absolute paths to this repo.
- **Documentation:** When changing keybinds, timeouts, or system tweaks, keep `README.md` and `docs/SYSTEM_AND_RECOVERY_GUIDE.md` in sync if relevant.
- **Hardware quirks (don't revert blindly):**
  - `disable-acpi-wakeup.service` disables `RP13` wakeup to prevent instant wake after suspend/hibernate.
  - `systemd-pcrphase*.service.d` overrides set `FailureAction=none` so TPM I/O errors don't reboot on shutdown.
  - `dotfiles/docker/daemon.json` targets `/mnt/hdd/docker` when `/mnt/hdd` is mounted.

## Useful Verification Commands

```bash
hyprctl reload && hyprctl configerrors
hyprctl monitors
hyprctl workspaces
systemctl --user status hypridle hyprpolkitagent wireplumber --no-pager
git status -s
```
