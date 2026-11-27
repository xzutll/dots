#!/usr/bin/env bash
# Shows the current fcitx5 input method for waybar (icon picked via "alt").
im=$(fcitx5-remote -n 2>/dev/null)
case "$im" in
    hangul*) printf '{"alt":"ko","class":"ko","tooltip":"Input: Korean (Hangul) · click to switch"}\n' ;;
    *)       printf '{"alt":"en","class":"en","tooltip":"Input: English (US) · click to switch"}\n' ;;
esac
