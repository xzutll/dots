#!/bin/sh
# Starts sway with the environment hyprland.lua set via hl.env().
# Sway has no `env` config command, so the variables must exist before it starts.

: "${XDG_CURRENT_DESKTOP:=sway}"
: "${XDG_SESSION_DESKTOP:=sway}"
export XDG_CURRENT_DESKTOP XDG_SESSION_DESKTOP
export XDG_SESSION_TYPE=wayland

# from hyprland.lua
export LIBVA_DRIVER_NAME=nvidia
export __GLX_VENDOR_LIBRARY_NAME=nvidia
export QT_QPA_PLATFORMTHEME=qt6ct
export QT_IM_MODULE=fcitx
export XMODIFIERS=@im=fcitx
export SDL_IM_MODULE=fcitx

# NVIDIA troubleshooting: uncomment if you get flicker or a missing cursor.
# export WLR_RENDERER=vulkan
# export WLR_NO_HARDWARE_CURSORS=1

# Sway refuses to run on the proprietary NVIDIA driver without this flag.
exec sway --unsupported-gpu "$@"
