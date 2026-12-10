--      ____        __   
--     / __ \__  __/ /__ 
--    / /_/ / / / / / _ \
--   / _, _/ /_/ / /  __/
--  /_/ |_|\__,_/_/\___/ 
--                       

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- Set persistent workspaces
hl.workspace_rule({ workspace = "1", persistent = true })
hl.workspace_rule({ workspace = "2", persistent = true })

suppressMaximizeRule = hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

fixXwaylandDrags = hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

-- Hyprland-run window rule
hyprlandRunRule = hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

-- VS Code scratchpad workspace
codeSpecialWorkspace = hl.window_rule({
    name  = "code-scratchpad",
    match = { class = "code" },

    workspace = "special:magic",
})

-- Red border for fullscreen windows
fullscreenBorder = hl.window_rule({
    name  = "fullscreen-border-color",
    match        = { fullscreen = true },

    border_color = "rgb(FF0000) rgb(880808)",
})


--------------------------------
------- SCROLLING LAYOUT -------
--------------------------------

fullWidth_ScrollingLayout = hl.window_rule({
    name = "full_width_scrolling",
    match = { class = "code|app.zen_browser.zen|zen.*|discord|firefox" },

    scrolling_width = 1.0
})

specificWidth_ScrollingLayout = hl.window_rule({
    name = "specific_width_scrolling",
    match = { class = "thunar" },

    scrolling_width = 0.6
})

--------------------------------
----------- OPACITY ------------
--------------------------------
opacityCertainApps = hl.window_rule({
    name  = "opacity-for-certain-apps",
    match = { class = "thunar|kitty|code|jetbrains.*" },

    opacity = 0.9,
})

-- Opacity for system overlay apps
systemOverlayOpacityRule = hl.window_rule({
    name  = "opacity-system-overlay",
    match = { class = "rywent-cmd|rywent-clock|rywent-lavat|rywent-cava" },

    opacity = 0.9,
})

----------------------------------
----------- ANIMATIONS -----------
----------------------------------
rofiAnimation = hl.layer_rule({
    name = "rofi-slide",
    match = { namespace = "rofi" },

    animation = "popin 60%",
    -- Rofi is an opaque full-screen overlay; compositor blur only makes the
    -- launcher look washed out and can leave the bar visible underneath.
    blur = false,
})

waybarAnimation = hl.layer_rule({
    name = "waybar-fade",
    match = { namespace = "waybar" },

    animation = "fade",
})

swayncAnimation = hl.layer_rule({
    name = "swaync-control-center",
    match = { namespace = "swaync-control-center" },

    animation = "slide right",
})

-------------------------------------------------
----------- Floating window for apps ------------
-------------------------------------------------
floatingCenter = hl.window_rule({
    name  = "floating-center",
    match = { class = "imv|mpv|org.gnome.Calculator" },

    float = true,
    size  = "1280 720",
})

floatingApps = hl.window_rule({
    name  = "floating-apps",
    match = { title = "Picture-in-Picture" },

    float = true,
})

floatingXdgPortal = hl.window_rule({
    name  = "xdg-desktop-portal-gtk",
    match = { class = "xdg-desktop-portal-gtk" },

    float = true,
    center = true,
    size  = "600 600",
})

---------------------------------
------- Custom App Rules --------
---------------------------------

hl.window_rule({
    name = "app-scrolling-left",
    match = { class = "rywent-cmd" },
    scrolling_width = 0.6,
})

hl.window_rule({
    name = "app-scrolling-right",
    match = { class = "rywent-clock|rywent-lavat|rywent-cava" },
    scrolling_width = 0.4,
})

-- Dockbar style
hl.layer_rule({
    name = "dockbar-style",
    match = { namespace = "dock.*" },

    blur = false,
    animation = "slide bottom",
})

-- Desktop icons rename modal
hl.window_rule({
    name = "desktop-icons-rename",
    match = { namespace = "desktop_icons.py" },
    match = { title = "Rename" },

    float = true,
    size = "300 100",
})


---------------------------------------
---------- Active Rule Toggles --------
---------------------------------------
suppressMaximizeRule:set_enabled(true)
hyprlandRunRule:set_enabled(true)
fixXwaylandDrags:set_enabled(true)

codeSpecialWorkspace:set_enabled(true)
fullscreenBorder:set_enabled(true)

fullWidth_ScrollingLayout:set_enabled(true)
specificWidth_ScrollingLayout:set_enabled(true)

opacityCertainApps:set_enabled(true)
systemOverlayOpacityRule:set_enabled(true)

rofiAnimation:set_enabled(true)
waybarAnimation:set_enabled(true)
swayncAnimation:set_enabled(true)

floatingCenter:set_enabled(true)
floatingApps:set_enabled(true)
floatingXdgPortal:set_enabled(true)
