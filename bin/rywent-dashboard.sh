#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="${RYWENT_DOT_DIR:-$HOME/rywent-dot}"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/rywent/swaync"
CONFIG_FILE="$CONFIG_DIR/config.json"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/rywent-dot"
RUNTIME_CONFIG="$STATE_DIR/swaync-config.json"
DASHBOARD_STATE="$STATE_DIR/dashboard.json"
TASKS="$HOME/.local/bin/rywent-tasks.sh"
TODAY="$(date +%F)"

init_files() {
    mkdir -p "$CONFIG_DIR" "$STATE_DIR"
    if [[ ! -e "$CONFIG_FILE" ]]; then
        cp "$REPO_DIR/config/swaync/config.json" "$CONFIG_FILE"
    fi
    "$TASKS" --init
    if [[ ! -s "$DASHBOARD_STATE" ]]; then
        jq -n --arg date "$TODAY" \
            '{selected_date: $date, tasks_collapsed: false}' > "$DASHBOARD_STATE"
    fi
    jq empty "$DASHBOARD_STATE" >/dev/null
}

write_state() {
    local date_value="$1" collapsed="$2" temporary
    temporary="$(mktemp "$STATE_DIR/dashboard.json.XXXXXX")"
    jq --arg date "$date_value" --argjson collapsed "$collapsed" \
        '.selected_date = $date | .tasks_collapsed = $collapsed' \
        "$DASHBOARD_STATE" > "$temporary"
    mv -f "$temporary" "$DASHBOARD_STATE"
}

reload_center() {
    timeout 2s swaync-client --reload-config >/dev/null 2>&1 || true
}

command_wrapper() {
    printf "sh -c '%s'" "$1"
}

settings_player() {
    local settings_file="${XDG_CONFIG_HOME:-$HOME/.config}/rywent/settings.conf"
    RYWENT_MPRIS_PLAYER="all"
    if [[ -f "$settings_file" ]]; then
        # shellcheck disable=SC1090
        source "$settings_file"
    fi
    printf '%s' "${RYWENT_MPRIS_PLAYER:-all}"
}

mpris_blacklist() {
    case "$(settings_player)" in
        spotify)
            jq -n '["Firefox", "Chromium", "Google Chrome", "mpv", "celluloid", "vlc", "VLC"]' ;;
        local)
            jq -n '["Spotify", "Firefox", "Chromium", "Google Chrome"]' ;;
        browser)
            jq -n '["Spotify", "mpv", "celluloid", "vlc", "VLC"]' ;;
        *)
            jq -n '[]' ;;
    esac
}

current_power_profile() {
    local profile
    if profile="$(powerprofilesctl get 2>/dev/null)"; then
        printf '%s\n' "$profile"
    elif command -v tlp-stat >/dev/null; then
        LC_ALL=C tlp-stat -s 2>/dev/null |
            awk -F '[=/]' '/^TLP profile[[:space:]]*=/ {gsub(/[[:space:]]/, "", $2); print $2}'
    fi
}

set_power_profile() {
    local profile="$1"
    case "$profile" in
        performance|balanced|power-saver) ;;
        *) return 2 ;;
    esac

    [[ "$(current_power_profile || true)" != "$profile" ]] || return 0
    if powerprofilesctl get >/dev/null 2>&1; then
        powerprofilesctl set "$profile"
    elif command -v tlp >/dev/null; then
        pkexec "$(command -v tlp)" "$profile"
    else
        return 1
    fi
}

render() (
    exec 9>"$STATE_DIR/dashboard-render.lock"
    flock -x 9
    load_dashboard_state
    [[ ! -r "$REPO_DIR/setting.sh" ]] || source "$REPO_DIR/setting.sh"
    local now task_count task_text task_actions task_list='[]' rows row_id row_done row_text
    local label command temporary profile idle_modes
    local backlight=true power_management=true
    [[ "${RYWENT_HAS_BACKLIGHT:-true}" != false ]] || backlight=false
    [[ "${RYWENT_POWER_MANAGEMENT:-true}" != false ]] || power_management=false
    now="$(LC_TIME=C date "+Today's %A %d %b, %H:%M:%S")"
    profile="$(current_power_profile || true)"
    idle_modes="$({ "$HOME/.local/bin/rywent-settings.sh" --show || true; } |
        jq -Rn '[inputs | capture("^(?<name>dim|display|suspend)_enabled=(?<value>[01])$")
                | {key: .name, value: (.value == "1")}] | from_entries')"

    task_count="$("$TASKS" --count "$selected")"
    task_text="Tasks for $(LC_TIME=C date -d "$selected" '+%d %B') ($task_count)"
    task_actions="$(jq -n \
        --arg add "$(command_wrapper "$HOME/.local/bin/rywent-dashboard.sh --add-task")" \
        --arg toggle "$(command_wrapper "$HOME/.local/bin/rywent-dashboard.sh --toggle-tasks")" \
        --arg expand_label "$([[ "$collapsed" == true ]] && echo '▸ Expand' || echo '▾ Collapse')" \
        '[
            {label: "＋ Add task", type: "normal", command: $add},
            {label: $expand_label, type: "normal", command: $toggle}
        ]')"

    if [[ "$collapsed" != true ]] && (( task_count > 0 )); then
        rows="$("$TASKS" --rows "$selected")"
        while IFS=$'\t' read -r row_id row_done row_text; do
            [[ -n "$row_id" ]] || continue
            if [[ "$row_done" == true ]]; then
                label="✓ $row_text"
            else
                label="☐ $row_text"
            fi
            command="$(command_wrapper "$HOME/.local/bin/rywent-dashboard.sh --toggle-task $row_id")"
            task_list="$(jq --arg label "$label" --arg command "$command" \
                '. + [{label: $label, type: "normal", command: $command}]' <<<"$task_list")"
        done <<< "$rows"
    fi

    temporary="$(mktemp "$RUNTIME_CONFIG.XXXXXX")"
    trap 'rm -f -- "$temporary"' EXIT
    jq --arg header "$now" \
        --arg tasks "$task_text" \
        --arg profile "$profile" \
        --arg profile_suffix " $profile'" \
        --argjson backlight "$backlight" \
        --argjson power_management "$power_management" \
        --arg monitor_command "$(command_wrapper 'if command -v btop >/dev/null 2>&1; then exec kitty -e btop; else exec kitty -e top; fi')" \
        --argjson idle_modes "$idle_modes" \
        --argjson task_actions "$task_actions" \
        --argjson task_list "$task_list" \
        --argjson mpris_blacklist "$(mpris_blacklist)" \
        '."widget-config"["label#rywent-header"].text = $header
        | ."widget-config"["label#rywent-tasks"].text = $tasks
        | ."widget-config"["buttons-grid#rywent-task-actions"].actions = $task_actions
        | if (.widgets | index("buttons-grid#rywent-task-list")) != null then
              ."widget-config"["buttons-grid#rywent-task-list"].actions = $task_list
          else
              ."widget-config"["buttons-grid#rywent-task-actions"].actions += $task_list
          end
        | if (.["widget-config"]["buttons-grid#rywent-power"].actions | type) == "array" then
              ."widget-config"["buttons-grid#rywent-power"].actions |= map(
                  if .type == "toggle" and ((."update-command" // "") | contains("--power-profile-is ")) then
                      .active = ($profile != "" and (."update-command" | endswith($profile_suffix)))
                  else . end)
          else . end
        | if (.["widget-config"]["buttons-grid#rywent-quick-idle"].actions | type) == "array" then
              ."widget-config"["buttons-grid#rywent-quick-idle"].actions |= map(
                  ((."update-command" // "") | split(" --idle-switch-state ") | .[1] // ""
                   | rtrimstr("\u0027")) as $mode
                  | if ($idle_modes | has($mode)) then .active = $idle_modes[$mode] else . end)
          else . end
        | ."widget-config".mpris.blacklist = $mpris_blacklist
        | if $power_management then . else
              .widgets |= map(select(. != "label#rywent-power-title" and . != "buttons-grid#rywent-power"))
          end
        | if $backlight then . else
              .widgets |= map(select((split("#") | first) != "backlight"))
              | if ."widget-config"["label#rywent-media-title"].text == "Media & display" then
                    ."widget-config"["label#rywent-media-title"].text = "Media"
                else . end
              | if (.["widget-config"]["buttons-grid#rywent-quick-idle"].actions | type) == "array" then
                    ."widget-config"["buttons-grid#rywent-quick-idle"].actions |= map(
                        if ((."update-command" // "") | contains("--idle-switch-state dim")) then
                            {label: "System monitor", type: "normal", command: $monitor_command}
                        else . end)
                else . end
          end' \
        "$CONFIG_FILE" > "$temporary"
    mv -f -- "$temporary" "$RUNTIME_CONFIG"
)

render_and_reload() {
    render
    reload_center
}

if [[ "${1:-}" == --power-profile-is ]]; then
    if [[ "${2:-}" == "$(current_power_profile || true)" && -n "${2:-}" ]]; then
        printf '%s\n' true
    else
        printf '%s\n' false
    fi
    exit 0
fi

load_dashboard_state() {
    selected="$(jq -r '.selected_date' "$DASHBOARD_STATE")"
    [[ "$selected" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] && date -d "$selected" +%F >/dev/null 2>&1 || selected="$TODAY"
    collapsed="$(jq -r '.tasks_collapsed == true' "$DASHBOARD_STATE")"
}

init_files
load_dashboard_state
case "${1:---refresh}" in
    --init)
        render
        ;;
    --refresh)
        render_and_reload
        ;;
    --select-date)
        [[ $# -eq 2 ]] || exit 2
        selected="$(date -d "$2" +%F)"
        write_state "$selected" "$collapsed"
        render_and_reload
        ;;
    --set-power-profile)
        [[ $# -eq 2 ]] || exit 2
        if ! set_power_profile "$2"; then
            notify-send 'Power profiles' "Could not switch to $2." || true
        fi
        render_and_reload
        ;;
    --toggle-tasks)
        [[ "$collapsed" == true ]] && collapsed=false || collapsed=true
        write_state "$selected" "$collapsed"
        render_and_reload
        ;;
    --add-task)
        task_text="$(printf '' | rofi -dmenu -i -p "Task for $selected")" || exit 0
        [[ -n "$task_text" ]] || exit 0
        "$TASKS" --add "$selected" "$task_text"
        render_and_reload
        ;;
    --toggle-task)
        [[ $# -eq 2 ]] || exit 2
        "$TASKS" --toggle "$2"
        render_and_reload
        ;;
    --edit-task)
        [[ $# -eq 3 ]] || exit 2
        "$TASKS" --edit "$2" "$3"
        render_and_reload
        ;;
    --delete-task)
        [[ $# -eq 2 ]] || exit 2
        "$TASKS" --delete "$2"
        render_and_reload
        ;;
    --check-updates)
        exec "$HOME/.local/bin/rywent-update-check.sh"
        ;;
    *)
        echo "Usage: $0 [--init|--refresh|--select-date DATE|--toggle-tasks|--add-task|--toggle-task ID|--edit-task ID TEXT|--delete-task ID|--set-power-profile PROFILE|--power-profile-is PROFILE]" >&2
        exit 2
        ;;
esac
