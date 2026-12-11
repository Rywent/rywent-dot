#!/usr/bin/env bash
set -euo pipefail

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/rywent-dot"
TASKS_FILE="$STATE_DIR/tasks.json"

init() {
    mkdir -p "$STATE_DIR"
    if [[ ! -s "$TASKS_FILE" ]]; then
        (
            exec 9>"$STATE_DIR/tasks.lock"
            flock -x 9
            if [[ ! -s "$TASKS_FILE" ]]; then
                temporary="$(mktemp "$STATE_DIR/tasks.json.XXXXXX")"
                printf '%s\n' '{"tasks":[]}' > "$temporary"
                mv -f -- "$temporary" "$TASKS_FILE"
            fi
        )
    fi
    jq empty "$TASKS_FILE" >/dev/null
}

update_tasks() (
    local temporary
    exec 9>"$STATE_DIR/tasks.lock"
    flock -x 9
    temporary="$(mktemp "$STATE_DIR/tasks.json.XXXXXX")"
    trap 'rm -f -- "$temporary"' EXIT
    jq "$@" "$TASKS_FILE" > "$temporary"
    mv -f -- "$temporary" "$TASKS_FILE"
)

valid_date() {
    date -d "$1" '+%F' >/dev/null 2>&1
}

init

case "${1:---help}" in
    --init)
        ;;
    --count)
        [[ $# -eq 2 ]] || exit 2
        valid_date "$2"
        jq --arg date "$2" '[.tasks[] | select(.date == $date)] | length' "$TASKS_FILE"
        ;;
    --render)
        [[ $# -eq 2 ]] || exit 2
        valid_date "$2"
        jq -r --arg date "$2" '
            .tasks[] | select(.date == $date) |
            (if .done then "✓ " else "☐ " end) + .text
        ' "$TASKS_FILE"
        ;;
    --rows)
        [[ $# -eq 2 ]] || exit 2
        valid_date "$2"
        jq -r --arg date "$2" '
            .tasks[] | select(.date == $date) |
            [.id, (.done | tostring), .text] | @tsv
        ' "$TASKS_FILE"
        ;;
    --add)
        [[ $# -ge 3 ]] || exit 2
        date_value="$2"
        shift 2
        text_value="$*"
        valid_date "$date_value"
        [[ -n "$text_value" ]] || exit 2
        task_id="$(date +%s%N)"
        update_tasks --arg id "$task_id" --arg date "$date_value" --arg text "$text_value" \
            '.tasks += [{id: $id, date: $date, text: $text, done: false}]'
        ;;
    --toggle)
        [[ $# -eq 2 ]] || exit 2
        update_tasks --arg id "$2" \
            '.tasks |= map(if .id == $id then .done = (.done | not) else . end)'
        ;;
    --edit)
        [[ $# -eq 3 && "$3" =~ [^[:space:]] ]] || exit 2
        update_tasks --arg id "$2" --arg text "$3" \
            '.tasks |= map(if .id == $id then .text = $text else . end)'
        ;;
    --delete)
        [[ $# -eq 2 ]] || exit 2
        update_tasks --arg id "$2" '.tasks |= map(select(.id != $id))'
        ;;
    --help)
        echo "Usage: $0 [--init|--count DATE|--render DATE|--rows DATE|--add DATE TEXT|--toggle ID|--edit ID TEXT|--delete ID]"
        ;;
    *)
        echo "Unknown option: $1" >&2
        exit 2
        ;;
esac
