#!/usr/bin/env bash
set -euo pipefail

if ! command -v timedatectl >/dev/null 2>&1; then
    notify-send "Rywent Time" "timedatectl is not installed" 2>/dev/null || true
    exit 1
fi

if timedatectl set-ntp true >/dev/null 2>&1; then
    message="Network time synchronization enabled"
elif command -v pkexec >/dev/null 2>&1 && pkexec timedatectl set-ntp true; then
    message="Network time synchronization enabled"
else
    message="Could not enable NTP; run: sudo timedatectl set-ntp true"
    notify-send "Rywent Time" "$message" 2>/dev/null || true
    printf '%s\n' "$message" >&2
    exit 1
fi

notify-send "Rywent Time" "$message" 2>/dev/null || true
printf '%s\n' "$message"
