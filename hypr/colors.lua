-- Auto-generated from theme/tokens.json by scripts/sync_tokens.py — do not edit manually.
-- Hyprland 0.55+/0.56+ Lua palette, layout metrics, and motion curves.

local M = {}

M.dark = {
  bgVoid = "#000000",
  bgBase = "#0A0A0A",
  bgSurface = "#141414",
  bgElevated = "#1C1C1E",
  bgPressed = "#262629",
  borderHairline = "#2A2A2D",
  borderStrong = "#3F3F44",
  borderActive = "#E5E5EA",
  borderInactive = "#2A2A2D",
  textPrimary = "#FFFFFF",
  textSecondary = "#B3B3B8",
  textMuted = "#76767C",
  textInverted = "#000000",
  accentRed = "#D71921",
  accentRedHover = "#E62A32",
  accentRedDim = "#3A1012",
  glyphActive = "#FFFFFF",
  glyphInactive = "#262629",
  dotGrid = "#1F1F22",
  statusOk = "#E5E5EA",
  statusWarn = "#D9A441",
  statusError = "#D71921",
  scrim = "#000000C8",
}

M.light = {
  bgVoid = "#FFFFFF",
  bgBase = "#F4F4F4",
  bgSurface = "#EAEAEB",
  bgElevated = "#FFFFFF",
  bgPressed = "#DCDCE0",
  borderHairline = "#D0D0D5",
  borderStrong = "#A1A1A8",
  borderActive = "#0A0A0A",
  borderInactive = "#D0D0D5",
  textPrimary = "#0A0A0A",
  textSecondary = "#48484D",
  textMuted = "#71717A",
  textInverted = "#FFFFFF",
  accentRed = "#D71921",
  accentRedHover = "#B9151C",
  accentRedDim = "#F8DADB",
  glyphActive = "#0A0A0A",
  glyphInactive = "#D6D6DB",
  dotGrid = "#DCDCDE",
  statusOk = "#141414",
  statusWarn = "#A16E16",
  statusError = "#D71921",
  scrim = "#F4F4F4CC",
}

-- Default active theme palette (switchable to M.light if desired)
M.active = M.dark

M.shell = {
  barHeight = 38,
  barOuterMargin = 8,
  barGap = 8,
  panelWidth = 360,
  launcherWidth = 620,
  notificationWidth = 360,
  osdWidth = 264,
  borderWidth = 1,
  windowGapIn = 5,
  windowGapOut = 10,
  windowRadius = 16,
}

M.radii = {
  none = 0,
  xs = 6,
  sm = 10,
  md = 16,
  lg = 22,
  xl = 28,
  pill = 9999,
}

M.motion = {
  durationInstant = 90,
  durationFast = 160,
  durationNormal = 240,
  durationSlow = 360,
  bezierMechanical = { 0.22, 1.0, 0.36, 1.0 },
  bezierSnappy = { 0.3, 0.0, 0.2, 1.0 },
  bezierExit = { 0.4, 0.0, 1.0, 1.0 },
}

function M.rgba(hex_color, alpha_hex)
  local clean = tostring(hex_color or "#000000"):gsub("^#", "")
  if #clean == 8 then
    return "rgba(" .. clean .. ")"
  end
  return "rgba(" .. clean .. (alpha_hex or "ff") .. ")"
end

return M
