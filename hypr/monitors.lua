-- Monitor layout configuration.
-- Hardware-agnostic universal fallback so any desktop or laptop boots cleanly.
-- Run `hyprctl monitors` on EndeavourOS and customize in ~/.config/hypr/local.lua.

hl.monitor({
  output = "",
  mode = "preferred",
  position = "auto",
  scale = 1,
})

--[[
-- Example dual-monitor desktop setup (copy into ~/.config/hypr/local.lua):
hl.monitor({
  output = "DP-1",
  mode = "2560x1440@165",
  position = "0x0",
  scale = 1,
})
hl.monitor({
  output = "HDMI-A-1",
  mode = "1920x1080@60",
  position = "2560x0",
  scale = 1,
})

-- Example HiDPI laptop display:
hl.monitor({
  output = "eDP-1",
  mode = "preferred",
  position = "auto",
  scale = 1.25,
})
]]
