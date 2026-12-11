#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="${RYWENT_DOT_DIR:-$HOME/rywent-dot}"

notify() {
    command -v notify-send >/dev/null 2>&1 || return 0
    notify-send "Rywent updates" "$1" -t 5000 >/dev/null 2>&1 || true
}

if [[ ! -d "$REPO_DIR/.git" ]]; then
    notify "Repository was not found at $REPO_DIR"
    exit 1
fi

if ! git -C "$REPO_DIR" fetch --quiet origin; then
    notify "Could not reach GitHub"
    exit 1
fi

branch="$(git -C "$REPO_DIR" branch --show-current)"
branch="${branch:-main}"
remote_ref="origin/$branch"

if ! git -C "$REPO_DIR" rev-parse --verify "$remote_ref" >/dev/null 2>&1; then
    notify "No remote branch found for $branch"
    exit 1
fi

if [[ -n "$(git -C "$REPO_DIR" status --porcelain)" ]]; then
    notify "Updates found, but local changes must be committed first"
    exit 0
fi

behind="$(git -C "$REPO_DIR" rev-list --count "HEAD..$remote_ref")"
ahead="$(git -C "$REPO_DIR" rev-list --count "$remote_ref..HEAD")"

if (( behind > 0 && ahead > 0 )); then
    notify "Local and remote branches diverged"
elif (( behind > 0 )); then
    notify "$behind update(s) available — run ./install.sh --update"
elif (( ahead > 0 )); then
    notify "Local branch is ahead by $ahead commit(s)"
else
    notify "Rywent is up to date"
fi
