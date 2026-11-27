#!/usr/bin/env bash
set -euo pipefail

CONFIG_DIR="$HOME/.config/waybar"
REVEAL_CONFIG="$CONFIG_DIR/reveal-config.jsonc"
WATCHER_SCRIPT="$CONFIG_DIR/scripts/edge-reveal.py"
PID_FILE="${XDG_RUNTIME_DIR:-/tmp}/waybar-edge-reveal-${UID}.pid"

watcher_pid() {
    local pid command_line
    [[ -f "$PID_FILE" ]] || return 1
    read -r pid < "$PID_FILE"
    [[ "$pid" =~ ^[0-9]+$ ]] || return 1
    [[ -d "/proc/$pid" ]] || return 1
    [[ -r "/proc/$pid/cmdline" ]] || return 1
    command_line=$(tr '\0' ' ' < "/proc/$pid/cmdline")
    [[ "$command_line" == *"$WATCHER_SCRIPT"* ]] || return 1
    printf '%s\n' "$pid"
}

main_waybar_pid() {
    local pid command_line
    while read -r pid; do
        [[ -r "/proc/$pid/cmdline" ]] || continue
        command_line=$(tr '\0' ' ' < "/proc/$pid/cmdline")
        if [[ "$command_line" != *"$REVEAL_CONFIG"* ]]; then
            printf '%s\n' "$pid"
            return 0
        fi
    done < <(pgrep -x waybar || true)
    return 1
}

hide_bar() {
    local pid
    if watcher_pid >/dev/null; then
        return 0
    fi
    pid=$(main_waybar_pid) || {
        printf 'No se encontró la instancia principal de Waybar.\n' >&2
        return 1
    }
    kill -USR1 "$pid"
    python3 "$WATCHER_SCRIPT" &
    printf '%s\n' "$!" > "$PID_FILE"
}

show_bar() {
    local pid watcher
    watcher=$(watcher_pid) || {
        rm -f "$PID_FILE"
        return 0
    }
    pid=$(main_waybar_pid) || {
        printf 'No se encontró la instancia principal de Waybar.\n' >&2
        return 1
    }
    kill -USR1 "$pid"
    kill "$watcher"
    rm -f "$PID_FILE"
}

case "${1:-toggle}" in
    hide)
        hide_bar
        ;;
    show)
        show_bar
        ;;
    toggle)
        if watcher_pid >/dev/null; then
            show_bar
        else
            hide_bar
        fi
        ;;
    *)
        printf 'Uso: %s [hide|show|toggle]\n' "$0" >&2
        exit 2
        ;;
esac
