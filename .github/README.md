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

> [!WARNING]
> Back up your own `~/.config` first. The copy step overwrites files with the same name.

**1. Install the packages**

```bash
sudo pacman -S --needed \
  hyprland hyprlock hyprpolkitagent xdg-desktop-portal-hyprland xdg-desktop-portal-gtk sddm polkit \
  quickshell qt6-declarative qt6-svg qt6-wayland awww libnotify \
  networkmanager iproute2 pipewire pipewire-pulse wireplumber pavucontrol playerctl brightnessctl wlsunset \
  grim slurp swappy wl-clipboard \
  kitty btop dolphin zsh git \
  fcitx5 fcitx5-hangul fcitx5-gtk fcitx5-qt fcitx5-configtool \
  qt6ct adw-gtk-theme adwaita-icon-theme adwaita-cursors breeze-icons glib2 gsettings-desktop-schemas \
  ttf-jetbrains-mono-nerd ttf-material-symbols-variable noto-fonts noto-fonts-cjk noto-fonts-emoji adwaita-fonts \
  fontconfig procps-ng
```

```bash
paru -S --needed otf-apple-sf-pro
```

<details>
<summary>NVIDIA graphics</summary>

```bash
sudo pacman -S --needed nvidia-open nvidia-utils libva-nvidia-driver
```

Kernel parameters: `nvidia_drm.modeset=1 nvidia_drm.fbdev=1`

</details>

> [!NOTE]
> Without an NVIDIA card, remove `LIBVA_DRIVER_NAME` and `__GLX_VENDOR_LIBRARY_NAME` from `~/.config/hypr/modules/env.lua`.

**2. Install Oh My Zsh**

```bash
git clone https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh
```

**3. Copy the config files**

```bash
git clone https://github.com/xzutll/Dots.git
cd Dots
cp -r .config/. ~/.config/
cp .zshrc .zprofile ~/
```

**4. Adjust it to your machine**

- **Monitor:** it is set to `DP-1` at 1920x1080, 165 Hz. Change it in `~/.config/hypr/modules/monitors.lua` and `~/.config/hypr/hyprlock.conf`
- **Wallpapers:** none are included. Put your images in `~/.config/hypr/Wallpaper`; `1.jpg` is the default
- **Locales:** enable `en_US.UTF-8` (date on the lock screen) and `ko_KR.UTF-8`

**5. Enable the services, then reboot and choose Hyprland at login**

```bash
sudo systemctl enable NetworkManager sddm
```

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
│   └── Wallpaper           # your wallpapers (not included)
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

What each package is for:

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

Without an NVIDIA card, skip these packages and remove `LIBVA_DRIVER_NAME` and `__GLX_VENDOR_LIBRARY_NAME` from `~/.config/hypr/modules/env.lua`.

</details>

### Optional

| Package | When you need it |
|---|---|
| `bluez`, `bluez-utils` | Bluetooth toggle on the dashboard, if you have a Bluetooth adapter. Then run `sudo systemctl enable --now bluetooth` |
| `waybar`, `dunst` | Only to go back to the old bar (`~/.config/hypr/waybar`) |
| `cuda` | Only if you use CUDA; `.zshrc` sets its path |

### Check for missing packages

No output means everything is installed. Leave out the last line's NVIDIA packages if you don't need them.

```bash
pacman -T hyprland hyprlock hyprpolkitagent xdg-desktop-portal-hyprland xdg-desktop-portal-gtk sddm polkit \
  quickshell qt6-declarative qt6-svg qt6-wayland awww libnotify \
  networkmanager iproute2 pipewire pipewire-pulse wireplumber pavucontrol playerctl brightnessctl wlsunset \
  grim slurp swappy wl-clipboard kitty btop dolphin zsh git \
  fcitx5 fcitx5-hangul fcitx5-gtk fcitx5-qt fcitx5-configtool \
  qt6ct adw-gtk-theme adwaita-icon-theme adwaita-cursors breeze-icons glib2 gsettings-desktop-schemas \
  ttf-jetbrains-mono-nerd ttf-material-symbols-variable noto-fonts noto-fonts-cjk noto-fonts-emoji adwaita-fonts \
  fontconfig procps-ng nvidia-open nvidia-utils libva-nvidia-driver otf-apple-sf-pro
```

If `ttf-material-symbols-variable` is listed but you installed the font by hand, that is fine.

## Credits

- [Hyprland](https://github.com/hyprwm/Hyprland) and [Quickshell](https://quickshell.org)
- [Caelestia](https://github.com/caelestia-dots/shell): launcher design
- [yahr-quickshell](https://github.com/bgibson72/yahr-quickshell): settings window layout
- [Catppuccin](https://github.com/catppuccin/catppuccin): color palette
