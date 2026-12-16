-- Programs used by the keybindings
return {
  terminal = "kitty",
  fileManager = "dolphin",
  -- Caelestia style app launcher (~/.config/quickshell/Launcher.qml); hyprland-run if Quickshell is not running
  menu = "qs ipc call launcher toggle || hyprland-run",
}
