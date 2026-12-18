-- Nothing OS minimalist keybind map (Hyprland Lua API + Quickshell IPC).
-- All keybinds use Latin physical keysyms so shortcuts stay reliable across US/RU layouts.

local MOD = "SUPER"
local TERMINAL = "kitty"
local FILE_MANAGER = "thunar"
local BROWSER = "helium-browser"
local MESSENGER = "AyuGram"
local CTL = "$HOME/.config/nothing/scripts/nothing-ctl.sh"
local QS = "qs -c nothing ipc call"

-- Core applications
hl.bind(MOD .. " + Return", hl.dsp.exec_cmd(TERMINAL))
hl.bind(MOD .. " + E", hl.dsp.exec_cmd(FILE_MANAGER))
hl.bind(MOD .. " + B", hl.dsp.exec_cmd(CTL .. " launch-browser " .. BROWSER))
hl.bind(MOD .. " + T", hl.dsp.exec_cmd(CTL .. " launch-ayugram " .. MESSENGER))

-- Quickshell Nothing surfaces
hl.bind(MOD .. " + Space", hl.dsp.exec_cmd(QS .. " launcher toggle"))
hl.bind(MOD .. " + D", hl.dsp.exec_cmd(QS .. " launcher toggle"))
hl.bind(MOD .. " + N", hl.dsp.exec_cmd(QS .. " controlCenter toggle"))
hl.bind(MOD .. " + W", hl.dsp.exec_cmd(QS .. " wallpaper toggle"))
hl.bind(MOD .. " + SHIFT + W", hl.dsp.exec_cmd(QS .. " wallpaper next"))
hl.bind(MOD .. " + slash", hl.dsp.exec_cmd(QS .. " cheatsheet toggle"))
hl.bind(MOD .. " + SHIFT + T", hl.dsp.exec_cmd(QS .. " theme toggle"))

-- Clipboard, screenshots, lockscreen, reload
hl.bind(MOD .. " + V", hl.dsp.exec_cmd(CTL .. " cliphist"))
hl.bind(MOD .. " + SHIFT + S", hl.dsp.exec_cmd(CTL .. " screenshot-region"))
hl.bind(MOD .. " + SHIFT + P", hl.dsp.exec_cmd(CTL .. " screenshot-full"))
hl.bind(MOD .. " + L", hl.dsp.exec_cmd(CTL .. " lock"))
hl.bind(MOD .. " + SHIFT + R", hl.dsp.exec_cmd(CTL .. " reload"))

-- Window actions
hl.bind(MOD .. " + Q", hl.dsp.window.close())
hl.bind(MOD .. " + F", hl.dsp.window.fullscreen())
hl.bind(MOD .. " + SHIFT + F", hl.dsp.window.float({ action = "toggle" }))
hl.bind(MOD .. " + P", hl.dsp.window.pin())
hl.bind(MOD .. " + S", hl.dsp.layout("togglesplit"))
hl.bind(MOD .. " + SHIFT + Escape", hl.dsp.exit())

-- Directional focus (Arrows + Vim-style with ALT to avoid colliding with SUPER+L lock)
hl.bind(MOD .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(MOD .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(MOD .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(MOD .. " + down", hl.dsp.focus({ direction = "down" }))
hl.bind(MOD .. " + ALT + H", hl.dsp.focus({ direction = "left" }))
hl.bind(MOD .. " + ALT + L", hl.dsp.focus({ direction = "right" }))
hl.bind(MOD .. " + ALT + K", hl.dsp.focus({ direction = "up" }))
hl.bind(MOD .. " + ALT + J", hl.dsp.focus({ direction = "down" }))

-- Directional window swap
hl.bind(MOD .. " + SHIFT + left", hl.dsp.window.swap({ direction = "left" }))
hl.bind(MOD .. " + SHIFT + right", hl.dsp.window.swap({ direction = "right" }))
hl.bind(MOD .. " + SHIFT + up", hl.dsp.window.swap({ direction = "up" }))
hl.bind(MOD .. " + SHIFT + down", hl.dsp.window.swap({ direction = "down" }))

-- Precision keyboard resize
hl.bind(MOD .. " + CTRL + left", hl.dsp.window.resize({ x = -32, y = 0, relative = true }), { repeating = true })
hl.bind(MOD .. " + CTRL + right", hl.dsp.window.resize({ x = 32, y = 0, relative = true }), { repeating = true })
hl.bind(MOD .. " + CTRL + up", hl.dsp.window.resize({ x = 0, y = -32, relative = true }), { repeating = true })
hl.bind(MOD .. " + CTRL + down", hl.dsp.window.resize({ x = 0, y = 32, relative = true }), { repeating = true })

-- Workspaces 01-09
for i = 1, 9 do
  local key = tostring(i)
  hl.bind(MOD .. " + " .. key, hl.dsp.focus({ workspace = i }))
  hl.bind(MOD .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Mouse window drag/resize
hl.bind(MOD .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(MOD .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Hardware audio, brightness, and media controls (active even when locked)
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(CTL .. " vol-up"), { repeating = true, locked = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(CTL .. " vol-down"), { repeating = true, locked = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(CTL .. " vol-mute"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd(CTL .. " mic-mute"), { locked = true })

hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(CTL .. " bright-up"), { repeating = true, locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(CTL .. " bright-down"), { repeating = true, locked = true })

hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
