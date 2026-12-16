-- AUTOSTART
-- Original `exec` commands are run at Hyprland start.
hl.on("hyprland.start", function()
  hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'")
  hl.exec_cmd("gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3'")
  hl.exec_cmd("systemctl --user start hyprpolkitagent")
  hl.exec_cmd("fcitx5")
  -- Bar + dashboard + notifications: Quickshell (~/.config/quickshell).
  -- dunst is D-Bus activated; stop it so Quickshell can own the notification name.
  -- MALLOC_CONF: jemalloc settings (no huge pages, freed memory returned quickly); without them qs uses ~100 MB more.
  hl.exec_cmd("systemctl --user stop dunst.service; pkill -x dunst; MALLOC_CONF=thp:never,narenas:2,dirty_decay_ms:1000,muzzy_decay_ms:0,background_thread:true qs")
  -- wallpaper: the one picked in the settings window, else 1.jpg, else the first image in the folder
  hl.exec_cmd("~/.config/hypr/scripts/wallpaper.sh")
end)
