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

For a fresh clone from GitHub:

```bash
git clone https://github.com/rywent/rywent-dot.git
cd rywent-dot
./install.sh
```

To update an existing checkout and reinstall its links:

```bash
./install.sh --update
```

The installer keeps the stable path `~/rywent-dot` pointing to the checkout,
so the configuration also works when the repository was cloned somewhere else.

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

Hardware-specific settings live in `profiles/laptop` and `profiles/desktop`.
Arch package groups live in `packages/arch`; they are installed separately via
`apps/install-arch.sh` so cloning the repository never installs packages
without an explicit command.
