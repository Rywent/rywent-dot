#!/usr/bin/env bash
set -euo pipefail

SETTINGS="$HOME/.local/bin/rywent-settings.sh"
CONFIG_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/rywent/settings.conf"
current="$(awk -F= '$1 == "RYWENT_MPRIS_PLAYER" {print $2}' "$CONFIG_FILE" 2>/dev/null || echo all)"
current="${current:-all}"

choice="$(printf '%s\n' \
    "All players ($current)" \
    'Spotify' \
    'Local player (mpv, Celluloid, VLC)' \
    'Browser media (Firefox, Chromium)' | rofi -dmenu -i -p 'SwayNC player')" || exit 0

case "$choice" in
    'All players'*) value=all ;;
    'Spotify') value=spotify ;;
    'Local player'*) value=local ;;
    'Browser media'*) value=browser ;;
    *) exit 0 ;;
esac

"$SETTINGS" --set RYWENT_MPRIS_PLAYER "$value"
"$HOME/.local/bin/rywent-dashboard.sh" --refresh
