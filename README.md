# Rywent desktop configuration

Personal Wayland desktop configuration for `rywent`. The current profile is
Hyprland with Waybar, Rofi, SwayNC, Kitty and the shared theme scripts. Niri,
Mango and Labwc overrides are kept in `wm/` for later use.

## Install

The installer creates a timestamped backup of existing managed files before
linking this repository into `~/.config` and `~/.local/bin`:

```bash
cd ~/rywent-dot
./install.sh
```

After installation, reload the session or run:

```bash
hyprctl reload
waybar
swaync-client --reload-config --reload-css
```

Generated theme state lives outside the repository in
`~/.local/state/rywent_theme`.

## Layout

- `config/` — versioned application and desktop configuration;
- `bin/` — personal helper scripts installed into `~/.local/bin`;
- `wm/` — user-specific compositor overrides;
- `setting.sh` — wallpaper, accent, recording and mode settings.

The repository intentionally does not contain browser profiles, authentication
data, compositor runtime state or other machine-specific secrets.
