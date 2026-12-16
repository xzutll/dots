-- AUTOSTART
-- Original `exec` commands are run at Hyprland start.
hl.on("hyprland.start", function()
  hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'")
  hl.exec_cmd("gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3'")
  hl.exec_cmd("systemctl --user start hyprpolkitagent")
  hl.exec_cmd("fcitx5")
  -- Bar + dashboard + notifications: Quickshell (~/.config/quickshell, shared with sway).
  -- dunst is D-Bus activated; stop it so Quickshell can own the notification name.
  -- Old bar (to go back): hl.exec_cmd("sh ~/.config/hypr/waybar/launch.sh")
  -- MALLOC_CONF: jemalloc settings (no huge pages, freed memory returned quickly); without them qs uses ~100 MB more.
  hl.exec_cmd("systemctl --user stop dunst.service; pkill -x dunst; MALLOC_CONF=thp:never,narenas:2,dirty_decay_ms:1000,muzzy_decay_ms:0,background_thread:true qs")
  -- wallpaper: the one picked in the dashboard (~/.local/state/quickshell/wallpaper), else 1.jpg
  hl.exec_cmd(
    "awww-daemon & sleep 1; w=$(cat ~/.local/state/quickshell/wallpaper 2>/dev/null); [ -f \"$w\" ] || w=~/.config/hypr/Wallpaper/1.jpg; ln -sfn \"$w\" ~/.local/state/quickshell/wallpaper-current; awww img \"$w\" --transition-type grow --transition-pos center --transition-duration 2 --transition-fps 165")
end)
