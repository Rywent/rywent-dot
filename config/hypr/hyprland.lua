--      __  __                 __                __
--     / / / /_  ______  _____/ /___ _____  ____/ /
--    / /_/ / / / / __ \/ ___/ / __ `/ __ \/ __  / 
--   / __  / /_/ / /_/ / /  / / /_/ / / / / /_/ /  
--  /_/ /_/\__, / .___/_/  /_/\__,_/_/ /_/\__,_/   
--        /____/_/     

-------------------------
--- LOAD CONFIG FILES ---
-------------------------

require("config/config")
require("config/autostart")
require("config/environment")
require("config/animation")
require("config/keybinding")
require("config/rule")
require("config/layout")

-- User custom config file.
local custom_dir = os.getenv("HOME") .. "/rywent-dot/"
local ok, custom = pcall(dofile, custom_dir .. "wm/hyprland-custom.lua")
if not ok then
    hl.dispatch(hl.dsp.exec_cmd("notify-send 'Hyprland' 'Load custom config failed' -t 5000"))
end

-- Load the selected hardware profile after the shared custom layer.
local profile = "laptop"
local profile_state = io.open(os.getenv("HOME") .. "/.local/state/rywent_theme/profile", "r")
if profile_state then
    local selected = profile_state:read("*l")
    profile_state:close()
    if selected == "desktop" then profile = selected end
end
pcall(dofile, custom_dir .. "profiles/" .. profile .. "/hyprland-custom.lua")
