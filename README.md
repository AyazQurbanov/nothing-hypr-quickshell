# Nothing OS 3/4 — Hyprland (Lua) + Quickshell Dotfiles

Production-ready **EndeavourOS / Arch Linux** Wayland dotfiles combining **Hyprland 0.55+/0.56+ native Lua configuration (`hyprland.lua`)**, a full modular **Quickshell (Qt6 / QML)** desktop shell, **Kitty** terminal theming, and a **Windows dry-run browser preview** — all driven from a single design token source (`theme/tokens.json`).

> **Hyprland Version Check (Important):** Run `hyprctl version` on EndeavourOS before launching. Native `hyprland.lua` requires **Hyprland 0.55+**. When `~/.config/hypr/hyprland.lua` exists, Hyprland ignores `hyprland.conf` completely. Always launch via `start-hyprland`.

---

## Design Principles (Nothing OS 3/4)

- **OLED Monochrome + Singular Red:** `#000000` / `#0A0A0A` / `#141414` / `#1C1C1E` surfaces separated by crisp `1px` hairline borders (`#2A2A2D`) — zero glassmorphism haze or neon gradients. Live **OLED Dark / Crisp Light** theme toggle included.
- **Strict Nothing Red (`#D71921`) Discipline:** Reserved for at most 2–3 focal signals per viewport (urgent workspace dot, critical notification dot, muted mic/audio indicator, destructive power hover).
- **Concentric Geometry:** Hardware pills (`9999px`) and rounded cards (`16–28px`) following `outerRadius = innerRadius + padding`.
- **Glyph & Dot-Matrix Signature:** Segmented Glyph sliders for volume, brightness, media progress, notification countdowns, and lockscreen battery ring; procedural monochrome dot-matrix + concentric ring wallpaper (`Wallpaper.qml`).
- **Bilingual RU/EN (`us,ru`) & Zero-Tofu Cyrillic Rule:** Open-source **OFL** fonts only (`Doto` + `Inter` + `JetBrains Mono` + `Noto Sans`). `DotMatrixText.qml` inspects `/[\u0400-\u04FF]/` automatically so `Doto` renders **Latin & digits only**, while every Russian string renders cleanly in `Inter` / `JetBrains Mono`. Zero proprietary `NDot`/`NType` files are redistributed.

---

## Single Source of Truth (`theme/tokens.json`)

Edit palette, radii, spacing, typography, or motion **once** in `theme/tokens.json`, then regenerate every target cleanly:

```bash
python scripts/sync_tokens.py
python scripts/sync_tokens.py --check
```

Generated targets:
- `hypr/colors.lua` — Hyprland borders, gaps, rounding, and bezier curves
- `hypr/hyprlock.conf` — Optional Nothing-styled `hyprlock` fallback
- `quickshell/nothing/theme/tokens.json` — Live-watched token mirror for `Theme.qml`
- `quickshell/nothing/theme/TokensDefaults.js` — Frame-0 synchronous fallback for `Theme.qml`
- `kitty/nothing.conf` — Kitty monochrome OLED palette
- `preview/tokens.css` & `preview/tokens.js` — Offline Windows preview styling

---

## Repository Structure

```text
.
├── theme/tokens.json                 # Canonical Nothing OS OLED Dark + Crisp Light tokens
├── scripts/
│   ├── sync_tokens.py                # Token generator & --check verifier (stdlib Python 3)
│   └── nothing-ctl.sh                # Volume/brightness/mic/screenshot/cliphist/lock/reload + qs IPC
├── hypr/
│   ├── hyprland.lua                  # Entrypoint requiring all Lua modules + optional local.lua
│   ├── colors.lua                    # [Generated] palette, metrics, curves
│   ├── env.lua                       # Wayland/Qt6/cursor env + auto-safe NVIDIA detection
│   ├── monitors.lua                  # Universal monitor fallback + dual/HiDPI templates
│   ├── options.lua                   # General, decoration, input (us,ru), dwindle, misc
│   ├── animations.lua                # Mechanical damped bezier curves (hl.curve + hl.animation)
│   ├── rules.lua                     # Modern hl.window_rule + hl.layer_rule (Quickshell namespaces)
│   ├── keybinds.lua                  # Conflict-free keymap + hardware keys + qs IPC
│   ├── gestures.lua                  # 1:1 trackpad workspace swipes (hl.gesture)
│   ├── autostart.lua                 # dbus/systemd env, hyprpolkitagent, cliphist, qs -c nothing
│   └── hyprlock.conf                 # [Generated] optional fallback locker
├── quickshell/nothing/
│   ├── shell.qml                     # ShellRoot, multi-monitor Variants, typed IpcHandlers
│   ├── theme/                        # Theme.qml (FileView watchChanges + TokensDefaults.js)
│   ├── services/                     # Config, MockState, Hypr, Audio (PipeWire+PwObjectTracker), Net, BT, SysStats, SystemState (single NotificationServer)
│   ├── components/                   # NothingCard, PillButton, GlyphBar, DotMatrixText, DotGridBg, IconGlyph
│   └── modules/                      # bar, control, launcher, notifications, osd, lockscreen (WlSessionLock+PAM), wallpaper, cheatsheet
├── kitty/                            # kitty.conf + generated nothing.conf
├── packages/                         # pacman.txt + aur.txt (OFL fonts only)
├── preview/                          # Interactive offline Windows dry-run prototype (index.html)
├── docs/ENDEAVOUROS_BRINGUP.md       # Step-by-step first-boot & native linter checklist
├── install.sh                        # Safe installer (--dry-run, --symlink, --backup, --install-packages, --no-dm)
└── uninstall.sh                      # Safe symlink cleanup & timestamped backup restore
```

---

## Windows Dry-Run Preview (`preview/index.html`)

Before moving to EndeavourOS, open `preview/index.html` directly in any browser on Windows (works offline via `file://`, zero build step):

- Test **every shell surface**: Top Bar, Workspaces `01–09`, Control Center (live Dark/Light toggle, interactive Glyph volume/brightness sliders, MPRIS card), App Launcher (RU/EN filter, `=1440/16` calculator, `TAB` clipboard mode), Notifications (normal RU toast + critical red dot), Bottom OSD, Lockscreen (`23` / `46` `Doto` clock + dot passcode), and Keybind Cheat Sheet.
- Toggle **Laptop / Desktop PC** mode in the bottom dock to verify automatic hiding of battery & backlight widgets.
- Watch the live **RED BUDGET** indicator verify compliance with the `<= 3` Nothing Red elements rule.

Static validation on Windows (Python 3.13 stdlib only):

```powershell
python scripts/sync_tokens.py --check
python .agents/skills/windows-dryrun-and-validate/scripts/validate_dotfiles.py --strict
```

---

## Keybind Reference

| Shortcut | Action |
| :--- | :--- |
| `SUPER + Enter` | Open terminal (`kitty`) |
| `SUPER + E` | File manager (`thunar`) |
| `SUPER + Space` / `SUPER + D` | Toggle Quickshell App Launcher (`=calc`, `>cmd`) |
| `SUPER + N` | Toggle Control Center |
| `SUPER + W` | Toggle Wallpaper Studio popup with live previews (`~/Pictures/Wallpapers` + 6 Nothing presets) |
| `SUPER + Shift + W` | Quick-cycle next wallpaper with OSD indicator |
| `SUPER + V` | Clipboard history (`cliphist` mode in Launcher) |
| `SUPER + /` | Toggle bilingual Keybind Cheat Sheet |
| `SUPER + Shift + T` | Toggle Nothing OLED Dark / Crisp Light theme |
| `Alt + Shift` | Switch keyboard layout (`EN` / `RU`) + OSD pill |
| `SUPER + Q` | Close active window |
| `SUPER + F` / `SUPER + Shift + F` | Fullscreen / Toggle floating |
| `SUPER + P` / `SUPER + S` | Pin floating window / Toggle dwindle split |
| `SUPER + 1..9` / `SUPER + Shift + 1..9` | Focus workspace / Move window to workspace |
| `SUPER + Arrows` / `SUPER + Shift + Arrows` | Move focus / Swap window (`CTRL`: resize) |
| `SUPER + Shift + S` / `SUPER + Shift + P` | Region screenshot (`grim`+`slurp`+`satty`) / Fullscreen |
| `SUPER + L` | Lock screen (`WlSessionLock` -> `hyprlock` fallback) |
| `SUPER + Shift + R` | Reload Hyprland Lua + restart Quickshell |
| `XF86Audio*` / `XF86MonBrightness*` | Volume, mic mute, brightness + live Quickshell OSD |

---

## Quick Start on EndeavourOS

```bash
git clone https://github.com/AyazQurbanov/nothing-hypr-quickshell.git ~/nothing-hypr-quickshell
cd ~/nothing-hypr-quickshell

# 1. Inspect every planned action safely (modifies nothing)
./install.sh --dry-run

# 2. Install packages (opt-in) and symlink configs with automatic timestamped backup
./install.sh --install-packages

# 3. Launch from TTY (or choose Hyprland in your existing Display Manager)
start-hyprland
```

For full post-install verification (`qmllint`, `luac -p`, `shellcheck`, monitor setup, NVIDIA check, fonts, and rollback), read [`docs/ENDEAVOUROS_BRINGUP.md`](docs/ENDEAVOUROS_BRINGUP.md).
