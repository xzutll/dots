-- Programs used by the keybindings
return {
  terminal = "kitty",
  fileManager = "thunar",
  -- Caelestia style app launcher (~/.config/quickshell/Launcher.qml); hyprland-run if Quickshell is not running
  menu = "qs ipc call launcher toggle || hyprland-run",
}
