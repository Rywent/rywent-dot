# Hardware profiles

Profiles keep hardware-specific choices separate from the shared desktop
configuration.

- `laptop/` shows battery, brightness and available power profiles, and
  enables the idle dimming controls.
- `desktop/` replaces the battery with root disk usage in Waybar. It hides
  brightness and power profile controls and puts **System monitor** in the
  quick actions in place of **Auto dim**.

The active profile is stored in `~/.local/state/rywent_theme/profile` and can
be changed in `Super+R → Settings → Hardware Profile` or with:

    ~/.local/bin/rywent-profile.sh --select

Waybar and SwayNC apply the profile when they load. Switching profiles keeps
your saved layout and idle values. Both profiles offer automatic suspend and
display off.
