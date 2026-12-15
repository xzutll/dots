#!/usr/bin/env bash
# Emits waybar JSON for dunst's paused state.
if [ "$(dunstctl is-paused 2>/dev/null)" = "true" ]; then
    printf '{"alt":"paused","class":"paused","tooltip":"Notifications paused"}\n'
else
    count=$(dunstctl count history 2>/dev/null || echo 0)
    printf '{"alt":"active","class":"active","tooltip":"Notifications on · %s in history"}\n' "$count"
fi
