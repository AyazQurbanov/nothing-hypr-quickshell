-- Hyprland 0.55+/0.56+ Lua entrypoint (Nothing OS 3/4 Edition)
-- Note: When hyprland.lua exists in ~/.config/hypr/, Hyprland ignores hyprland.conf.

local config_home = os.getenv("XDG_CONFIG_HOME")
if not config_home or config_home == "" then
  config_home = (os.getenv("HOME") or "") .. "/.config"
end

local hypr_dir = config_home .. "/hypr"
package.path = hypr_dir .. "/?.lua;" .. hypr_dir .. "/?/init.lua;" .. package.path

-- Deterministic module load order
require("colors")
require("env")
require("monitors")
require("options")
require("animations")
require("rules")
require("keybinds")
require("gestures")
require("autostart")

-- Optional machine-local overrides (gitignored: create ~/.config/hypr/local.lua)
pcall(require, "local")
