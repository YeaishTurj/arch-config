# Arch Config

My personal Arch Linux dotfiles and setup scripts for quickly reproducing my Arch Linux development environment on a fresh installation.

## Features

- One-command installation script
- Automatic installation of `yay`
- Automatic installation of AUR packages
- Automatic setup of services
- Symbolic linking of dotfiles
- Portable scripts (work regardless of repository location)
- Separate package lists for official repositories and AUR
- Organized Hyprland configuration using Lua modules

---

## Repository Structure

```text
.
├── aur.txt
├── dotfiles
│   ├── NetworkManager
│   │   └── conf.d
│   │       └── default-wifi-powersave-off.conf
│   ├── earlyoom
│   │   └── earlyoom
│   ├── fastfetch
│   │   └── config.jsonc
│   ├── fuzzel
│   │   └── fuzzel.ini
│   ├── gtk-3.0
│   │   └── settings.ini
│   ├── gtk-4.0
│   │   └── settings.ini
│   ├── hypr
│   │   ├── avatar.png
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
│   │   └── systemd-pcrphase.service.d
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

### Desktop

- Hyprland
- Hypridle
- Hyprlock
- Hyprpaper
- Hyprsunset
- Waybar
- Sway Notification Center (`swaync`)
- Wlogout
- Fuzzel

### Applications

- Kitty
- Fastfetch
- MPV
- Zathura

### Local Scripts

#### `~/.local/bin`

- `alarm-manager`
- `alarm-runner`
- `brightness-control.sh` (OSD brightness feedback)
- `clipboard-menu.sh` (Fuzzel clipboard manager with clear history)
- `hibernate.sh`
- `volume-control.sh` (OSD volume feedback)
- `waybar` (Hyprland Lua IPC bridge wrapper)

#### `~/.local/share`

- Power Menu
- WiFi Menu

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
