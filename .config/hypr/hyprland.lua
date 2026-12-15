-- Hyprland config entry point: each part lives in its own file under modules/

require("modules.monitors")    -- monitor, rendering / HDR
require("modules.env")         -- environment variables
require("modules.autostart")   -- programs started at login
require("modules.appearance")  -- gaps, rounding, opacity, shadow, blur, layout
require("modules.animations")  -- animation curves and speeds
require("modules.input")       -- keyboard, mouse, touchpad, gestures
require("modules.keybinds")    -- keybindings (uses modules/programs.lua)
require("modules.windowrules") -- window rules
