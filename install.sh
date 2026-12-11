#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_ROOT="${XDG_STATE_HOME:-$HOME/.local/state}/rywent-dot/backups/$(date +%Y%m%d-%H%M%S)"
UPDATE=false

usage() {
    cat <<'EOF'
Usage: ./install.sh [--update]

Install the dotfiles from this checkout. Existing managed paths are backed up
before they are replaced with symlinks.

Options:
    --update    Pull the latest commit with git, then install it
    -h, --help  Show this help
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --update) UPDATE=true; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
done

if [[ "$UPDATE" == true ]]; then
    if ! git -C "$REPO_DIR" diff --quiet || ! git -C "$REPO_DIR" diff --cached --quiet; then
        echo "Cannot update: the repository has uncommitted changes." >&2
        exit 1
    fi
    git -C "$REPO_DIR" pull --ff-only
fi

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

    if [[ -L "$target" && "$(readlink -f "$target")" == "$(readlink -f "$source")" ]]; then
        printf 'already linked %s -> %s\n' "$target" "$source"
        return 0
    fi

    mkdir -p "$(dirname -- "$target")"
    backup_target "$target"
    ln -s "$source" "$target"
    printf 'linked %s -> %s\n' "$target" "$source"
}

# Config files refer to ~/rywent-dot so that they work regardless of where a
# second user cloned the repository. Keep that stable path pointing here.
if [[ "$REPO_DIR" != "$HOME/rywent-dot" ]]; then
    if [[ -L "$HOME/rywent-dot" && "$(readlink -f "$HOME/rywent-dot")" == "$REPO_DIR" ]]; then
        printf 'already linked %s -> %s\n' "$HOME/rywent-dot" "$REPO_DIR"
    else
        backup_target "$HOME/rywent-dot"
        ln -s "$REPO_DIR" "$HOME/rywent-dot"
        printf 'linked %s -> %s\n' "$HOME/rywent-dot" "$REPO_DIR"
    fi
fi

for name in hypr rofi waybar kitty cava btop fish starship.toml; do
    link_path "$REPO_DIR/config/$name" "$HOME/.config/$name"
done

# Keep personal values outside the repository. The example is copied only on
# first install, so an update never overwrites a user's choices.
RYWENT_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/rywent"
mkdir -p "$RYWENT_CONFIG_DIR"
if [[ ! -e "$RYWENT_CONFIG_DIR/settings.conf" ]]; then
    cp "$REPO_DIR/config/rywent/settings.conf.example" "$RYWENT_CONFIG_DIR/settings.conf"
    printf 'created %s\n' "$RYWENT_CONFIG_DIR/settings.conf"
fi

# SwayNC is copied into the local Rywent config namespace. This keeps the
# user's dashboard and notification layout safe from repository updates.
RYWENT_SWAYNC_DIR="$RYWENT_CONFIG_DIR/swaync"
mkdir -p "$RYWENT_SWAYNC_DIR"
for swaync_file in config.json style.css; do
    if [[ ! -e "$RYWENT_SWAYNC_DIR/$swaync_file" ]]; then
        cp "$REPO_DIR/config/swaync/$swaync_file" "$RYWENT_SWAYNC_DIR/$swaync_file"
        printf 'created %s\n' "$RYWENT_SWAYNC_DIR/$swaync_file"
    fi
done

for script in "$REPO_DIR/bin"/*; do
    [[ -f "$script" ]] || continue
    link_path "$script" "$HOME/.local/bin/$(basename -- "$script")"
done

"$REPO_DIR/bin/rywent-settings.sh" --init
"$REPO_DIR/bin/rywent-swaync.sh" --init

# SwayNC is D-Bus/systemd activated on current Arch installations. Override
# its service so it uses the local Rywent config instead of ~/.config/swaync.
SWAYNC_UNIT_DIR="$HOME/.config/systemd/user/swaync.service.d"
mkdir -p "$SWAYNC_UNIT_DIR"
link_path "$REPO_DIR/systemd/user/swaync.service.d/override.conf" \
    "$SWAYNC_UNIT_DIR/override.conf"
systemctl --user daemon-reload >/dev/null 2>&1 || true
systemctl --user restart swaync.service >/dev/null 2>&1 || true

required_commands=(hyprland waybar rofi swaync kitty)
missing_commands=()
for command_name in "${required_commands[@]}"; do
    command -v "$command_name" >/dev/null 2>&1 || missing_commands+=("$command_name")
done

if (( ${#missing_commands[@]} > 0 )); then
    printf '\nWarning: missing core commands: %s\n' "${missing_commands[*]}"
    printf 'Install them with your distribution package manager before starting the session.\n'
fi

printf '\nBackup (if needed): %s\n' "$BACKUP_ROOT"
printf 'Reload Hyprland, Waybar and SwayNC after installation.\n'
