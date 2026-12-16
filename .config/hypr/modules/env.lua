-- ENVIRONMENT VARIABLES
-- NVIDIA: only with the proprietary driver and no other graphics card
-- (on laptops with two, these would force every app onto the NVIDIA one)
local function read(path)
  local file = io.open(path)
  if not file then return nil end
  local line = file:read("l")
  file:close()
  return line
end

local nvidia = read("/proc/driver/nvidia/version") ~= nil
for i = 0, 9 do
  local vendor = read("/sys/class/drm/card" .. i .. "/device/vendor")
  if vendor and vendor ~= "0x10de" then nvidia = false end
end
if nvidia then
  hl.env("LIBVA_DRIVER_NAME", "nvidia")
  hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
end

hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_IM_MODULE", "fcitx")
hl.env("XMODIFIERS", "@im=fcitx")
hl.env("SDL_IM_MODULE", "fcitx")
