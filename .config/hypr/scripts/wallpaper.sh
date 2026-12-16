#!/bin/sh
# Shows the wallpaper at login (started by modules/autostart.lua).
state="$HOME/.local/state/quickshell"
dir="$HOME/.config/hypr/Wallpaper"

w=$(cat "$state/wallpaper" 2>/dev/null)
[ -f "$w" ] || w="$dir/1.jpg"
[ -f "$w" ] || w=$(find "$dir" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort -V | head -n1)

awww-daemon &
[ -f "$w" ] || exit 0

# the lock screen uses this link as its background (hyprlock.conf)
mkdir -p "$state"
ln -sfn "$w" "$state/wallpaper-current"

sleep 1
awww img "$w" --transition-type grow --transition-pos center --transition-duration 2 --transition-fps 165
