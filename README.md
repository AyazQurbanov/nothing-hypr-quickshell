<div align="center">
  <img src="docs/assets/banner.svg" alt="Nothing OS 3/4 · Hyprland Lua + Quickshell Dotfiles" width="100%" />

  <br /><br />

  <a href="https://github.com/AyazQurbanov/nothing-hypr-quickshell/actions/workflows/validate.yml">
    <img src="https://img.shields.io/github/actions/workflow/status/AyazQurbanov/nothing-hypr-quickshell/validate.yml?branch=main&style=for-the-badge&label=CI%20VALIDATE&color=141414&labelColor=000000" alt="CI Validate" />
  </a>
  <img src="https://img.shields.io/badge/HYPRLAND-0.55%2B%20LUA-FFFFFF?style=for-the-badge&labelColor=0A0A0A" alt="Hyprland 0.55+ Lua" />
  <img src="https://img.shields.io/badge/QUICKSHELL-QT6%20%2F%20QML-141414?style=for-the-badge&labelColor=0A0A0A" alt="Quickshell Qt6 QML" />
  <img src="https://img.shields.io/badge/OS-ENDEAVOUROS%20%2F%20ARCH-141414?style=for-the-badge&labelColor=0A0A0A" alt="EndeavourOS Arch Linux" />
  <img src="https://img.shields.io/badge/LOCALE-EN%20%2F%20RU-D71921?style=for-the-badge&labelColor=0A0A0A" alt="Bilingual EN / RU" />
  <a href="LICENSE">
    <img src="https://img.shields.io/badge/LICENSE-MIT-141414?style=for-the-badge&labelColor=0A0A0A" alt="MIT License" />
  </a>

  <p>
    <strong>OLED monochrome hardware-inspired Wayland desktop</strong> for <strong>EndeavourOS / Arch Linux</strong>.<br />
    Native <code>hyprland.lua</code> (0.55+/0.56+) · Modular Quickshell Qt6 shell · Single-source design tokens · Offline interactive browser preview.
  </p>

  <p>
    <a href="#showcase">Showcase</a> &nbsp;·&nbsp;
    <a href="#design-system">Design System</a> &nbsp;·&nbsp;
    <a href="#wallpaper-studio">Wallpaper Studio</a> &nbsp;·&nbsp;
    <a href="#keybinds">Keybinds</a> &nbsp;·&nbsp;
    <a href="#quick-start">Quick Start</a> &nbsp;·&nbsp;
    <a href="docs/ENDEAVOUROS_BRINGUP.md">Bring-Up Checklist</a>
  </p>
</div>

---

> [!IMPORTANT]
> **Hyprland Version Requirement:** Native `hyprland.lua` requires **Hyprland 0.55+**. Check `hyprctl version` on EndeavourOS before launching. When `~/.config/hypr/hyprland.lua` exists, Hyprland ignores `hyprland.conf` completely. Launch via `start-hyprland`.

---

<a id="showcase"></a>
## ( 01 ) Showcase

### OLED Dark · Top Bar + Control Center + Kitty
<p align="center">
  <img src="docs/assets/preview-dark.png" alt="Nothing OS OLED Dark Desktop with Control Center and Kitty" width="100%" />
</p>

<table>
  <tr>
    <td width="50%" align="center">
      <img src="docs/assets/preview-wallpaper.png" alt="Wallpaper Studio Popup (SUPER + W)" width="100%" />
      <br /><sub><strong>Wallpaper Studio (<code>SUPER + W</code>)</strong> — live preview &amp; 6 Nothing presets</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/assets/preview-light.png" alt="Crisp Light Theme and App Launcher (SUPER + Space)" width="100%" />
      <br /><sub><strong>Crisp Light + Launcher (<code>SUPER + Space</code>)</strong> — RU/EN search &amp; <code>=calc</code></sub>
    </td>
  </tr>
  <tr>
    <td colspan="2" align="center">
      <img src="docs/assets/preview-lock.png" alt="Nothing OS Lockscreen (SUPER + L)" width="82%" />
      <br /><sub><strong>Lockscreen (<code>SUPER + L</code>)</strong> — native <code>WlSessionLock</code> + PAM, stacked <code>Doto</code> clock &amp; Glyph battery ring</sub>
    </td>
  </tr>
</table>

---

<a id="design-system"></a>
## ( 02 ) Design System

Built around strict **Nothing OS 3/4** industrial design rules — zero neon gradients, zero milky blur haze, zero Cyrillic tofu boxes.

| Principle | Implementation |
| :--- | :--- |
| **OLED Monochrome + Hairlines** | Pure `#000000` / `#0A0A0A` / `#141414` / `#1C1C1E` layers separated by `1px` `#2A2A2D` borders. Instant live **OLED Dark / Crisp Light** switching via Control Center or `SUPER + SHIFT + T`. |
| **Nothing Red Discipline** | `#D71921` is strictly budgeted to **≤ 3 focal elements per viewport** (urgent workspace dot, critical notification dot, muted mic/audio signal, power hover). |
| **Concentric Hardware Geometry** | Capsules (`9999px`) and hardware cards (`16–28px`) following `outerRadius = innerRadius + padding`. |
| **Glyph & Dot-Matrix Language** | Segmented Glyph sliders for volume, brightness, media progress, notification countdowns, and lockscreen battery ring. |
| **Bilingual RU/EN & Zero-Tofu Rule** | 100% open-source **OFL** typography (`Doto` + `Inter` + `JetBrains Mono` + `Noto Sans`). `DotMatrixText.qml` automatically detects `/[\u0400-\u04FF]/` so `Doto` renders **Latin/digits only** while Cyrillic seamlessly uses `Inter` / `JetBrains Mono`. Zero proprietary `NDot`/`NType` files in Git. |
| **Hardware-Adaptive** | Automatically hides battery & backlight controls on desktop PCs without batteries/backlights; auto-detects NVIDIA via `/proc/driver/nvidia/version`. |

### Single Source of Truth (`theme/tokens.json`)

Edit colors, radii, spacing, typography, or motion curves **once** in [`theme/tokens.json`](theme/tokens.json) and sync every target cleanly:

```mermaid
flowchart LR
  T["theme/tokens.json"] --> S["scripts/sync_tokens.py"]
  S --> H["hypr/colors.lua & hyprlock.conf"]
  S --> Q["quickshell/nothing/theme/*"]
  S --> K["kitty/nothing.conf"]
  S --> P["preview/tokens.css & tokens.js"]
```

```bash
python scripts/sync_tokens.py          # regenerate all 7 targets
python scripts/sync_tokens.py --check  # verify byte-for-byte parity (used in CI)
```

---

<a id="wallpaper-studio"></a>
## ( 03 ) Wallpaper Studio

Press **`SUPER + W`** to slide up the bottom-docked **Wallpaper Studio** (leaving the upper desktop clear for live real-time preview) or **`SUPER + SHIFT + W`** to quick-cycle with a bottom OSD pill (`WALL · 02`):

- **6 Procedural Monochrome Presets** (adapt dynamically to Dark & Light themes, zero copyrighted media):
  - `01` **Glyph Rings** · Концентрические кольца
  - `02` **Dot Horizon** · Точечная волна
  - `03` **Matrix Grid** · Инженерная сетка
  - `04` **Radial Pulse** · Акустический импульс
  - `05` **Diagonal Scan** · Диагональный растр
  - `06` **Pure OLED** · Чистый минимализм
- **Custom Wallpapers:** Drop any `.png`, `.jpg`, or `.webp` into `~/Pictures/Wallpapers/` — `WallpaperService.qml` scans them automatically and renders live 16:9 thumbnails.
- **Zero-Friction Keyboard Flow:** `←/→/↑/↓` or `1–6` live-previews on the desktop · `Enter` saves to `~/.local/state/nothing/wallpaper.json` · `Esc` reverts cleanly · `R` rescans local files.

---

<a id="keybinds"></a>
## ( 04 ) Keybinds

All keybinds in [`hypr/keybinds.lua`](hypr/keybinds.lua) use Latin physical keysyms so shortcuts stay reliable regardless of active `EN` / `RU` layout (`Alt + Shift` default toggle in `hypr/options.lua`). Press **`SUPER + /`** anytime for the interactive bilingual cheat sheet.

| Shortcut | Action |
| :--- | :--- |
| `SUPER + Enter` | Open terminal (`kitty`) |
| `SUPER + B` | Open browser (`helium-browser`) |
| `SUPER + T` | Open messenger (`AyuGram Desktop`) |
| `SUPER + E` | File manager (`thunar`) |
| `SUPER + Space` / `SUPER + D` | Toggle App Launcher (`DesktopEntries`, `=calc`, `>cmd`) |
| `SUPER + N` | Toggle Control Center (Wi-Fi, BT, DND, Dark/Light, Glyph sliders, MPRIS, CPU/RAM/TEMP) |
| `SUPER + W` | Toggle **Wallpaper Studio** popup with live previews |
| `SUPER + Shift + W` | Quick-cycle next wallpaper (+ OSD pill) |
| `SUPER + V` | Clipboard history (`cliphist` mode inside Launcher) |
| `SUPER + /` | Toggle bilingual Keybind Cheat Sheet |
| `SUPER + Shift + T` | Toggle Nothing **OLED Dark / Crisp Light** theme |
| `Alt + Shift` | Switch keyboard layout (`EN` / `RU`) + OSD pill |
| `SUPER + Q` | Close active window |
| `SUPER + F` / `SUPER + Shift + F` | Fullscreen / Toggle floating |
| `SUPER + P` / `SUPER + S` | Pin floating window / Toggle dwindle split |
| `SUPER + 1..9` / `SUPER + Shift + 1..9` | Focus workspace / Move window to workspace |
| `SUPER + Arrows` / `SUPER + Shift + Arrows` | Move focus / Swap window (`CTRL`: precision resize) |
| `SUPER + Shift + S` / `SUPER + Shift + P` | Region screenshot (`grim` + `slurp` + `satty`) / Fullscreen |
| `SUPER + L` | Lock screen (`WlSessionLock` + PAM -> `hyprlock` fallback) |
| `SUPER + Shift + R` | Reload Hyprland Lua + restart Quickshell |
| `XF86Audio*` / `XF86MonBrightness*` | Volume, mic mute, brightness + live Quickshell OSD |

---

## ( 05 ) Offline Browser Preview (Windows / macOS / Linux)

Test the entire Nothing OS interface before installing EndeavourOS by opening [`preview/index.html`](preview/index.html) directly in any browser (works offline via `file://`, zero build step):

- Click any surface from the bottom `DRY-RUN` dock or use shortcuts: `Alt+W` (Wallpaper Studio + local image upload), `Alt+C` (Control Center), `Alt+Space` (Launcher + `=1440/16` calculator), `Alt+L` (Lockscreen), `Alt+/` (Keybinds).
- Toggle **Dark/Light** and **Laptop/PC** hardware mode live and inspect the **RED BUDGET** counter.
- Direct scene URLs: `?scene=dark-cc`, `?scene=wallpaper`, `?scene=light-launcher`, `?scene=lock` (add `&clean=1` to hide the dry-run dock).

---

<a id="quick-start"></a>
## ( 06 ) Quick Start (EndeavourOS)

```bash
git clone https://github.com/AyazQurbanov/nothing-hypr-quickshell.git ~/nothing-hypr-quickshell
cd ~/nothing-hypr-quickshell

# 1. Safe dry-run: inspect every planned symlink, package, and backup path
./install.sh --dry-run

# 2. Opt-in package install (pacman + AUR: ttf-doto, helium-browser-bin, ayugram-desktop-bin) + symlinks + backup
./install.sh --install-packages

# 3. Start Hyprland from TTY (Display Manager is never modified silently)
start-hyprland
```

To cleanly unlink and restore a previous backup:
```bash
./uninstall.sh --dry-run --restore ~/.config/.backup-nothing-<TIMESTAMP>
./uninstall.sh --restore ~/.config/.backup-nothing-<TIMESTAMP>
```

> Read [`docs/ENDEAVOUROS_BRINGUP.md`](docs/ENDEAVOUROS_BRINGUP.md) for the complete first-boot runbook (`qmllint`, `luac -p`, `shellcheck`, monitor overrides in `hypr/local.lua`, NVIDIA check, Fontconfig check, and PAM lockscreen verification).

---

<details>
<summary><strong>( 07 ) Repository Architecture</strong></summary>

```text
.
├── theme/tokens.json                       # Canonical OLED Dark + Crisp Light tokens
├── scripts/
│   ├── sync_tokens.py                      # Token generator & --check verifier
│   └── nothing-ctl.sh                      # Hardware/session control helper + qs IPC
├── hypr/
│   ├── hyprland.lua                        # Thin entrypoint (+ optional local.lua hook)
│   ├── colors.lua                          # [Generated] palette, layout metrics, bezier curves
│   ├── env.lua                             # Wayland/Qt6/cursor env + auto NVIDIA detection
│   ├── monitors.lua                        # Universal fallback + dual/HiDPI templates
│   ├── options.lua                         # General, decoration, input (us,ru), dwindle, misc
│   ├── animations.lua                      # Mechanical damped curves (hl.curve + hl.animation)
│   ├── rules.lua                           # Modern hl.window_rule + hl.layer_rule
│   ├── keybinds.lua                        # Conflict-free keymap + qs IPC
│   ├── gestures.lua                        # 1:1 trackpad workspace swipes (hl.gesture)
│   ├── autostart.lua                       # dbus/systemd env, hyprpolkitagent, cliphist, qs
│   └── hyprlock.conf                       # [Generated] optional fallback locker
├── quickshell/nothing/
│   ├── shell.qml                           # ShellRoot, multi-monitor Variants, typed IpcHandlers
│   ├── theme/                              # Theme.qml (FileView watchChanges + TokensDefaults.js)
│   ├── services/                           # Config, MockState, Hypr, Audio, Net, BT, SysStats, SystemState, WallpaperService
│   ├── components/                         # NothingCard, PillButton, GlyphBar, DotMatrixText, DotGridBg, IconGlyph
│   └── modules/                            # bar, control, launcher, notifications, osd, lockscreen, wallpaper (+WallpaperPicker), cheatsheet
├── kitty/                                  # kitty.conf + generated nothing.conf
├── packages/                               # pacman.txt + aur.txt (OFL fonts only)
├── preview/                                # Offline interactive prototype (index.html)
├── docs/
│   ├── ENDEAVOUROS_BRINGUP.md              # First-boot checklist & native Linux linters
│   └── assets/                             # SVG hero banner & 1440x900 showcase screenshots
├── .github/workflows/validate.yml          # Automated CI: tokens, strict audit, JS, ShellCheck, luac
├── install.sh / uninstall.sh               # Safe backup-first installer & restorer
└── LICENSE                                 # MIT License
```

</details>

---

<div align="center">
  <sub>Typography: <a href="https://fonts.google.com/specimen/Doto">Doto</a> (OFL) · <a href="https://rsms.me/inter/">Inter</a> (OFL) · <a href="https://www.jetbrains.com/lp/mono/">JetBrains Mono</a> (OFL) · <a href="https://fonts.google.com/noto">Noto Sans</a> (OFL)</sub><br />
  <sub>Released under the <a href="LICENSE">MIT License</a> · Crafted for EndeavourOS Wayland</sub>
</div>
