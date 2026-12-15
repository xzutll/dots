-- Programs used by the keybindings
return {
  terminal = "kitty",
  fileManager = "dolphin",
  -- Windows 10 style Start menu (~/.config/quickshell/StartMenu.qml); rofi if Quickshell is not running
  menu = "qs ipc call startmenu toggle || rofi -show drun",
}
