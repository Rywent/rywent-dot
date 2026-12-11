#!/usr/bin/env bash

# Main configuration settings for rywent-dot scripts
SETTING_VERSION="2.3.1-rc.1"

if [[ "${1:-}" == "--version" || "${1:-}" == "-v" ]]; then
    echo "$SETTING_VERSION"
    exit 0
fi

# ====== General Settings ======
# Night light color temperature (K)
NIGHT_LIGHT_TEMPERATURE=4000

# Screenshot directory 
# Niri uses a built-in capture system (configured in ~/rywent-dot/wm/niri-custom.kdl)
SCREENSHOT_DIR="$HOME/Pictures/Screenshots"


# ====== Wallpaper & Accent Settings ======
WALL_DIR="$HOME/Pictures/Wallpapers"
WALL_MPV_DIR="$HOME/Videos/Wallpapers" # Video directory for animated wallpapers
WALL_INTERVAL=300 # Wallpaper rotation interval in seconds

# Auto-generate system accent colors from the current wallpaper
ACCENT_COLOR_BASED_ON_WALLPAPER=true

# Accent extraction mode: vivid, dominant, brightest, or saturated
ACCENT_COLOR_MODE="vivid"

# Options for awww transitions
AWWW_OPTS="--transition-type random --transition-step 90 --transition-fps 60"


# ====== Screen Recording ======
SCREENREC_SAVE_DIR="$HOME/Videos"

# Recording command (ensure wl-screenrec is in your PATH or specify exact binary)
REC_COMMAND="wl-screenrec"
# REC_COMMAND="$HOME/.cargo/bin/wl-screenrec"

# Default flags for wl-screenrec
REC_OPTS="--max-fps 60"


# ====== Waybar Themes ======
# Custom Waybar themes/modes.
# Place config files inside ~/rywent-dot/config/waybar/<theme-name>/ containing config & style.css
# Example: WAYBAR_MODE_USER=("custom1")
WAYBAR_MODE_USER=()


# ====== Rofi Settings ======
# Place custom .rasi styles into the ~/rywent-dot/config/rofi directory


# ====== Idle / Lock Screen Font Settings ======
IDLE_CLOCK_FONT_SIZE=10
IDLE_GENERAL_FONT_SIZE=11
IDLE_TERMINAL_FONT_SIZE=14


# ====== Exit & Power Management ======
# Available RAM warning threshold when exiting (in MB)
RAM_THRESHOLD_MB=300

# Apps to close gracefully (then force-kill) before ending the WM session
# Example: EXIT_APP_LIST_USER=("discord" "firefox" "code")
EXIT_APP_LIST_USER=()

# ====== Hardware profile ======
# Profiles keep laptop-only and desktop-only choices out of the shared config.
PROFILE_STATE_FILE="$HOME/.local/state/rywent_theme/profile"
RYWENT_PROFILE="${RYWENT_PROFILE:-}"
if [[ -z "$RYWENT_PROFILE" && -f "$PROFILE_STATE_FILE" ]]; then
    RYWENT_PROFILE="$(<"$PROFILE_STATE_FILE")"
fi

case "$RYWENT_PROFILE" in
    laptop|desktop) ;;
    *) RYWENT_PROFILE="laptop" ;;
esac

RYWENT_PROFILE_DIR="$HOME/rywent-dot/profiles/$RYWENT_PROFILE"
if [[ -f "$RYWENT_PROFILE_DIR/settings.sh" ]]; then
    # Profile values intentionally load last so they can override common defaults.
    source "$RYWENT_PROFILE_DIR/settings.sh"
fi
