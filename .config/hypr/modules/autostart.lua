-- AUTOSTART
-- Original `exec` commands are run at Hyprland start.
hl.on("hyprland.start", function()
  hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'")
  hl.exec_cmd("gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3'")
  hl.exec_cmd("systemctl --user start hyprpolkitagent")
  hl.exec_cmd("fcitx5")
  hl.exec_cmd("hypridle") -- auto lock and screen off (~/.config/hypr/hypridle.conf)
  -- Bar + dashboard + notifications: Quickshell (~/.config/quickshell, shared with sway).
  -- dunst is D-Bus activated; stop it so Quickshell can own the notification name.
  -- Old bar (to go back): hl.exec_cmd("sh ~/.config/hypr/waybar/launch.sh")
  hl.exec_cmd("systemctl --user stop dunst.service; pkill -x dunst; qs")
  -- wallpaper: the one picked in the dashboard (~/.local/state/quickshell/wallpaper), else 1.jpg
  hl.exec_cmd(
    "awww-daemon & sleep 1; w=$(cat ~/.local/state/quickshell/wallpaper 2>/dev/null); [ -f \"$w\" ] || w=~/.config/hypr/Wallpaper/1.jpg; awww img \"$w\" --transition-type grow --transition-pos center --transition-duration 2 --transition-fps 165")
end)
