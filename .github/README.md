<div align="center">

# Hyprland Dotfiles

A Catppuccin Mocha desktop for Arch Linux, built on Hyprland and Quickshell

![Arch Linux](https://img.shields.io/badge/Arch_Linux-1e1e2e?style=for-the-badge&logo=archlinux&logoColor=89b4fa)
![Hyprland](https://img.shields.io/badge/Hyprland-1e1e2e?style=for-the-badge&logo=hyprland&logoColor=94e2d5)
![Quickshell](https://img.shields.io/badge/Quickshell-1e1e2e?style=for-the-badge&logo=qt&logoColor=a6e3a1)
![Catppuccin Mocha](https://img.shields.io/badge/Catppuccin-Mocha-cba6f7?style=for-the-badge&labelColor=1e1e2e)

[Features](#features) • [Installation](#installation) • [Keybindings](#keybindings) • [Configuration](#configuration) • [Dependencies](#dependencies)

</div>

<!-- Screenshot: save one as assets/screenshot.png, then remove this comment.
<div align="center"><img src="assets/screenshot.png" alt="Desktop screenshot" width="900"></div>
-->

## Features

- **Bar:** two styles, `Type-1` at the bottom and `Type-2` at the top, switchable while running
- **Dashboard:** quick toggles, volume sliders, system usage, calendar, media controls and notification history
- **App launcher:** Caelestia-style, sorted by how often you open each app. Search still works when you type with the Korean layout on
- **Notifications:** built into Quickshell, with do not disturb
- **Settings window:** pick the wallpaper, bar style, clock format and bar modules
- **Lock screen:** hyprlock, using the current wallpaper
- **Korean input:** fcitx5 with a language indicator on the bar
- **Modular config:** Hyprland settings in Lua, one file per topic

## Overview

| | |
|---|---|
| **OS** | Arch Linux |
| **Compositor** | Hyprland (Lua config) |
| **Shell UI** | Quickshell |
| **Terminal** | kitty |
| **Shell** | zsh + Oh My Zsh |
| **File manager** | Dolphin |
| **Lock screen** | hyprlock |
| **Wallpaper** | awww |
| **Input method** | fcitx5 (Hangul) |
| **Colors** | Catppuccin Mocha |
| **Font** | JetBrainsMono Nerd Font |

## Installation

On Arch Linux, as your normal user:

```bash
git clone https://github.com/xzutll/dots.git
cd dots
./install.sh
```

Then reboot and choose Hyprland on the login screen.

The script:

- updates the system and installs the missing packages
- copies the config files into your home folder. Files that would be overwritten are moved to `~/.dots-backup` first
- installs Oh My Zsh and sets zsh as the login shell
- enables NetworkManager and the login screen (SDDM), unless you already use something else for them

Monitors and NVIDIA settings are detected when Hyprland starts, so nothing needs to be edited.

To update later, run `git pull && ./install.sh --config-only`. Your own changes to these files are moved to the backup folder too.

<details>
<summary>NVIDIA graphics</summary>

The script does not install a graphics driver. For Turing (GTX 16 / RTX 20) or newer cards with the standard `linux` kernel:

```bash
sudo pacman -S --needed nvidia-open nvidia-utils libva-nvidia-driver
```

Kernel parameters: `nvidia_drm.modeset=1 nvidia_drm.fbdev=1`

</details>

<details>
<summary>Optional changes</summary>

- **Monitors:** each one runs at its highest resolution and refresh rate. To set one yourself, see `~/.config/hypr/modules/monitors.lua`
- **Wallpapers:** put your images in `~/.config/hypr/Wallpaper` and pick one in the settings window
- **Profile picture:** save it as `~/.face`
- **Lock screen font:** `otf-apple-sf-pro` from the AUR. The script installs it if you have `paru` or `yay`

</details>

## Keybindings

| Keys | Action |
|---|---|
| <kbd>Super</kbd> + <kbd>Q</kbd> | Terminal |
| <kbd>Super</kbd> + <kbd>E</kbd> | File manager |
| <kbd>Super</kbd> + <kbd>R</kbd> | App launcher |
| <kbd>Super</kbd> + <kbd>Tab</kbd> | Dashboard |
| <kbd>Super</kbd> + <kbd>N</kbd> | Do not disturb |
| <kbd>Super</kbd> + <kbd>L</kbd> | Lock the screen |
| <kbd>Super</kbd> + <kbd>M</kbd> | Log out (asks first) |
| <kbd>Print</kbd> | Screenshot a region and edit it |
| <kbd>Super</kbd> + <kbd>Print</kbd> | Screenshot a region to the clipboard |

<details>
<summary><b>Windows and workspaces</b></summary>

| Keys | Action |
|---|---|
| <kbd>Super</kbd> + <kbd>C</kbd> | Close the window |
| <kbd>Super</kbd> + <kbd>F</kbd> | Fullscreen |
| <kbd>Super</kbd> + <kbd>V</kbd> | Toggle floating |
| <kbd>Super</kbd> + <kbd>P</kbd> | Pseudo-tiling |
| <kbd>Super</kbd> + <kbd>J</kbd> | Toggle the split direction |
| <kbd>Super</kbd> + arrows | Move focus |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + arrows | Move the window |
| <kbd>Super</kbd> + <kbd>Ctrl</kbd> + arrows | Resize the window |
| <kbd>Super</kbd> + left / right drag | Move / resize with the mouse |
| <kbd>Super</kbd> + <kbd>1</kbd>–<kbd>0</kbd> | Go to workspace 1–10 |
| <kbd>Super</kbd> + <kbd>A</kbd> / <kbd>D</kbd> | Previous / next workspace |
| <kbd>Super</kbd> + <kbd>S</kbd> | Special workspace |
| <kbd>Super</kbd> + scroll | Switch between open workspaces |

Add <kbd>Shift</kbd> to <kbd>1</kbd>–<kbd>0</kbd>, <kbd>A</kbd>, <kbd>D</kbd> or <kbd>S</kbd> to move the active window there.

</details>

All of them are in `~/.config/hypr/modules/keybinds.lua`.

## Configuration

```text
~/.config
├── hypr
│   ├── hyprland.lua        # loads the modules below
│   ├── hyprlock.conf       # lock screen
│   ├── modules
│   │   ├── monitors.lua    # resolution, refresh rate
│   │   ├── env.lua         # environment variables
│   │   ├── autostart.lua   # programs started at login
│   │   ├── appearance.lua  # gaps, rounding, opacity, blur
│   │   ├── animations.lua  # curves and speeds
│   │   ├── input.lua       # keyboard, mouse, gestures
│   │   ├── keybinds.lua    # keybindings
│   │   ├── programs.lua    # terminal, file manager, launcher
│   │   └── windowrules.lua # window rules
│   ├── scripts             # log out, wallpaper at login
│   └── Wallpaper           # wallpapers
├── quickshell              # bar, dashboard, launcher, notifications
├── kitty
├── fcitx5
├── qt6ct
└── gtk-3.0, gtk-4.0
```

Colors are in `quickshell/MenuTheme.qml` (dashboard, launcher, notifications) and `quickshell/Type1/Style.qml`, `quickshell/Type2/Style.qml` (bars).

Quickshell can also be controlled from a terminal:

```bash
qs ipc call bar set Type-2                  # switch the bar style
qs ipc call bar toggle                      # hide or show the bar
qs ipc call settings toggle                 # open the settings window
qs ipc call settings wallpaper <full-path>  # change the wallpaper
```

## Dependencies

What each package is for (`install.sh` installs them, except the NVIDIA and optional ones):

<details>
<summary><b>Session</b></summary>

| Package | Used for |
|---|---|
| `hyprland` | Compositor. The config is written in Lua (`hyprland.lua`), so a version with Lua config support is required (tested with 0.57.2) |
| `hyprlock` | Lock screen (`SUPER+L`, dashboard) |
| `hyprpolkitagent`, `polkit` | Admin password prompts |
| `xdg-desktop-portal-hyprland` | Screen sharing |
| `xdg-desktop-portal-gtk` | File picker dialogs |
| `sddm` | Login screen; also makes `~/.zprofile` load at login |

</details>

<details>
<summary><b>Bar, dashboard, launcher and notifications</b></summary>

| Package | Used for |
|---|---|
| `quickshell` | Bar, dashboard, notifications, launcher and settings window |
| `qt6-declarative`, `qt6-svg`, `qt6-wayland` | Qt modules Quickshell needs |
| `awww` | Wallpaper |
| `hyprland-guiutils` | Logout confirmation (`SUPER+M`); fallback launcher when Quickshell is not running. Installed with Hyprland |
| `libnotify` | Screenshot notification (`notify-send`) |
| `networkmanager` | Network status and Wi-Fi toggle (`nmcli`) |
| `iproute2` | Network module on the bar (`ip`) |
| `wlsunset` | Night light |
| `nvidia-utils` | GPU usage (`nvidia-smi`); hidden if not available |
| `fontconfig` | Finds a Korean font for the bar (`fc-list`, `fc-match`) |
| `procps-ng` | `pkill`, `pidof` |

</details>

<details>
<summary><b>Audio, brightness and screenshots</b></summary>

| Package | Used for |
|---|---|
| `pipewire`, `pipewire-pulse`, `wireplumber` | Audio and volume keys (`wpctl`) |
| `pavucontrol` | Opens when the volume module is clicked |
| `playerctl` | Play/pause, next and previous keys |
| `brightnessctl` | Brightness keys (only on devices with a backlight, such as laptops) |
| `grim`, `slurp` | Region screenshots |
| `swappy` | Edits the screenshot taken with `Print` |
| `wl-clipboard` | Copies screenshots to the clipboard, `SUPER+Print` (`wl-copy`) |

</details>

<details>
<summary><b>Apps and shell</b></summary>

| Package | Used for |
|---|---|
| `kitty` | Terminal (`SUPER+Q`); also runs terminal apps from the launcher |
| `dolphin` | File manager (`SUPER+E`) |
| `btop` | Opens when the CPU or RAM module is clicked |
| `zsh`, Oh My Zsh | Shell (theme `robbyrussell`, plugin `git`) |
| `git` | Managing the dotfiles |

</details>

<details>
<summary><b>Korean input</b></summary>

| Package | Used for |
|---|---|
| `fcitx5`, `fcitx5-hangul` | Korean input and the language indicator on the bar |
| `fcitx5-gtk`, `fcitx5-qt` | Input in GTK and Qt apps |
| `fcitx5-configtool` | Settings window |

</details>

<details>
<summary><b>Theming</b></summary>

| Package | Used for |
|---|---|
| `qt6ct` | Qt app theme. Without it, file names in Dolphin show in black |
| `adw-gtk-theme` | GTK theme. The links in `~/.config/gtk-4.0` point to this package |
| `breeze-icons` | Qt app icons (`breeze-dark`) |
| `adwaita-icon-theme`, `adwaita-cursors` | Icons for GTK and Quickshell, cursor |
| `glib2`, `gsettings-desktop-schemas` | Dark mode setting (`gsettings`) |

</details>

<details>
<summary><b>Fonts</b></summary>

| Font | Package | Used for |
|---|---|---|
| JetBrainsMono Nerd Font | `ttf-jetbrains-mono-nerd` | Bar, menus, kitty |
| Material Symbols Rounded | `ttf-material-symbols-variable` | Dashboard icons. Without it, icons show up as text |
| SF Pro Display / Text | `otf-apple-sf-pro` (AUR) | Lock screen |
| Noto Sans | `noto-fonts` | Qt apps |
| Noto Sans CJK | `noto-fonts-cjk` | Korean text |
| Noto Color Emoji | `noto-fonts-emoji` | Emoji |
| Adwaita Sans | `adwaita-fonts` | GTK apps |

</details>

<details>
<summary><b>NVIDIA</b></summary>

| Package | Used for |
|---|---|
| `nvidia-open`, `nvidia-utils` | Driver. Kernel parameters: `nvidia_drm.modeset=1 nvidia_drm.fbdev=1` |
| `libva-nvidia-driver` | Hardware video acceleration |

</details>

### Optional

| Package | When you need it |
|---|---|
| `bluez`, `bluez-utils` | Bluetooth toggle on the dashboard, if you have a Bluetooth adapter. Then run `sudo systemctl enable --now bluetooth` |
| `cuda` | Only if you use CUDA; `.zshrc` sets its path when it is installed |

## Credits

- [Hyprland](https://github.com/hyprwm/Hyprland) and [Quickshell](https://quickshell.org)
- [Caelestia](https://github.com/caelestia-dots/shell): launcher design
- [yahr-quickshell](https://github.com/bgibson72/yahr-quickshell): settings window layout
- [Catppuccin](https://github.com/catppuccin/catppuccin): color palette
