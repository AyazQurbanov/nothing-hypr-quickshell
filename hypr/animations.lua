-- Nothing OS mechanical animation curves (damped, crisp, zero bounce).
-- Curve coordinates are synced from theme/tokens.json via colors.lua.

local colors = require("colors")
local mech = colors.motion.bezierMechanical
local snappy = colors.motion.bezierSnappy
local exit_curve = colors.motion.bezierExit

hl.config({
  animations = {
    enabled = true,
  },
})

hl.curve("nothing_mech", {
  type = "bezier",
  points = { { mech[1], mech[2] }, { mech[3], mech[4] } },
})

hl.curve("nothing_snappy", {
  type = "bezier",
  points = { { snappy[1], snappy[2] }, { snappy[3], snappy[4] } },
})

hl.curve("nothing_exit", {
  type = "bezier",
  points = { { exit_curve[1], exit_curve[2] }, { exit_curve[3], exit_curve[4] } },
})

hl.curve("linear", {
  type = "bezier",
  points = { { 0.0, 0.0 }, { 1.0, 1.0 } },
})

hl.animation({
  leaf = "windows",
  enabled = true,
  speed = 3.2,
  bezier = "nothing_mech",
  style = "popin 88%",
})

hl.animation({
  leaf = "windowsOut",
  enabled = true,
  speed = 2.4,
  bezier = "nothing_exit",
  style = "popin 90%",
})

hl.animation({
  leaf = "windowsMove",
  enabled = true,
  speed = 3.0,
  bezier = "nothing_snappy",
})

hl.animation({
  leaf = "fadeIn",
  enabled = true,
  speed = 2.2,
  bezier = "nothing_mech",
})

hl.animation({
  leaf = "fadeOut",
  enabled = true,
  speed = 2.0,
  bezier = "nothing_exit",
})

hl.animation({
  leaf = "border",
  enabled = true,
  speed = 2.6,
  bezier = "linear",
})

hl.animation({
  leaf = "workspaces",
  enabled = true,
  speed = 3.0,
  bezier = "nothing_mech",
  style = "slide",
})

hl.animation({
  leaf = "layers",
  enabled = true,
  speed = 2.4,
  bezier = "nothing_mech",
  style = "fade",
})

hl.animation({
  leaf = "monitorAdded",
  enabled = true,
  speed = 2.8,
  bezier = "nothing_mech",
})
