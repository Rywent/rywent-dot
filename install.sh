#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_ROOT="${XDG_STATE_HOME:-$HOME/.local/state}/rywent-dot/backups/$(date +%Y%m%d-%H%M%S)"

backup_target() {
    local target="$1"
    local relative

    if [[ ! -e "$target" && ! -L "$target" ]]; then
        return 0
    fi

    relative="${target#"$HOME"/}"
    mkdir -p "$BACKUP_ROOT/$(dirname -- "$relative")"
    mv -- "$target" "$BACKUP_ROOT/$relative"
}

link_path() {
    local source="$1"
    local target="$2"

    mkdir -p "$(dirname -- "$target")"
    backup_target "$target"
    ln -s "$source" "$target"
    printf 'linked %s -> %s\n' "$target" "$source"
}

for name in hypr rofi swaync waybar kitty cava btop fish starship.toml; do
    link_path "$REPO_DIR/config/$name" "$HOME/.config/$name"
done

for script in "$REPO_DIR/bin"/*; do
    [[ -f "$script" ]] || continue
    link_path "$script" "$HOME/.local/bin/$(basename -- "$script")"
done

printf '\nBackup (if needed): %s\n' "$BACKUP_ROOT"
printf 'Reload Hyprland, Waybar and SwayNC after installation.\n'
