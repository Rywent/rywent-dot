#!/usr/bin/env bash

# This script is used to show the Rywent Menu.
# It is split into the general, theme, and settings modes below.

rofi -show " General" \
  -p "Rywent Menu - Search" \
  -i \
  -modes " General:~/.local/bin/rywent-menu-general.sh, Theme:~/.local/bin/rywent-menu-theme.sh, Setting:~/.local/bin/rywent-menu-settings.sh"
