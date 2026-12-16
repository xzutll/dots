# Hyprland 설정 의존성

`~/.config`의 Hyprland 설정(Hyprland, Quickshell, 잠금 화면, 런처, 터미널, 한글 입력, 테마)을 쓰는 데 필요한 것들.
설정 파일이 실제로 부르는 명령, 폰트, 테마를 Arch Linux 패키지와 맞춰 본 목록. (확인: 2026-12-16)

## 1. 한 번에 설치

공식 저장소:

```bash
sudo pacman -S --needed \
  hyprland hyprlock hyprpolkitagent xdg-desktop-portal-hyprland xdg-desktop-portal-gtk sddm polkit \
  quickshell qt6-declarative qt6-svg qt6-wayland awww rofi libnotify \
  networkmanager iproute2 pipewire pipewire-pulse wireplumber pavucontrol playerctl brightnessctl wlsunset \
  grim slurp swappy wl-clipboard \
  kitty btop dolphin zsh git \
  fcitx5 fcitx5-hangul fcitx5-gtk fcitx5-qt fcitx5-configtool \
  qt6ct adw-gtk-theme adwaita-icon-theme adwaita-cursors breeze-icons glib2 gsettings-desktop-schemas \
  ttf-jetbrains-mono-nerd ttf-material-symbols-variable noto-fonts noto-fonts-cjk noto-fonts-emoji adwaita-fonts \
  fontconfig procps-ng
```

NVIDIA 그래픽카드:

```bash
sudo pacman -S --needed nvidia-open nvidia-utils libva-nvidia-driver
```

AUR:

```bash
paru -S --needed otf-apple-sf-pro
```

Oh My Zsh (`.zshrc`가 불러옴, 패키지가 아니라 git으로 설치):

```bash
git clone https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh
```

## 2. 무엇에 쓰는지

### 세션

| 패키지 | 쓰는 곳 |
|---|---|
| `hyprland` | 컴포지터. 설정이 Lua(`hyprland.lua`)라서 Lua 설정을 지원하는 버전이 필요 (0.57.2에서 확인) |
| `hyprlock` | 잠금 화면 (`SUPER+L`, 대시보드) |
| `hyprpolkitagent`, `polkit` | 관리자 암호 창 |
| `xdg-desktop-portal-hyprland` | 화면 공유 |
| `xdg-desktop-portal-gtk` | 파일 선택 창 |
| `sddm` | 로그인 화면. `~/.zprofile`도 이때 읽힘 |

### 바, 대시보드, 런처, 알림

| 패키지 | 쓰는 곳 |
|---|---|
| `quickshell` | 바, 대시보드, 알림, 런처, 설정 창 전부 |
| `qt6-declarative`, `qt6-svg`, `qt6-wayland` | Quickshell 화면에 필요한 Qt 모듈 |
| `awww` | 배경화면 |
| `rofi` | 로그아웃 확인(`SUPER+M`), Quickshell이 꺼졌을 때 런처 |
| `libnotify` | 스크린샷 알림 (`notify-send`) |
| `networkmanager` | 네트워크 상태, Wi-Fi 토글 (`nmcli`) |
| `iproute2` | 바의 네트워크 모듈 (`ip`) |
| `wlsunset` | 야간 모드 |
| `nvidia-utils` | GPU 사용량 (`nvidia-smi`), 없으면 숨겨짐 |
| `fontconfig` | 바의 한글 폰트 찾기 (`fc-list`, `fc-match`) |
| `procps-ng` | `pkill`, `pidof` |

### 소리, 밝기, 스크린샷

| 패키지 | 쓰는 곳 |
|---|---|
| `pipewire`, `pipewire-pulse`, `wireplumber` | 소리, 볼륨 키 (`wpctl`) |
| `pavucontrol` | 바의 볼륨 클릭 |
| `playerctl` | 재생 / 다음 / 이전 키 |
| `brightnessctl` | 밝기 키 (노트북처럼 백라이트가 있을 때만) |
| `grim`, `slurp` | 영역 스크린샷 |
| `swappy` | `Print` 키로 찍은 뒤 편집 |
| `wl-clipboard` | `SUPER+Print`, 클립보드로 복사 (`wl-copy`) |

### 앱과 셸

| 패키지 | 쓰는 곳 |
|---|---|
| `kitty` | 터미널 (`SUPER+Q`), 런처의 터미널 앱 |
| `dolphin` | 파일 관리자 (`SUPER+E`) |
| `btop` | 바의 CPU / RAM 클릭 |
| `zsh`, Oh My Zsh | 셸 (테마 `robbyrussell`, 플러그인 `git`) |
| `git` | 설정 저장소 (`dots` 명령) |

### 한글 입력

| 패키지 | 쓰는 곳 |
|---|---|
| `fcitx5`, `fcitx5-hangul` | 한글 입력, 바의 한/영 표시 |
| `fcitx5-gtk`, `fcitx5-qt` | GTK / Qt 앱에서 입력 |
| `fcitx5-configtool` | 설정 창 |

### 테마

| 패키지 | 쓰는 곳 |
|---|---|
| `qt6ct` | Qt 앱 테마. 없으면 Dolphin 파일 이름이 검게 나옴 |
| `adw-gtk-theme` | GTK 테마. `~/.config/gtk-4.0`의 링크도 이 패키지를 가리킴 |
| `breeze-icons` | Qt 앱 아이콘 (`breeze-dark`) |
| `adwaita-icon-theme`, `adwaita-cursors` | GTK와 Quickshell 아이콘, 커서 |
| `glib2`, `gsettings-desktop-schemas` | 다크 모드 설정 (`gsettings`) |

### 폰트

| 폰트 | 패키지 | 쓰는 곳 |
|---|---|---|
| JetBrainsMono Nerd Font | `ttf-jetbrains-mono-nerd` | 바, 메뉴, kitty, rofi |
| Material Symbols Rounded | `ttf-material-symbols-variable` | 대시보드 아이콘. 없으면 아이콘이 글자로 나옴 |
| SF Pro Display / Text | `otf-apple-sf-pro` (AUR) | 잠금 화면 |
| Noto Sans | `noto-fonts` | Qt 앱 |
| Noto Sans CJK | `noto-fonts-cjk` | 한글 |
| Noto Color Emoji | `noto-fonts-emoji` | 이모지 |
| Adwaita Sans | `adwaita-fonts` | GTK 앱 |

### NVIDIA

| 패키지 | 쓰는 곳 |
|---|---|
| `nvidia-open`, `nvidia-utils` | 드라이버. 커널 옵션은 `nvidia_drm.modeset=1 nvidia_drm.fbdev=1` |
| `libva-nvidia-driver` | 영상 하드웨어 가속 |

NVIDIA가 아니면 이 패키지는 빼고 `~/.config/hypr/modules/env.lua`에서 `LIBVA_DRIVER_NAME`과 `__GLX_VENDOR_LIBRARY_NAME`도 지우기.

## 3. 선택

| 패키지 | 언제 필요한지 |
|---|---|
| `bluez`, `bluez-utils` | 대시보드의 블루투스 토글. 블루투스 어댑터가 있을 때만. 설치 후 `sudo systemctl enable --now bluetooth` |
| `waybar`, `dunst` | 예전 바(`~/.config/hypr/waybar`)로 돌아갈 때만 |
| `cuda` | `.zshrc`에 경로가 있음. CUDA를 쓸 때만 |

## 4. 패키지 말고 필요한 것

- 서비스: `sudo systemctl enable NetworkManager sddm`
- 로케일: `en_US.UTF-8` (잠금 화면 날짜), `ko_KR.UTF-8`
- 배경화면: `~/.config/hypr/Wallpaper`. dotfiles 저장소에 없어서 따로 백업해야 함. `1.jpg`가 기본값
- 모니터: 이름과 해상도가 `DP-1`, 1920x1080, 165Hz로 고정. 다른 컴퓨터에서는 `~/.config/hypr/modules/monitors.lua`와 `hyprlock.conf`를 고치기

## 5. 빠진 것 확인

아무것도 안 나오면 전부 설치된 것.

```bash
pacman -T hyprland hyprlock hyprpolkitagent xdg-desktop-portal-hyprland xdg-desktop-portal-gtk sddm polkit \
  quickshell qt6-declarative qt6-svg qt6-wayland awww rofi libnotify \
  networkmanager iproute2 pipewire pipewire-pulse wireplumber pavucontrol playerctl brightnessctl wlsunset \
  grim slurp swappy wl-clipboard kitty btop dolphin zsh git \
  fcitx5 fcitx5-hangul fcitx5-gtk fcitx5-qt fcitx5-configtool \
  qt6ct adw-gtk-theme adwaita-icon-theme adwaita-cursors breeze-icons glib2 gsettings-desktop-schemas \
  ttf-jetbrains-mono-nerd ttf-material-symbols-variable noto-fonts noto-fonts-cjk noto-fonts-emoji adwaita-fonts \
  fontconfig procps-ng nvidia-open nvidia-utils libva-nvidia-driver otf-apple-sf-pro
```

`ttf-material-symbols-variable`이 나와도 폰트를 `~/.local/share/fonts`에 직접 넣어 두었다면 괜찮음
(`fc-list | grep "Material Symbols Rounded"`로 확인).
