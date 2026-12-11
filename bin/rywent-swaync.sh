#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="${RYWENT_DOT_DIR:-$HOME/rywent-dot}"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/rywent/swaync"
CONFIG_FILE="$CONFIG_DIR/config.json"
STYLE_FILE="$CONFIG_DIR/style.css"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/rywent-dot"
RUNTIME_CONFIG="$STATE_DIR/swaync-config.json"
BACKUP_DIR="$STATE_DIR/backups"
BUILD_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/rywent-dot"
CALENDAR_BRIDGE="$BUILD_DIR/calendar-bridge.so"

build_calendar_bridge() {
    local source="$REPO_DIR/config/swaync/calendar-bridge.c"
    local task_rows="$REPO_DIR/config/swaync/task-rows.c" temporary gtk_flags
    [[ -s "$CALENDAR_BRIDGE" && "$CALENDAR_BRIDGE" -nt "$source" && "$CALENDAR_BRIDGE" -nt "$task_rows" ]] && return 0
    gtk_flags="$(pkg-config --cflags --libs 'gtk4 >= 4.20' gtk4-layer-shell-0 json-glib-1.0)" || return 1
    mkdir -p "$BUILD_DIR" || return 1
    temporary="$(mktemp "$BUILD_DIR/calendar-bridge.XXXXXX")" || return 1
    local -a flags
    read -r -a flags <<<"$gtk_flags"
    if ! cc -O2 -Wall -Wextra -Wno-unused-parameter -fPIC -shared \
        -o "$temporary" "$source" "$task_rows" "${flags[@]}" -ldl; then
        rm -f -- "$temporary"
        return 1
    fi
    mv -f -- "$temporary" "$CALENDAR_BRIDGE"
}

init() {
    mkdir -p "$CONFIG_DIR"
    if [[ ! -e "$CONFIG_FILE" ]]; then
        cp "$REPO_DIR/config/swaync/config.json" "$CONFIG_FILE"
    fi
    if [[ ! -e "$STYLE_FILE" ]]; then
        cp "$REPO_DIR/config/swaync/style.css" "$STYLE_FILE"
    fi
    "$HOME/.local/bin/rywent-dashboard.sh" --init
}

migrate_dashboard() {
    mkdir -p "$CONFIG_DIR" "$BACKUP_DIR"
    if [[ -f "$CONFIG_FILE" ]]; then
        backup="$BACKUP_DIR/swaync-config-$(date +%Y%m%d-%H%M%S).json"
        cp "$CONFIG_FILE" "$backup"
        printf 'backup: %s\n' "$backup"
    fi
    cp "$REPO_DIR/config/swaync/config.json" "$CONFIG_FILE"
    init
}

case "${1:---init}" in
    --init)
        init
        ;;
    --start)
        init
        export RYWENT_SWAYNC_FULL_HEIGHT=0
        if jq -e '."fit-to-screen" == true and ."layer-shell-cover-screen" == true
                  and ."control-center-exclusive-zone" == false' "$RUNTIME_CONFIG" >/dev/null; then
            export RYWENT_SWAYNC_FULL_HEIGHT=1
        fi
        if [[ "$RYWENT_SWAYNC_FULL_HEIGHT" == 1 ]] ||
            jq -e '.widgets | index("calendar#rywent-calendar") != null' "$RUNTIME_CONFIG" >/dev/null; then
            if [[ -x /usr/bin/ld.so ]] && build_calendar_bridge; then
                export RYWENT_CALENDAR_DATE
                RYWENT_CALENDAR_DATE="$(jq -r '.selected_date' "$STATE_DIR/dashboard.json")"
                export RYWENT_CALENDAR_COMMAND="$HOME/.local/bin/rywent-dashboard.sh"
                export RYWENT_TASK_STATE_DIR="$STATE_DIR"
                exec /usr/bin/ld.so --preload "$CALENDAR_BRIDGE" \
                    "$(command -v swaync)" -c "$RUNTIME_CONFIG" -s "$STYLE_FILE"
            fi
            printf '%s\n' 'Rywent dashboard: the local bridge needs cc, pkg-config, GTK 4.20, gtk4-layer-shell and JSON-GLib.' >&2
        fi
        exec swaync -c "$RUNTIME_CONFIG" -s "$STYLE_FILE"
        ;;
    --build-calendar-bridge)
        build_calendar_bridge
        ;;
    --reload)
        init
        swaync-client --reload-config --reload-css
        ;;
    --migrate-dashboard)
        migrate_dashboard
        ;;
    *)
        echo "Usage: $0 [--init|--start|--reload|--migrate-dashboard|--build-calendar-bridge]" >&2
        exit 2
        ;;
esac
