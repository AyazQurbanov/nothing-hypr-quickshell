-- Environment variables for Wayland, Qt6/Quickshell, locale, and safe GPU handling.

-- Change to "on" or "off" to override automatic NVIDIA detection.
local NVIDIA_MODE = "auto"

local function has_nvidia_driver()
  local probe = io.open("/proc/driver/nvidia/version", "r")
  if probe then
    probe:close()
    return true
  end
  return false
end

-- Wayland & desktop session
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-- Qt6 & Quickshell native Wayland rendering
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")

-- GTK, SDL, Electron Wayland preference
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- Cursor sizing
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Optional NVIDIA Wayland environment (auto-enabled only when NVIDIA driver is present)
local enable_nvidia = (NVIDIA_MODE == "on") or (NVIDIA_MODE == "auto" and has_nvidia_driver())
if enable_nvidia then
  hl.env("LIBVA_DRIVER_NAME", "nvidia")
  hl.env("GBM_BACKEND", "nvidia-drm")
  hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
  hl.env("NVD_BACKEND", "direct")
end
