#!/usr/bin/env bash
# Usage: launch.sh [start|restart|stop|toggle|reload|status]

set -uo pipefail

WAYBAR_DIR="$HOME/.config/hypr/waybar/Type-2"
CONFIG="$WAYBAR_DIR/config.jsonc"
STYLE="$WAYBAR_DIR/style.css"
LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/waybar"
LOG_FILE="$LOG_DIR/waybar.log"

log() { printf '[waybar-launch] %s\n' "$*" >&2; }

is_running() { pgrep -x waybar >/dev/null 2>&1; }

check_env() {
  if ! command -v waybar >/dev/null 2>&1; then
    log "waybar가 설치되어 있지 않아요: sudo pacman -S waybar"
    exit 1
  fi
  if [[ -z "${WAYLAND_DISPLAY:-}" ]]; then
    log "WAYLAND_DISPLAY가 비어 있어요. Hyprland 세션 안에서 실행하세요."
    exit 1
  fi
  [[ -f "$CONFIG" ]] || {
    log "설정 파일 없음: $CONFIG"; exit 1
  }
  [[ -f "$STYLE" ]] || {
    log "스타일 파일 없음: $STYLE"; exit 1
  }
}

stop_waybar() {
  is_running || return 0
  pkill -x waybar
  for _ in $(seq 1 20); do
    is_running || return 0
    sleep 0.1
  done
  log "정상 종료가 안 돼서 강제 종료해요."
  pkill -9 -x waybar
  sleep 0.2
}

start_waybar() {
  check_env
  mkdir -p "$LOG_DIR"
  [[ -f "$LOG_FILE" ]] && mv -f "$LOG_FILE" "$LOG_FILE.old"
  setsid -f waybar -c "$CONFIG" -s "$STYLE" >"$LOG_FILE" 2>&1 </dev/null
  sleep 0.5
  if is_running; then
    log "실행됨 (로그: $LOG_FILE)"
  else
    log "실행 실패. 로그 확인: $LOG_FILE"
    tail -n 20 "$LOG_FILE" >&2
    exit 1
  fi
}

case "${1:-restart}" in
start)
  if is_running; then log "이미 실행 중이에요."; else start_waybar; fi
  ;;
restart)
  stop_waybar
  start_waybar
  ;;
stop)
  stop_waybar
  log "종료됨"
  ;;
toggle)
  if is_running; then pkill -SIGUSR1 -x waybar; else start_waybar; fi
  ;;
reload)
  if is_running; then
    pkill -SIGUSR2 -x waybar
    log "리로드 신호 보냄"
  else start_waybar; fi
  ;;
status)
  if is_running; then
    log "실행 중 (PID: $(pgrep -x waybar | tr '\n' ' '))"
  else
    log "실행 중 아님"
    exit 1
  fi
  ;;
*)
  echo "사용법: $(basename "$0") [start|restart|stop|toggle|reload|status]" >&2
  exit 2
  ;;
esac
