# Hardware profiles

Profiles keep hardware-specific choices separate from the shared desktop
configuration.

- `laptop/` — battery, touchpad and laptop power-management defaults;
- `desktop/` — desktop defaults without battery/touchpad assumptions.

The active profile is stored in `~/.local/state/rywent_theme/profile` and can
be changed from Rywent Control Center or with:

    ~/.local/bin/rywent-profile.sh --select

The shared config remains in `config/`; only hardware-specific overrides belong
here.
