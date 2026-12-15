-- MONITORS
hl.monitor({
  output = "DP-1",
  mode = "1920x1080@165",
  position = "0x0",
  bitdepth = 8,
  scale = 1,
})

-- RENDERING / HDR / VRR
hl.config({
  misc = {
    vrr = 2, -- variable refresh rate: 0 off, 1 always, 2 fullscreen only
  },
  render = {
    direct_scanout = 0,
    send_content_type = 0,
    cm_auto_hdr = 0,
  },
})
