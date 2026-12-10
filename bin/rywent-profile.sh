#!/usr/bin/env bash
set -euo pipefail

STATE_FILE="$HOME/.local/state/rywent_theme/profile"
PROFILES=(laptop desktop)

usage() {
    cat <<'EOF'
Usage: rywent-profile.sh [OPTION]

Options:
    --select       Select a hardware profile with Rofi
    --current      Print the active profile
    --list         Print available profiles
EOF
}

current_profile() {
    local profile="laptop"
    [[ -f "$STATE_FILE" ]] && profile="$(<"$STATE_FILE")"
    case "$profile" in laptop|desktop) printf '%s\n' "$profile" ;; *) printf 'laptop\n' ;; esac
}

apply_profile() {
    local profile="$1"
    mkdir -p "$(dirname "$STATE_FILE")"
    printf '%s\n' "$profile" > "$STATE_FILE"
    hyprctl reload >/dev/null 2>&1 || true
    "$HOME/.local/bin/waybar_manager.sh" --reload >/dev/null 2>&1 || true
    notify-send "Rywent Profile" "Active profile: $profile" >/dev/null 2>&1 || true
}

case "${1:-}" in
    --current) current_profile; exit 0 ;;
    --list) printf '%s\n' "${PROFILES[@]}"; exit 0 ;;
    --select)
        choice="$(printf '%s\n' "${PROFILES[@]}" | rofi -dmenu -i -p "Hardware profile" -mesg "Current: $(current_profile)")"
        [[ -n "$choice" ]] && apply_profile "$choice"
        ;;
    -h|--help) usage ;;
    *) usage >&2; exit 2 ;;
esac
