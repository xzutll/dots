#!/usr/bin/env bash
# Hyprland-style relative workspace by number ("-1" / "+1"), empty ones included.
#   workspace-rel.sh focus +1   go to workspace N+1
#   workspace-rel.sh move  -1   move the focused window to N-1 and follow it
set -euo pipefail

action=${1:?usage: workspace-rel.sh focus|move +1|-1}
delta=${2:?usage: workspace-rel.sh focus|move +1|-1}

current=$(swaymsg -r -t get_workspaces | python3 -c \
    'import json, sys; print(next(w["num"] for w in json.load(sys.stdin) if w["focused"]))')
target=$((current + delta))
((target >= 1)) || exit 0

case "$action" in
focus) swaymsg -q "workspace number $target" ;;
move)  swaymsg -q "move container to workspace number $target; workspace number $target" ;;
*)     echo "unknown action: $action" >&2; exit 2 ;;
esac
