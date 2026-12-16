#!/bin/sh
choice=$(hyprland-dialog --title "Log out?" --apptitle "Log out?" \
    --text "Open apps will be closed." --buttons "Cancel;Log out")
case "$choice" in
    "Log out"*) hyprctl dispatch 'hl.dsp.exit()' ;;
esac
