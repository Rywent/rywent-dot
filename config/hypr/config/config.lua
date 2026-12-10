--      __  ___      _                           _____      
--     /  |/  /___ _(_)___     _________  ____  / __(_)___ _
--    / /|_/ / __ `/ / __ \   / ___/ __ \/ __ \/ /_/ / __ `/
--   / /  / / /_/ / / / / /  / /__/ /_/ / / / / __/ / /_/ / 
--  /_/  /_/\__,_/_/_/ /_/   \___/\____/_/ /_/_/ /_/\__, /  
--                                                 /____/   

-- Configuration loader and system styles setup

local style_dir = os.getenv("HOME") .. "/.local/state/rywent_theme/"
local ok, style = pcall(dofile, style_dir .. "hyprland-style.lua")
if not ok then
    style = { font_family = "monospace", font_size = 16, border_color = "rgba(ffffffff)" }
end

local font_family = style.font_family
local font_size = style.font_size
local border_color = style.border_color


------------------
---- MONITORS ----
------------------

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "1",
})

-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in  = 10,
        gaps_out = 16,

        border_size = 3,

        col = {
            active_border   = border_color,
            inactive_border = "rgba(ffffff00)",
        },

        resize_on_border = true,
        allow_tearing = false,

        snap = {
            enabled = true,
            window_gap = 10,
            monitor_gap = 10,
            border_overlap = false,
            respect_gaps = false,
        },
    },

    decoration = {
        rounding       = 4,
        rounding_power = 4,

        active_opacity   = 1.0,
        inactive_opacity = 0.9,

        shadow = {
            enabled      = true,
            range        = 20,
            render_power = 4,
            offset       = { 0, 0 },
            color        = "rgba(000000cc)",
        },

        blur = {
            enabled   = true,
            size      = 8,
            passes    = 3,
            vibrancy  = 0,
            contrast  = 1.4,
            noise     = 0.05,
            special   = false,
            input_methods = true,
        },
    },

    animations = {
        enabled = true,
    },
})


----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        disable_autoreload = false,
        middle_click_paste = true,
        force_default_wallpaper = -1,
        disable_hyprland_logo   = false,
        font_family = font_family,
        animate_manual_resizes = false,
        animate_mouse_windowdragging = false,
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "us,ru",
        kb_variant = "",
        kb_model   = "",
        kb_options = "grp:alt_shift_toggle",
        kb_rules   = "",

        follow_mouse = 1,
        sensitivity = 0,

        touchpad = {
            natural_scroll = false,
        },
    },
    cursor = {
        no_warps = true,
        hide_on_key_press = true,
    }
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})
