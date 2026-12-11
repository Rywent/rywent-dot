# Rywent desktop configuration

Hyprland dotfiles for Arch Linux with Waybar, Rofi, SwayNC, Kitty and shared
theme scripts. Niri, Mango and Labwc overrides are kept in `wm/` for later use.

Based on [Haku Space by hakuimaku](https://github.com/hakuimaku/hakuspace).

## Local documentation

Open `Super+R → Settings → Help` for the English and Russian documentation.
Place `rywent-doc` beside your dotfiles checkout, or open
`~/rywent-doc/docs/index.html` if you keep the docs there. The site runs from
disk. If you keep it elsewhere, set `RYWENT_DOCS_DIR` to the directory
containing `index.html`. Help falls back to this README when the site is absent.

## Install

Run `./install.sh` as your regular user. It uses that account's `$HOME` for
installation paths. The `rywent` directory in `~/.config/rywent/` is the
project's directory name.

The installer creates a timestamped backup of existing managed files before
linking repository-managed configs into `~/.config` and `~/.local/bin`.
Personal Rywent settings are copied to `~/.config/rywent` and are not replaced
by updates:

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

**Keep the cloned repository after installation.** The active config and
script links point into the clone. If you move it, run `./install.sh` from the
new location to repair the links.

To update an existing checkout and reinstall its links:

```bash
./install.sh --update
```

The installer keeps the stable path `~/rywent-dot` pointing to the checkout,
so the configuration also works when the repository was cloned somewhere else.
SwayNC is started through a user-systemd override and reads the local files in
`~/.config/rywent/swaync`, not the legacy `~/.config/swaync` directory.

After installation, reload the session or run:

```bash
hyprctl reload
~/.local/bin/waybar_manager.sh --reload
~/.local/bin/rywent-swaync.sh --reload
```

Generated theme state lives outside the repository in
`~/.local/state/rywent_theme`.

## Hardware profiles

Select `laptop` or `desktop` in `Super+R → Settings → Hardware Profile`.
Laptop shows battery, brightness and available power profiles. Desktop PC
shows root disk usage in Waybar and adds **System monitor** to `Super+N`.
Desktop PC also disables idle dimming. Both profiles offer automatic suspend
and display off. Switching profiles keeps your saved layout and idle values.

## Where to customize

`<user_name>` means your Linux login. On a standard Arch install, `~`
expands to `/home/<user_name>`. Use `~` as written in shell commands.
`~/rywent-dot` is the project checkout. Its tracked configs are the shared
defaults; files listed under **Personal files** are for per-user changes.

`rywent` in `.config/rywent/` is the actual application directory name.
Replace only `<user_name>` in the examples below.

### Personal files kept across updates

| What to change | Local path |
| --- | --- |
| Automatic sleep, dimming, display power-off, lock timeouts and the SwayNC player | `/home/<user_name>/.config/rywent/settings.conf` |
| `Super+N` panel layout, quick actions and notification behavior | `/home/<user_name>/.config/rywent/swaync/config.json` |
| `Super+N` colors, spacing, calendar size, task rows and notification styles | `/home/<user_name>/.config/rywent/swaync/style.css` |
| Task data and the selected date and collapsed state | `/home/<user_name>/.local/state/rywent-dot/tasks.json` and `dashboard.json` in the same folder |

The installer seeds the Rywent config files only when they are missing.
Updates preserve your settings, SwayNC layout and styles, and task data.
SwayNC reads the Rywent paths above. Its dashboard script refreshes generated
JSON fields such as the date heading, task buttons and player filter, so change
task data in the panel and select the player through `Super+R → Settings →
SwayNC Player`. Use `Super+R → Settings → Power & Idle` for the timers and
`Super+N → Quick actions` to toggle sleep, dimming and display power-off.
If you edit the idle settings by hand, apply them with
`~/.local/bin/rywent-settings.sh --reload-idle`.

The Rywent settings and SwayNC files use `$XDG_CONFIG_HOME` if set, and task
and dashboard state uses `$XDG_STATE_HOME`.

### Active paths and repository-managed configs

| What to change | Active path or entry point |
| --- | --- |
| Waybar layout and appearance | `/home/<user_name>/.config/waybar/config` and `style.css` point to the selected mode in `~/.config/waybar/<mode>/`. Shared modules are in `~/.config/waybar/module/`. |
| Calendar in the Waybar clock tooltip | The `clock.tooltip-format` and `clock.calendar` fields in the current mode's `config`. |
| Dockbar size, position, modules and appearance | `/home/<user_name>/.config/waybar/dockbar/` contains `config` and `style.css`. |
| Pinned Dockbar apps | [`~/rywent-dot/config/dockbar_pin_apps`](config/dockbar_pin_apps). Dockbar includes this file from the checkout. |
| Kitty terminal | `/home/<user_name>/.config/kitty/kitty.conf` for keybindings, cursor, opacity and layout. It also includes [`~/rywent-dot/config/kitty.conf`](config/kitty.conf). |
| Fish shell and prompt | `/home/<user_name>/.config/fish/config.fish` for shell setup and abbreviations, and `/home/<user_name>/.config/starship.toml` for the prompt. |
| Rofi launcher and menu appearance | `/home/<user_name>/.config/rofi/config.rasi` selects the theme. The corresponding `<theme>.rasi` in the same folder controls size, position and styling. |
| Hyprland keybindings and keyboard layouts | `/home/<user_name>/.config/hypr/config/` contains `keybinding.lua` for shortcuts and `config.lua` for `kb_layout`, `kb_options`, monitors and window appearance. |
| Hyprland personal rules and hardware profiles | [`~/rywent-dot/wm/hyprland-custom.lua`](wm/hyprland-custom.lua) loads after the shared config. The selected profile in [`profiles/laptop/`](profiles/laptop) or [`profiles/desktop/`](profiles/desktop) loads after it. |
| Lock screen | `/home/<user_name>/.config/hypr/` contains `hyprlock.conf` and `hyprlock_tiny.conf`. |
| Cava and btop | `/home/<user_name>/.config/cava/` for the visualizer and `/home/<user_name>/.config/btop/btop.conf` for the system monitor. |
| Wallpapers, shared font and accent | [`~/rywent-dot/setting.sh`](setting.sh) sets wallpaper folders and accent extraction. Open `Super+R → Theme → Change Theme` for the font and accent. `Shift+Tab` opens the wallpaper picker. |

The installer manages the Hyprland, Waybar, Rofi, Kitty, Cava, btop, Fish and
Starship paths as links to [`~/rywent-dot/config/`](config). Changes under
that directory are edits to the project defaults. Check a path with
`ls -ld ~/.config/waybar` or `readlink -f ~/.config/waybar/config`. Editing
through a link edits the checkout. If your installation still has standalone
copies at these managed paths, the installer moves them to a timestamped
backup under `~/.local/state/rywent-dot/backups/` when it installs the links.
The updater stops before pulling if there are staged or unstaged changes to
tracked files. Theme outputs in
`~/.local/state/rywent_theme/` are regenerated when the theme changes.

Use `hyprctl reload` for Hyprland, `~/.local/bin/waybar_manager.sh --reload`
for Waybar, and `~/.local/bin/dockbar_manager.sh --reload` for Dockbar.

### Calendar and tasks in `Super+N`

`Super+N` opens the SwayNC notification center.
In the local SwayNC `config.json`, change `widgets` to reorder sections and
`widget-config → calendar#rywent-calendar` for the heading, weekday names
or week numbers. The `.widget-calendar` and `.rywent-task-card` rules in the
local `style.css` control the calendar and task appearance. After editing,
run `~/.local/bin/rywent-swaync.sh --reload`.

Click a date to view its tasks, the square to toggle completion, and the task
text to read, edit or delete it. The built-in calendar requires SwayNC 0.12.7
or later. The dashboard behavior comes from
[`bin/rywent-dashboard.sh`](bin/rywent-dashboard.sh) and the bridge sources
[`config/swaync/calendar-bridge.c`](config/swaync/calendar-bridge.c) and
[`config/swaync/task-rows.c`](config/swaync/task-rows.c). The SwayNC service
builds the bridge with `cc`, `pkg-config`, GTK 4.20 or later and JSON-GLib.

### Menu contents in `Super+R`

| Menu section | Where to edit its entries |
| --- | --- |
| **General** | [`general-menu.sh`](general-menu.sh), also used by `Super+Tab`. |
| **Theme** | [`bin/rywent-menu-theme.sh`](bin/rywent-menu-theme.sh). |
| **Settings** | [`bin/rywent-menu-settings.sh`](bin/rywent-menu-settings.sh). |
| Tab names and order | [`bin/rywent-menu.sh`](bin/rywent-menu.sh). |

These are checkout-relative paths. When adding an entry, give it both a
visible label and a matching action in the script's `case` block. The menu
reads the scripts the next time it opens.

For more examples and keyboard shortcuts, see the Russian-language
[configuration reference](config.md).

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
