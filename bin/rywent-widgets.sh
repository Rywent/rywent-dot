#!/usr/bin/env bash

# Include Font Size Settings
[ -f "$HOME/rywent-dot/setting.sh" ] && source "$HOME/rywent-dot/setting.sh"

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
        cat <<'EOF'
Usage: rywent-widgets.sh [OPTION]
Open or clear the Rywent desktop widgets.

Options:
    --clear             Close all Rywent widget windows
    -h, --help          Show this help message
EOF
        exit 0
fi

need() { command -v "$1" >/dev/null 2>&1 || { echo "$1 is required"; exit 1; }; }

# Check dependencies
need kitty
need cava
need tty-clock
need lavat
need jq

# Main
RYWENT_CLOCK_FONT_SIZE=${RYWENT_CLOCK_FONT_SIZE:-10}
RYWENT_GENERAL_FONT_SIZE=${RYWENT_GENERAL_FONT_SIZE:-11}
RYWENT_TERMINAL_FONT_SIZE=${RYWENT_TERMINAL_FONT_SIZE:-14}

spawn() { ( setsid "$@" & ) >/dev/null 2>&1; }

clear() {
    PIDS=$(pgrep -f "rywent-cava|rywent-lavat|rywent-clock|rywent-cmd")

    for pid in $PIDS; do
        echo "Killing window with PID: $pid"
        kill -9 "$pid"
    done
}

cava() {
    spawn kitty --title "rywentcava" --class "rywent-cava" -o font_size=$RYWENT_GENERAL_FONT_SIZE sh -c "cava"
    sleep 0.2
}

lavat() {
    spawn kitty --title "rywentlavat" --class "rywent-lavat" -o font_size=$RYWENT_GENERAL_FONT_SIZE sh -c "lavat -c white -k white -r1"
    sleep 0.2
}

clock() {
    spawn kitty --title "rywentclock" --class "rywent-clock" -o font_size=$RYWENT_CLOCK_FONT_SIZE sh -c "tty-clock -c -C 7 -r -b"
    sleep 0.2
}

cmd() {
    spawn kitty --title "rywentcmd" --class "rywent-cmd" -o font_size=$RYWENT_TERMINAL_FONT_SIZE --hold fastfetch
    sleep 0.2
}


if [[ $1 == "--clear" ]]; then
    clear
    exit 0
fi

# Main

# Exec for Hyprland
if [[ $XDG_CURRENT_DESKTOP == "Hyprland" ]]; then
    MY_INFO=$(hyprctl activewindow -j)
    MY_ADDR=$(echo "$MY_INFO" | jq -r '.pid')
    LAYOUT=$(hyprctl activeworkspace -j | jq -r '.tiledLayout')
    
    clear
    sleep 0.1

        
    hyprctl eval "hl.dispatch(hl.dsp.window.float({ window = 'pid:${MY_ADDR}' }))"
    hyprctl eval "hl.dispatch(hl.dsp.window.resize({ x = 600, y = 300, window = 'pid:${MY_ADDR}' }))"

    if [[ $LAYOUT == "scrolling" ]]; then
        cmd
        clock
        hyprctl eval 'hl.dispatch(hl.dsp.focus({ window = "class:rywent-clock" }))'
        lavat
        hyprctl eval 'hl.dispatch(hl.dsp.focus({ window = "class:rywent-clock" }))'
        hyprctl eval 'hl.dispatch(hl.dsp.layout("consume"))'
        cava
        hyprctl eval 'hl.dispatch(hl.dsp.focus({ window = "class:rywent-clock" }))'
        hyprctl eval 'hl.dispatch(hl.dsp.layout("consume"))'
        hyprctl eval 'hl.dispatch(hl.dsp.focus({ window = "class:rywent-cmd" }))'
    elif [[ $LAYOUT == "dwindle" ]]; then
        clock
        cmd
        hyprctl eval 'hl.dispatch(hl.dsp.window.move({ direction = "left", window = "class:rywent-cmd" }))'
        hyprctl eval 'hl.dispatch(hl.dsp.focus({ window = "class:rywent-clock" }))'
        lavat
        hyprctl eval 'hl.dispatch(hl.dsp.window.move({ direction = "right", window = "class:rywent-lavat" }))'
        hyprctl eval 'hl.dispatch(hl.dsp.focus({ window = "class:rywent-lavat" }))'
        cava
        hyprctl eval 'hl.dispatch(hl.dsp.window.move({ direction = "right", window = "class:rywent-cava" }))'
        hyprctl eval 'hl.dispatch(hl.dsp.window.move({ direction = "up", window = "class:rywent-lavat" }))'
        hyprctl eval 'hl.dispatch(hl.dsp.focus({ window = "class:rywent-cmd" }))'
    elif [[ $LAYOUT == "master" ]]; then
        cava
        lavat
        clock
        cmd
        hyprctl eval 'hl.dispatch(hl.dsp.focus({ window = "class:rywent-cmd" }))'
    fi

    hyprctl eval "hl.dsp.exec_cmd('hyprctl keyword input:follow_mouse 1')"
    
    kill -9 $PPID
fi

# Exec for Niri
if [[ $XDG_CURRENT_DESKTOP == "niri" ]]; then
    clear
    sleep 0.1

    cmd

    clock

    lavat
    niri msg action focus-column-left
    niri msg action consume-window-into-column
    
    cava
    niri msg action focus-column-left
    niri msg action consume-window-into-column

    niri msg action focus-column-left

    kill -9 $PPID
fi

# Exec for Mango
if [[ $XDG_CURRENT_DESKTOP == "mango" ]]; then
    clear
    sleep 0.05

    get_client_id_by_appid() {
        local appid="$1"
        mmsg get all-clients | jq -r --arg a "$appid" '
          (.clients // []) | map(select(.appid == $a)) | last | (.id // empty)
        '
    }

    wait_client_id_by_appid() {
        local appid="$1"
        local i id
        for ((i=0; i<50; i++)); do
            id="$(get_client_id_by_appid "$appid")"
            [[ -n "$id" && "$id" != "null" ]] && { echo "$id"; return 0; }
            sleep 0.02
        done
        return 1
    }

    stack_id() {
        local id="$1"
        local dir="${2:-right}"
        [[ -n "$id" ]] && mmsg dispatch scroller_stack,"$dir" client,"$id" >/dev/null 2>&1
    }

    cmd
    cmd_id="$(wait_client_id_by_appid "rywent-cmd")"

    clock
    clock_id="$(wait_client_id_by_appid "rywent-clock")"

    lavat
    lavat_id="$(wait_client_id_by_appid "rywent-lavat")"
    stack_id "$lavat_id" "left"
    sleep 0.2

    cava
    cava_id="$(wait_client_id_by_appid "rywent-cava")"
    stack_id "$cava_id" "left"
    sleep 0.2

    kill -9 $PPID
fi

# Exec for Labwc
if [[ $XDG_CURRENT_DESKTOP == "labwc" ]]; then
    clear
    sleep 0.1

    cava
    clock
    cmd

    kill -9 $PPID
fi

echo "No supported window manager detected. Exiting."
