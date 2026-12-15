-- MONITORS
hl.monitor({
  output = "DP-1",
  mode = "1920x1080@165",
  position = "0x0",
  bitdepth = 8,
  scale = 1,
})

-- RENDERING / HDR
hl.config({
  render = {
    direct_scanout = 0,
    send_content_type = 0,
    cm_auto_hdr = 0,
  },
})
