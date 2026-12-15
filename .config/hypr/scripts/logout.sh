#!/bin/sh
# SUPER + M: ask before ending the session. Cancel is preselected; Esc also cancels.
choice=$(printf 'Cancel\nLog out\n' | rofi -dmenu -i -no-custom -p "Log out?" \
    -theme ~/.config/rofi/Powermenu/Powermenu.rasi -theme-str 'listview { lines: 2; }')
[ "$choice" = "Log out" ] && hyprctl dispatch 'hl.dsp.exit()'
