-- Core Hyprland options: Nothing OS geometry, OLED hairline borders, bilingual RU/EN input.

local colors = require("colors")

-- Bilingual keyboard configuration (English + Russian).
-- Alternatives for KB_OPTIONS:
--   "grp:alt_shift_toggle"  (default; keeps SUPER+Space free for App Launcher)
--   "grp:caps_toggle"       (CapsLock toggle)
--   "grp:win_space_toggle"  (remaps SUPER+Space; move launcher to SUPER+D if chosen)
local KB_LAYOUT = "us,ru"
local KB_OPTIONS = "grp:alt_shift_toggle"

hl.config({
  general = {
    gaps_in = colors.shell.windowGapIn,
    gaps_out = colors.shell.windowGapOut,
    border_size = colors.shell.borderWidth,
    col = {
      active_border = colors.rgba(colors.active.borderActive, "ee"),
      inactive_border = colors.rgba(colors.active.borderInactive, "cc"),
    },
    layout = "dwindle",
    resize_on_border = true,
    allow_tearing = false,
  },

  decoration = {
    rounding = colors.shell.windowRadius,
    active_opacity = 1.0,
    inactive_opacity = 1.0,
    -- Authentic Nothing OS prefers crisp solid OLED + 1px hairlines over heavy blur/shadows.
    blur = {
      enabled = false,
    },
    shadow = {
      enabled = false,
    },
  },

  input = {
    kb_layout = KB_LAYOUT,
    kb_variant = "",
    kb_model = "",
    kb_options = KB_OPTIONS,
    kb_rules = "",
    follow_mouse = 1,
    sensitivity = 0,
    repeat_delay = 250,
    repeat_rate = 35,
    touchpad = {
      natural_scroll = true,
      tap_to_click = true,
      disable_while_typing = true,
    },
  },

  dwindle = {
    pseudotile = true,
    preserve_split = true,
    smart_split = false,
  },

  misc = {
    force_default_wallpaper = 0,
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
    vrr = 1,
    mouse_move_enables_dpms = true,
    key_press_enables_dpms = true,
    background_color = colors.rgba(colors.active.bgVoid, "ff"),
  },

  xwayland = {
    force_zero_scaling = true,
  },
})
