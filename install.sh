#!/usr/bin/env bash
# Installs the packages and copies the config files into $HOME.
#   ./install.sh                  everything
#   ./install.sh --config-only    only copy the config files (after a git pull)
#   ./install.sh --yes            don't ask for confirmation
set -euo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
backup="$HOME/.dots-backup/$(date +%Y%m%d-%H%M%S)"

packages=(
  # session
  hyprland hyprlock hyprpolkitagent xdg-desktop-portal-hyprland xdg-desktop-portal-gtk sddm polkit
  # bar, dashboard, launcher, notifications, wallpaper
  quickshell qt6-declarative qt6-svg qt6-wayland awww libnotify fontconfig procps-ng
  # network, audio, brightness, night light
  networkmanager iproute2 pipewire pipewire-pulse wireplumber pavucontrol playerctl brightnessctl wlsunset
  # screenshots
  grim slurp swappy wl-clipboard
  # apps and shell
  kitty btop dolphin zsh git
  # Korean input
  fcitx5 fcitx5-hangul fcitx5-gtk fcitx5-qt fcitx5-configtool
  # theme
  qt6ct adw-gtk-theme adwaita-icon-theme adwaita-cursors breeze-icons glib2 gsettings-desktop-schemas
  # fonts
  ttf-jetbrains-mono-nerd ttf-material-symbols-variable noto-fonts noto-fonts-cjk noto-fonts-emoji adwaita-fonts
)

info() { printf '\033[1;34m::\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31mxx\033[0m %s\n' "$*" >&2; exit 1; }

config_only=false
yes=false
for arg in "$@"; do
  case "$arg" in
    --config-only) config_only=true ;;
    -y|--yes) yes=true ;;
    -h|--help) sed -n '2,5s/^# \{0,1\}//p' "${BASH_SOURCE[0]}"; exit 0 ;;
    *) die "Unknown option: $arg (see --help)" ;;
  esac
done

[ "$(id -u)" -ne 0 ] || die "Run this as your normal user, not as root. It asks for sudo when needed."

same() {
  if [ -L "$1" ] || [ -L "$2" ]; then
    [ -L "$1" ] && [ -L "$2" ] && [ "$(readlink "$1")" = "$(readlink "$2")" ]
  else
    cmp -s "$1" "$2"
  fi
}

# Copies each file; one that is already there and differs is moved to $backup first.
copy_configs() {
  local rel dest copied=0 saved=0
  while IFS= read -r -d '' rel; do
    dest="$HOME/$rel"
    same "$repo/$rel" "$dest" && continue
    if [ -e "$dest" ] || [ -L "$dest" ]; then
      mkdir -p "$backup/$(dirname "$rel")"
      mv "$dest" "$backup/$rel"
      saved=$((saved + 1))
    fi
    mkdir -p "$(dirname "$dest")"
    cp -P --preserve=mode "$repo/$rel" "$dest"
    copied=$((copied + 1))
  done < <(cd "$repo" && find .config .zshrc .zprofile \( -type f -o -type l \) -print0)
  info "$copied config files copied"
  if [ "$saved" -gt 0 ]; then info "$saved old files moved to $backup"; fi
}

install_packages() {
  info "Installing packages"
  local opts=()
  if $yes; then opts+=(--noconfirm); fi
  # only what is missing; -T also accepts packages that provide one, such as quickshell-git
  local missing
  mapfile -t missing < <(pacman -T "${packages[@]}")
  sudo pacman -Syu --needed "${opts[@]}" "${missing[@]}"

  # hardware video decoding, only with the proprietary NVIDIA driver
  if pacman -Qq nvidia-utils >/dev/null 2>&1; then
    sudo pacman -S --needed "${opts[@]}" libva-nvidia-driver
  elif grep -qsx 0x10de /sys/class/drm/card*/device/vendor; then
    warn "NVIDIA card without the NVIDIA driver: see \"NVIDIA graphics\" in the README."
  fi

  # lock screen font (AUR); another font is used without it
  local helper
  for helper in paru yay; do
    if command -v "$helper" >/dev/null; then
      "$helper" -S --needed "${opts[@]}" otf-apple-sf-pro || warn "otf-apple-sf-pro was not installed; the lock screen uses another font."
      return
    fi
  done
  warn "No paru or yay: skipped otf-apple-sf-pro. The lock screen uses another font."
}

setup_shell() {
  if [ ! -e "$HOME/.oh-my-zsh" ]; then
    info "Installing Oh My Zsh"
    git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh" \
      || warn "Oh My Zsh was not installed; run this script again later."
  fi
  local user zsh
  user=$(id -un)
  zsh=$(command -v zsh)
  if [ "$(getent passwd "$user" | cut -d: -f7 | xargs -r basename)" != zsh ]; then
    info "Setting zsh as the login shell"
    sudo chsh -s "$zsh" "$user"
  fi
}

enable_services() {
  local other=()
  local s
  for s in systemd-networkd dhcpcd iwd; do
    if systemctl is-enabled --quiet "$s" 2>/dev/null; then other+=("$s"); fi
  done
  if systemctl is-enabled --quiet NetworkManager 2>/dev/null; then
    :
  elif [ "${#other[@]}" -gt 0 ]; then
    warn "Your network is run by ${other[*]}, so NetworkManager was not enabled. The Wi-Fi toggle needs it."
  else
    info "Enabling NetworkManager"
    sudo systemctl enable NetworkManager
  fi

  if [ -e /etc/systemd/system/display-manager.service ]; then
    info "Keeping the current login screen"
  else
    info "Enabling SDDM"
    sudo systemctl enable sddm
  fi
}

if ! $config_only; then
  command -v pacman >/dev/null || die "This script is for Arch Linux. To copy only the config files: ./install.sh --config-only"
  command -v sudo >/dev/null || die "sudo is required."
fi

if ! $yes; then
  if $config_only; then
    echo "This copies the config files into $HOME."
  else
    echo "This updates the system, installs the missing packages, copies the config files into $HOME,"
    echo "sets zsh as the login shell and enables the login screen (SDDM)."
  fi
  echo "Files that would be overwritten are moved to ~/.dots-backup first."
  read -rp "Continue? [y/N] " answer
  [[ "$answer" =~ ^[Yy]$ ]] || exit 1
fi

if ! $config_only; then install_packages; fi
copy_configs
if ! $config_only; then
  setup_shell
  enable_services
  info "Done. Reboot and choose Hyprland on the login screen."
else
  info "Done."
fi
