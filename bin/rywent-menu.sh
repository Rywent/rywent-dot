#!/usr/bin/env bash

# Rywent Control Center: general actions, appearance, and system settings.

rofi -show " General" \
  -p "Rywent Control Center" \
  -i \
  -modes " General:~/.local/bin/rywent-menu-general.sh, Theme:~/.local/bin/rywent-menu-theme.sh, Settings:~/.local/bin/rywent-menu-settings.sh"
