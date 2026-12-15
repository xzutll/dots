-- ANIMATIONS ON / OFF
hl.config({
  animations = {
    enabled = true,
  },
})

-- speed is the duration in 100 ms steps (4 = 400 ms): higher = slower.
-- A leaf that is not listed inherits from its parent (windowsIn -> windows -> global).

-- ANIMATION CURVES
-- wind:     very fast start with a slight overshoot, for opening windows and switching workspaces
-- decel:    fast start, gentle stop, the default (end-4, caelestia, ML4W)
-- easeOutQuint / quick: fullscreen, moving and resizing windows, and their opacity
-- bounce:   goes a little too far and springs back, for the special workspace (end-4)
-- hop:      small hop the other way first, then leaves (JaKooLit)
-- standard: eases at both ends, for fades between two states (caelestia)
hl.curve("wind", { type = "bezier", points = { { 0.05, 1.1 }, { 0.1, 1.05 } } })
hl.curve("decel", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })
hl.curve("bounce", { type = "bezier", points = { { 0.38, 1.21 }, { 0.22, 1 } } })
hl.curve("hop", { type = "bezier", points = { { 0.3, -0.3 }, { 0, 1 } } })
hl.curve("standard", { type = "bezier", points = { { 0.2, 0 }, { 0, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })

-- Fallback for everything not set below
hl.animation({ leaf = "global", enabled = true, speed = 5, bezier = "decel" })
hl.animation({ leaf = "border", enabled = true, speed = 5, bezier = "standard" })

-- WINDOWS: rise from the bottom, hop and drop back down; windowsMove also drives fullscreen
hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "decel", style = "slide bottom" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, bezier = "wind", style = "slide bottom" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3.5, bezier = "hop", style = "slide bottom" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4.79, bezier = "easeOutQuint" })

-- FADES: fadeOut lasts as long as windowsOut, so the slide stays visible
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "standard" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 3.5, bezier = "almostLinear" })
hl.animation({ leaf = "fadeSwitch", enabled = true, speed = 3.03, bezier = "quick" }) -- active / inactive opacity

-- LAYERS (bar, dashboard, notifications, rofi): fade only, Quickshell does its own movement
hl.animation({ leaf = "layers", enabled = true, speed = 3, bezier = "decel", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.8, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.5, bezier = "almostLinear" })

-- WORKSPACES: slide; the special workspace (SUPER + S) bounces in vertically with a fade
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "wind", style = "fade" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 3, bezier = "wind", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 3, bezier = "wind", style = "slide" })
hl.animation({ leaf = "specialWorkspaceIn", enabled = true, speed = 4.5, bezier = "bounce", style = "slidefadevert 15%" })
hl.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 3, bezier = "hop", style = "slidefadevert 15%" })

hl.animation({ leaf = "zoomFactor", enabled = true, speed = 5, bezier = "standard" })
