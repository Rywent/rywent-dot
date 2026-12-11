#!/usr/bin/env bash
set -euo pipefail

SETTINGS="$HOME/.local/bin/rywent-settings.sh"
CONFIG_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/rywent/settings.conf"
REPO_DIR="${RYWENT_DOT_DIR:-$HOME/rywent-dot}"

"$SETTINGS" --init
# shellcheck disable=SC1090
source "$CONFIG_FILE"
[[ ! -r "$REPO_DIR/setting.sh" ]] || source "$REPO_DIR/setting.sh"

format_timeout() {
    case "$1" in
        60) echo "1 min" ;;
        300) echo "5 min" ;;
        600) echo "10 min" ;;
        900) echo "15 min" ;;
        1200) echo "20 min" ;;
        1800) echo "30 min" ;;
        3600) echo "1 hour" ;;
        7200) echo "2 hours" ;;
        *) echo "${1}s" ;;
    esac
}

choose_timeout() {
    local title="$1" key="$2" current="$3" choice value
    choice="$(printf '%s\n' \
        '1 minute' \
        '5 minutes' \
        '10 minutes' \
        '15 minutes' \
        '20 minutes' \
        '30 minutes' \
        '1 hour' \
        '2 hours' | rofi -dmenu -i -p "$title")" || return 0

    case "$choice" in
        '1 minute') value=60 ;;
        '5 minutes') value=300 ;;
        '10 minutes') value=600 ;;
        '15 minutes') value=900 ;;
        '20 minutes') value=1200 ;;
        '30 minutes') value=1800 ;;
        '1 hour') value=3600 ;;
        '2 hours') value=7200 ;;
        *) return 0 ;;
    esac
    "$SETTINGS" --set "$key" "$value"
}

idle_state() {
    if [[ "$("$SETTINGS" --idle-switch-state "$1")" == true ]]; then
        printf '%s\n' ON
    else
        printf '%s\n' OFF
    fi
}

toggle_idle() {
    local next=true
    [[ "$("$SETTINGS" --idle-switch-state "$1")" == true ]] && next=false
    "$SETTINGS" --set-idle-switch "$1" "$next"
}

items=("󰒲  Automatic Suspend ($(idle_state suspend))")
if [[ "${RYWENT_HAS_BACKLIGHT:-true}" != false ]]; then
    items+=("󰔐  Automatic dimming ($(idle_state dim))"
        "󰔐  Dim screen ($(format_timeout "$RYWENT_IDLE_DIM_TIMEOUT"))")
fi

choice="$(printf '%s\n' "${items[@]}" \
    "󰖰  Automatic display off ($(idle_state display))" \
    "󰍹  Lock screen ($(format_timeout "$RYWENT_IDLE_LOCK_TIMEOUT"))" \
    "󰖰  Turn display off ($(format_timeout "$RYWENT_IDLE_DPMS_TIMEOUT"))" \
    "󰒲  Suspend timeout ($(format_timeout "$RYWENT_SUSPEND_TIMEOUT"))" \
    '󰑐  Reset Power & Idle defaults' \
    '󰏫  Edit Power & Idle settings' | rofi -dmenu -i -p 'Power & Idle')" || exit 0

case "$choice" in
    *'Automatic Suspend'*)
        toggle_idle suspend
        ;;
    *'Automatic dimming'*)
        toggle_idle dim
        ;;
    *'Automatic display off'*)
        toggle_idle display
        ;;
    *'Dim screen'*)
        choose_timeout 'Dim screen' RYWENT_IDLE_DIM_TIMEOUT "$RYWENT_IDLE_DIM_TIMEOUT"
        ;;
    *'Lock screen'*)
        choose_timeout 'Lock screen' RYWENT_IDLE_LOCK_TIMEOUT "$RYWENT_IDLE_LOCK_TIMEOUT"
        ;;
    *'Turn display off'*)
        choose_timeout 'Turn display off' RYWENT_IDLE_DPMS_TIMEOUT "$RYWENT_IDLE_DPMS_TIMEOUT"
        ;;
    *'Suspend timeout'*)
        choose_timeout 'Suspend timeout' RYWENT_SUSPEND_TIMEOUT "$RYWENT_SUSPEND_TIMEOUT"
        ;;
    *'Reset Power & Idle defaults'*)
        "$SETTINGS" --reset-power
        ;;
    *'Edit Power & Idle settings'*)
        xdg-open "$CONFIG_FILE" >/dev/null 2>&1 &
        disown || true
        ;;
esac
