# Arch Config

My personal Arch Linux dotfiles and setup scripts for quickly reproducing my Arch Linux development environment on a fresh installation.

> 📖 **Troubleshooting & Deep Technical Reference:** See [docs/SYSTEM_AND_RECOVERY_GUIDE.md](docs/SYSTEM_AND_RECOVERY_GUIDE.md) for a full breakdown of every applied system tweak (Docker `/mnt/hdd/docker`, zram, BBR, Hyprland Lua IPC bridge, `dynamic-cursors` rebuilds, ACPI/TPM overrides) and step-by-step repair instructions.

## Features

- One-command installation script (`./scripts/setup.sh`)
- Automatic pacman optimization (`[multilib]`, `ParallelDownloads = 5`, `Color`, `ILoveCandy`)
- Automatic installation of `yay` and AUR packages
- Automatic setup and enabling of system & user services (audio, polkit, power, idle daemon, timers)
- Automated cloning and integration of companion apps (`whatsapp-lite` & `messenger-lite`)
- Clean symbolic linking of all dotfiles and user scripts
- Portable scripts (work regardless of repository location)
- Separate package lists for official repositories and AUR
- Organized Hyprland configuration using modular Lua files
- Tokyo Night aesthetic across Hyprland, Waybar, SwayNC, SDDM, GTK3/4, and Libadwaita

---

## Repository Structure

```text
.
├── aur.txt
├── docs
│   └── SYSTEM_AND_RECOVERY_GUIDE.md
├── dotfiles
│   ├── NetworkManager
│   │   └── conf.d
│   │       └── default-wifi-powersave-off.conf
│   ├── bash
│   │   └── .bashrc
│   ├── docker
│   │   └── daemon.json
│   ├── earlyoom
│   │   └── earlyoom
│   ├── fastfetch
│   │   └── config.jsonc
│   ├── fuzzel
│   │   └── fuzzel.ini
│   ├── gtk-3.0
│   │   └── settings.ini
│   ├── gtk-4.0
│   │   ├── libadwaita-tweaks.css
│   │   ├── libadwaita.css
│   │   └── settings.ini
│   ├── hypr
│   │   ├── avatar.png
│   │   ├── hypridle.conf
│   │   ├── hyprland.lua
│   │   ├── hyprlock.conf
│   │   ├── hyprpaper.conf
│   │   ├── hyprsunset.conf
│   │   └── modules
│   │       ├── animations.lua
│   │       ├── appearance.lua
│   │       ├── autostart.lua
│   │       ├── environment.lua
│   │       ├── input.lua
│   │       ├── keybinds.lua
│   │       ├── layouts.lua
│   │       ├── misc.lua
│   │       ├── monitors.lua
│   │       ├── permissions.lua
│   │       ├── plugins.lua
│   │       ├── programs.lua
│   │       ├── rules.lua
│   │       └── workspaces.lua
│   ├── ibus
│   │   └── ibus.conf
│   ├── kitty
│   │   ├── current-theme.conf
│   │   ├── dark-theme.auto.conf
│   │   └── kitty.conf
│   ├── mimeapps.list
│   ├── modules-load
│   │   └── bbr.conf
│   ├── mpv
│   │   ├── input.conf
│   │   ├── mpv.conf
│   │   └── scripts
│   │       └── aspect-cycle.lua
│   ├── pcmanfm
│   │   └── default
│   │       └── pcmanfm.conf
│   ├── satty
│   │   └── config.toml
│   ├── sddm
│   │   ├── sddm.conf.d
│   │   └── sugar-candy-theme
│   ├── swaync
│   │   ├── config.json
│   │   └── style.css
│   ├── sysctl
│   │   ├── 99-network.conf
│   │   └── 99-zram.conf
│   ├── systemd
│   │   ├── disable-acpi-wakeup.service
│   │   ├── systemd-pcrphase-sysinit.service.d
│   │   ├── systemd-pcrphase.service.d
│   │   └── zram-generator.conf
│   ├── user-dirs.dirs
│   ├── wallpapers
│   │   └── wallpaper.png
│   ├── waybar
│   │   ├── config.jsonc
│   │   └── style.css
│   ├── wlogout
│   │   ├── layout
│   │   └── style.css
│   ├── yt-dlp
│   │   └── config
│   └── zathura
│       └── zathurarc
├── local
│   ├── bin
│   │   ├── audio-switcher.sh
│   │   ├── brightness-control.sh
│   │   ├── clipboard-menu.sh
│   │   ├── emoji-picker.sh
│   │   ├── hibernate.sh
│   │   ├── install-dynamic-cursors.sh
│   │   ├── screenshot.sh
│   │   ├── suspend.sh
│   │   ├── toggle-nightlight.sh
│   │   ├── toggle-osk.sh
│   │   ├── volume-control.sh
│   │   ├── waybar
│   │   └── wifi-menu.sh
│   ├── lib
│   │   ├── libwaybar-hyprland-ipc.so
│   │   └── waybar-hyprland-ipc.c
│   └── share
│       ├── power-menu
│       │   ├── confirm.sh
│       │   └── power.sh
│       └── wifi-menu
│           ├── connect.sh
│           └── wifi.sh
├── packages.txt
├── README.md
├── resume_session.sh
└── scripts
    ├── finish.sh
    ├── install-aur.sh
    ├── install.sh
    ├── install-yay.sh
    ├── link.sh
    ├── services.sh
    └── setup.sh
```

---

## Installation

Clone the repository:

```bash
git clone https://github.com/YeaishTurj/arch-config.git
cd arch-config
```

Run the complete setup:

```bash
./scripts/setup.sh
```

This runs the full installation workflow:

- installs official packages from `packages.txt`
- installs `yay` if it is not already available
- installs AUR packages from `aur.txt`
- creates symbolic links for the dotfiles
- enables the required system and user services
- runs the final post-install step, which offers to reboot

The individual scripts can also be run separately when needed: `install.sh`,
`link.sh`, `services.sh`, and `finish.sh`.

---

## Installation Workflow

The scripts are intended to be run in the following order:

```text
install.sh
    ├── install official packages
    ├── install yay
    └── install AUR packages

link.sh
    └── create symbolic links for all dotfiles

services.sh
    └── enable required systemd services

setup.sh
    ├── install.sh
    ├── link.sh
    ├── services.sh
    └── finish.sh
```

---

## Managed Dotfiles

### Desktop Environment & UI

- **Hyprland**: Modular Lua-configured Wayland compositor
- **Hypridle**: Automated DPMS screen power management (10s display off on lock)
- **Hyprlock**: Tokyo Night lock screen with avatar and battery status
- **Hyprpaper**: Fast wallpaper daemon
- **Hyprsunset**: Smooth blue light / nightlight filter
- **Waybar**: Highly customized top panel with native Lua workspace dispatcher
- **SwayNC**: Modern notification center with Do Not Disturb and media controls
- **Wlogout**: Glassmorphic Tokyo Night power menu
- **Fuzzel**: Wayland application launcher and fuzzy selector
- **GTK 3/4 & Libadwaita**: Tokyo Night dark theme overrides and custom styling

### Applications

- **Kitty**: GPU-accelerated terminal emulator with Tokyo Night palette
- **Fastfetch**: Fast, aesthetic system information tool
- **MPV**: Video player with custom aspect ratio toggles and keybindings
- **Zathura**: Document viewer with MuPDF backend
- **PCManFM**: Lightweight file manager with places sidebar and bookmarks
- **Satty**: Annotation-rich screenshot utility
- **WhatsApp Lite & Messenger Lite**: Lightweight PyQt6/QtWebEngine desktop clients

### Shell & System Integration

- **Bash (`~/.bashrc`)**: Pre-configured `$PATH`, custom aliases, and dev tools environment
- **MIME Associations (`mimeapps.list`)**: Optimized default apps for web, documents, images, and videos
- **XDG User Directories (`user-dirs.dirs`)**: Clean home directory folder mapping

### Helper Scripts (`~/.local/bin`)

- `audio-switcher.sh`: Quick audio output device switcher
- `brightness-control.sh`: Smooth brightness adjustments with OSD feedback
- `clipboard-menu.sh`: Fuzzel clipboard manager backed by `cliphist`
- `emoji-picker.sh`: Fast emoji search and insert utility (`bemoji`)
- `install-dynamic-cursors.sh`: Automated compilation and loading of `dynamic-cursors`
- `screenshot.sh`: Area / full-screen / delayed screenshots with freeze support (`satty` + `grim` + `slurp`)
- `toggle-nightlight.sh`: Quick toggle for warm temperature display filtering
- `toggle-osk.sh`: Tokyo Night styled virtual on-screen keyboard (`wvkbd`)
- `volume-control.sh`: Volume and microphone mute control with OSD feedback
- `wifi-menu.sh`: Interactive Fuzzel Wi-Fi network manager

---

## Key Shortcuts Reference

| Shortcut | Description |
| :--- | :--- |
| **`Super + Up / Down`** | Shift focus between primary and secondary display |
| **`Super + Ctrl + Left / Right`** or **`Super + Shift + Up / Down`** | Move active window between monitors |
| **`Super + Left / Right`** | Switch to previous / next workspace |
| **`Super + Shift + Left / Right`** | Move active window to previous / next workspace |
| **`Super + Alt + Arrows`** | Swap window position with adjacent tiled window |
| **`Ctrl + Alt + Arrows`** | Focus window directionally on current workspace |
| **`Super + L`** | Lock screen (`hyprlock`) — turns display off after 10s idle |
| **`Super + Q`** | Launch Kitty terminal |
| **`Super + R`** | Launch Fuzzel app menu |
| **`Super + E`** | Launch PCManFM file manager |
| **`Super + B`** | Launch Google Chrome |
| **`Super + Shift + R`** | Live reload Hyprland configuration |
| **`Print`** | Take region screenshot with freeze support |

---

## Hyprland Configuration

The Hyprland configuration is modular and split into multiple Lua files:

- Animations
- Appearance
- Autostart
- Environment
- Input
- Keybindings
- Layouts
- Monitors
- Permissions
- Programs
- Rules
- Miscellaneous

This makes the configuration easier to maintain and extend.

---

## Requirements

- Fresh Arch Linux installation
- Internet connection
- User with `sudo` privileges
- Git

---

## License

This repository is primarily for personal use but may serve as a reference for others.
