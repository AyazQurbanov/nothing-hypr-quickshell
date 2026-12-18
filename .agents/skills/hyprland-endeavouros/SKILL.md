---
name: hyprland-endeavouros
description: >-
  Use when authoring, reviewing, or debugging Hyprland configuration files
  (hyprland.lua, monitors, keybinds, window/layer rules, animations, gestures,
  autostart), EndeavourOS Arch package manifests, portals, polkit, audio/network
  integration, RU/EN keyboard layouts, or GPU/NVIDIA environment variables.
---

# Hyprland + EndeavourOS Engineering Skill

Target **Arch Linux / EndeavourOS** running modern **Hyprland 0.55+/0.56+** (`hyprland.lua` Lua configuration API) with **Quickshell**.

## 1. Critical Version Context (2026)

- Hyprland **0.55+** moved from legacy `hyprland.conf` (Hyprlang) to **Lua (`~/.config/hypr/hyprland.lua`)** as the primary configuration engine.
- If `hyprland.lua` exists in `~/.config/hypr/`, Hyprland **ignores `hyprland.conf`** completely — never ship a conflicting pair.
- **Launch wrapper:** prefer `start-hyprland` (from Hyprland 0.53+) over bare `Hyprland` in TTY/login examples.
- **Verify exact API names** against `https://wiki.hypr.land` / `https://hypr.land` if uncertain about any field in `hl.config`, `hl.dsp`, `hl.window_rule`, `hl.layer_rule`, `hl.gesture`, or `hl.animation`.
- Document a fallback note in `README.md` instructing the user to check `hyprctl version` on EndeavourOS first (in case an older ISO snapshot precedes 0.55).

## 2. Modular File Architecture (`hypr/`)

Keep `~/.config/hypr/` cleanly modularized using native Lua `require`:

```text
hypr/
├── hyprland.lua            # Thin entrypoint: requires modules in deterministic order
├── colors.lua              # Generated/synced from theme/tokens.json (NO magic hex elsewhere)
├── env.lua                 # hl.env() — Wayland, Qt6/Quickshell, cursor, locale, optional NVIDIA block
├── monitors.lua            # Safe hardware-agnostic fallback + commented dual-monitor template
├── options.lua             # hl.config() — general, decoration, input (us,ru), dwindle/master, misc
├── animations.lua          # Crisp mechanical Nothing OS curves + hl.animation() leaves
├── rules.lua               # hl.window_rule() + hl.layer_rule() for Quickshell & floating utils
├── keybinds.lua            # hl.bind() via hl.dsp + Quickshell IPC triggers
├── gestures.lua            # hl.gesture() 1:1 trackpad rules (NO removed workspace_swipe vars!)
└── autostart.lua           # hl.on("hyprland.start", ...) — dbus/portal env, polkit, qs, cliphist
```

## 3. Verified Lua Syntax Patterns

- Config tables: `hl.config({ general = { ... }, decoration = { ... }, input = { ... } })`.
- Environment: `hl.env("XCURSOR_SIZE", "24")` (use `os.getenv("...")` to read host env vars).
- Startup: `hl.on("hyprland.start", function() hl.exec_cmd("quickshell") end)` (`hl.exec_cmd` spawns async; no `& disown`).
- Monitors: `hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })` as universal fallback.
- Keybinds: `hl.bind("SUPER + Q", hl.dsp.exec_cmd("kitty"))` and `hl.bind("SUPER + C", hl.dsp.window.close())`.
- Window rules: `hl.window_rule({ name = "pavucontrol-float", match = { class = "org.pulseaudio.pavucontrol" }, float = true })`.
- Layer rules: `hl.layer_rule({ match = { namespace = "nothing-bar" }, blur = false })` (check exact effect key against live docs before finalizing!).
- Animations & gestures: `hl.animation({ leaf = "windows", enabled = true, speed = 4, ... })` and `hl.gesture({ action = "workspace", direction = "left", fingers = 3 })`.

## 4. Forbidden Legacy Patterns

- `windowrulev2 = ...` (removed/merged into `windowrule` / `hl.window_rule`).
- `gestures:workspace_swipe`, `workspace_swipe_fingers`, `workspace_swipe_min_fingers` (removed).
- `animations:first_launch_animation` (replaced by `monitorAdded` leaf).
- `decoration:shadow:ignore_window` (dropped; default behavior).
- Unscoped `exec-once = waybar` / `dunst` / `swaync` / `mako` competing with Quickshell's notification server and bar!

## 5. EndeavourOS Essentials & Bilingual Setup

- Read [packages.endeavouros.md](./references/packages.endeavouros.md) for the exact `pacman` + `yay` package list.
- **Keyboard (`us,ru`):** set `kb_layout = "us,ru"`, `kb_options = "grp:alt_shift_toggle"` (configurable constant at top of `options.lua`, easy to swap to `grp:caps_toggle` or `grp:win_space_toggle`). Ensure keybinds use physical/Latin keys cleanly so shortcuts still work when the layout is switched to Russian!
- **Desktop Services:**
  - Audio: `pipewire`, `wireplumber`, `pipewire-pulse`, `playerctl`
  - Portals: `xdg-desktop-portal-hyprland`, `xdg-desktop-portal-gtk`
  - Auth: `hyprpolkitagent` (started cleanly on `hyprland.start`)
  - Clipboard: `wl-clipboard`, `cliphist`
  - Screenshots: `grim`, `slurp`, `satty` (or `swappy`)
  - Brightness/Power: `brightnessctl`, `upower`, `power-profiles-daemon`
  - Network/BT: `NetworkManager` (EndeavourOS default), `bluez`, `bluez-utils`
  - Qt/GTK consistency: `qt6ct`, `adw-gtk-theme`, dark monochrome defaults + `breeze`/`papirus` or `Colloid` optional icons
  - Fonts: `ttf-jetbrains-mono-nerd`, `inter-font`, `noto-fonts`, `noto-fonts-emoji`, and `ttf-doto` / Google Fonts install helper (check AUR availability or include safe download instruction with OFL attribution — do **not** vendor proprietary NDot!)
- **GPU Safety:** put NVIDIA env vars (`LIBVA_DRIVER_NAME`, `GBM_BACKEND`, `__GLX_VENDOR_LIBRARY_NAME`) in a **commented/auto-toggleable** section (`local enable_nvidia = false` or `/proc/driver/nvidia/version` check in Lua!) so AMD/Intel laptops don't break on boot.
- **No Unwired Services:** if `hypridle` / `hyprlock` are shipped as fallback alongside Quickshell lockscreen, avoid running two idle daemons or two notification daemons simultaneously.

## 6. Keybind Ergonomics (Nothing Minimalist Map)

Keep keybinds documented in one table (and wire a `SUPER + /` cheat-sheet overlay in Quickshell if built):
- `SUPER + Return` — terminal (`kitty` / `ghostty`)
- `SUPER + Space` or `SUPER + D` — Quickshell app launcher (`qs ipc call launcher toggle`)
- `SUPER + N` — Control Center / Notification Drawer (`qs ipc call controlCenter toggle`)
- `SUPER + V` — clipboard history (`cliphist`)
- `SUPER + L` — lock screen (`qs ipc call lock lock` or `hyprlock`)
- `SUPER + Q` — close active window
- `SUPER + F` / `SUPER + Shift + F` — fullscreen / toggle float
- `SUPER + 1..9` / `SUPER + Shift + 1..9` — switch / move to workspace
- `SUPER + H/J/K/L` (and Arrow keys) — focus movement
- `SUPER + Shift + S` — region screenshot (`grim` + `slurp` -> clipboard + optional annotate)
- Hardware keys (`XF86Audio*`, `XF86MonBrightness*`) — locked (`locked = true` / repeat) invoking `wpctl` / `brightnessctl` + triggering Quickshell OSD
- `SUPER + Shift + R` — reload Hyprland + Quickshell
