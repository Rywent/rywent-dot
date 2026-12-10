#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
PACKAGE_DIR="$REPO_DIR/packages/arch"

usage() {
    cat <<'EOF'
Usage: ./apps/install-arch.sh [GROUP ...]

Groups:
    base       Shared desktop stack (default)
    laptop     Laptop hardware and power tools
    desktop    Desktop hardware tools
    media      Video, image and audio tools
    optional   Optional personal applications
    all        Install base, current hardware profile, media and optional

The script only runs pacman. AUR packages are intentionally handled separately.
Review the package list before confirming pacman's prompt.
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
    usage
    exit 0
fi

groups=("$@")
if (( ${#groups[@]} == 0 )); then
    groups=(base)
fi

if [[ " ${groups[*]} " == *" all "* ]]; then
    profile="laptop"
    [[ -f "$HOME/.local/state/rywent_theme/profile" ]] && profile="$(<"$HOME/.local/state/rywent_theme/profile")"
    case "$profile" in laptop|desktop) ;; *) profile=laptop ;; esac
    groups=(base "$profile" media optional)
fi

packages=()
for group in "${groups[@]}"; do
    file="$PACKAGE_DIR/$group.txt"
    [[ -f "$file" ]] || { echo "Unknown package group: $group" >&2; usage >&2; exit 2; }
    while IFS= read -r package; do
        [[ -n "$package" ]] && packages+=("$package")
    done < <(awk '!/^[[:space:]]*#/ && NF { print $1 }' "$file")
done

mapfile -t packages < <(printf '%s\n' "${packages[@]}" | sort -u)
printf 'Packages selected:\n%s\n\n' "${packages[*]}"
sudo pacman -S --needed "${packages[@]}"
