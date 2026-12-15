# Read by SDDM when it starts a Wayland session (zsh --login).
# The stock "Sway" session doesn't go through ~/.config/sway/start-sway.sh,
# so Qt apps (Dolphin) missed the qt6ct theme there and showed black file names.
export QT_QPA_PLATFORMTHEME=qt6ct
