#!/usr/bin/env bash
im=$(fcitx5-remote -n 2>/dev/null)
case "$im" in
    hangul*) printf '{"alt":"ko","class":"ko","tooltip":"Input: Korean (Hangul) · click to switch"}\n' ;;
    *)       printf '{"alt":"en","class":"en","tooltip":"Input: English (US) · click to switch"}\n' ;;
esac
