#!/usr/bin/env bash
# Sway version of ~/.config/rofi/Powermenu/Powermenu.sh (same rofi theme).
# Differences: logout uses swaymsg, lock uses the sway copy of hyprlock.conf.

#options
lock="󰌾 Lock"
logout="󰍃 Logout"
reboot="󰜉 Reboot"
shutdown="󰐥 Shutdown"
suspend="󰤄 Suspend"

choice=$(printf '%s\n' "$lock" "$logout" "$reboot" "$shutdown" "$suspend" | rofi -dmenu -i \
	-p 󰐥 \
	-ml-row-up "" -ml-row-down "" \
	-theme ~/.config/rofi/Powermenu/Powermenu.rasi)

case "$choice" in
    *$lock)	hyprlock -c ~/.config/sway/hyprlock.conf ;;
    *$logout)	swaymsg exit ;;
    *$reboot)	systemctl reboot ;;
    *$shutdown) systemctl poweroff ;;
    *$suspend) systemctl suspend ;;
esac
