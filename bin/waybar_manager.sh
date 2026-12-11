#!/usr/bin/env bash

# Manage Waybar modes via symlinks, Rofi selection, and mode cycling.

# Include WAYBAR_MODE_USER
[ -f "$HOME/rywent-dot/setting.sh" ] && source "$HOME/rywent-dot/setting.sh"

WAYBAR_DIR="$HOME/.config/waybar"
USER_WAYBAR_DIR="$HOME/rywent-dot/config/waybar"
STATE_FILE="$HOME/.local/state/rywent_theme/waybar_current_mode"
RUNTIME_CONFIG="$HOME/.local/state/rywent_theme/waybar-runtime.json"
CURRENT_STATE="${RYWENT_WAYBAR_MODE_DEFAULT:-top}"
WAYBAR_MODES_DEAULT=("top" "neon" "island" "coredge" "full" "minimal" "left")

# WAYBAR_MODES_DEAULT + WAYBAR_MODE_USER
WAYBAR_MODES=("${WAYBAR_MODES_DEAULT[@]}" "${WAYBAR_MODE_USER[@]}")

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
        cat <<'EOF'
Usage: waybar_manager.sh [OPTION]
Select and manage the active Waybar mode.

Options:
    --cycle             Switch to the next Waybar mode
    --select            Select a Waybar mode with Rofi
    --reload            Reload Waybar
    --toggle            Toggle Waybar on or off
    -h, --help          Show this help message
EOF
        exit 0
fi

# Init state file if missing
if [[ -f "$STATE_FILE" ]]; then
    CURRENT_STATE=$(cat "$STATE_FILE")
else
    mkdir -p "$(dirname "$STATE_FILE")"
    echo "$CURRENT_STATE" > "$STATE_FILE"
fi

# Link selected mode files to main config directory
link_mode() {
    local mode="$1"
    local target_dir=""

    if [[ -d "$WAYBAR_DIR/$mode" ]]; then
        target_dir="$WAYBAR_DIR/$mode"
    elif [[ -d "$USER_WAYBAR_DIR/$mode" ]]; then
        target_dir="$USER_WAYBAR_DIR/$mode"
    else
        notify-send "Waybar Error" "Mode directory not found: $mode"
        exit 1
    fi

    ln -sf "$target_dir/config" "$WAYBAR_DIR/config"
    ln -sf "$target_dir/style.css" "$WAYBAR_DIR/style.css"
    echo "$mode" > "$STATE_FILE"
    CURRENT_STATE="$mode"
}
# Keep the selected mode editable. Generate a separate config only when the
# profile filters modules out of it.
prepare_waybar() {
    local temporary
    local -a filters=()

    if [[ ! -f "$WAYBAR_DIR/config" || ! -f "$WAYBAR_DIR/style.css" ]]; then
        link_mode "$CURRENT_STATE"
    fi
    bar_config="$WAYBAR_DIR/config"
    [[ "${RYWENT_HAS_BATTERY:-true}" != false ]] || filters+=(--hide battery)
    if [[ "${RYWENT_HAS_BACKLIGHT:-true}" == false ]]; then
        filters+=(--hide backlight --hide backlight/slider)
    fi
    [[ "${RYWENT_POWER_MANAGEMENT:-true}" != false ]] || filters+=(--hide power-profiles-daemon)
    (( ${#filters[@]} )) || return 0

    temporary="$(mktemp "$RUNTIME_CONFIG.XXXXXX")" || return 1
    if ! python3 "$HOME/rywent-dot/bin/rywent-waybar-profile.py" "$bar_config" "${filters[@]}" > "$temporary"; then
        rm -f -- "$temporary"
        notify-send 'Waybar' 'Could not apply the hardware profile. Check the active mode config.' || true
        return 1
    fi
    mv -f -- "$temporary" "$RUNTIME_CONFIG" || return 1
    bar_config="$RUNTIME_CONFIG"
}

# Dockbar is a separate Waybar process with its own -c argument.
main_waybar_pids() {
    local pid
    local -a arguments
    while IFS= read -r pid; do
        mapfile -d '' -t arguments 2>/dev/null < "/proc/$pid/cmdline" || continue
        case "${arguments[1]:-}" in
            '') printf '%s\n' "$pid" ;;
            -c|--config)
                case "${arguments[2]:-}" in
                    "$WAYBAR_DIR/config"|"$RUNTIME_CONFIG") printf '%s\n' "$pid" ;;
                esac
                ;;
        esac
    done < <(pgrep -u "$(id -u)" -x waybar)
}

start_waybar() {
    waybar -c "$bar_config" -s "$WAYBAR_DIR/style.css" &
}

restart_waybar() {
    prepare_waybar || return 1
    if [[ "$XDG_CURRENT_DESKTOP" == "niri" ]]; then
        if grep -q "1" /tmp/cava_underbar_status 2>/dev/null; then
            $HOME/.local/bin/cava_manager.sh --toggle
        fi
    fi

    local -a pids
    mapfile -t pids < <(main_waybar_pids)
    if (( ${#pids[@]} )); then
        kill -- "${pids[@]}"
        sleep 0.2
    fi

    start_waybar
}

# Toggle Waybar on or off.
toggle_waybar() {
    local -a pids
    mapfile -t pids < <(main_waybar_pids)
    if (( ${#pids[@]} )); then
        kill -- "${pids[@]}"
    else
        prepare_waybar && start_waybar
    fi
}

# Handle --reload argument.
if [[ "$1" == "--reload" ]]; then
    restart_waybar
    exit $?
fi

# Handle --toggle argument.
if [[ "$1" == "--toggle" ]]; then
    toggle_waybar
    exit 0
fi

# Handle --cycle argument to toggle through the MODES array
if [[ "$1" == "--cycle" ]]; then
    current_idx=-1
    for i in "${!WAYBAR_MODES[@]}"; do
        if [[ "${WAYBAR_MODES[$i]}" == "$CURRENT_STATE" ]]; then
            current_idx=$i
            break
        fi
    done

    # Calculate next mode index (if current not found, fallback to 0 which is "top")
    next_idx=$(( (current_idx + 1) % ${#WAYBAR_MODES[@]} ))
    next_mode="${WAYBAR_MODES[$next_idx]}"

    if [[ "$next_mode" != "$CURRENT_STATE" ]]; then
        link_mode "$next_mode"
        restart_waybar
    fi
    exit 0
fi

# Handle --select argument via Rofi
if [[ "$1" == "--select" ]]; then
    choice=$(printf "%s\n" "${WAYBAR_MODES[@]}" | rofi -dmenu -p "Waybar" -i -theme-str 'window {width: 25%; height: 40%;} entry { placeholder: " Select Mode"; }')
    [[ -z "$choice" ]] && exit 0

    if [[ "$choice" != "$CURRENT_STATE" ]]; then
        link_mode "$choice"
        restart_waybar
    fi
    exit 0
fi

# Ensure symlinks exist
if [[ ! -f "$WAYBAR_DIR/config" ]] || [[ ! -f "$WAYBAR_DIR/style.css" ]]; then
    link_mode "$CURRENT_STATE"
fi

# Auto-start the main bar even when Dockbar is already running.
if [[ -z "$(main_waybar_pids)" ]]; then
    prepare_waybar && start_waybar
fi
