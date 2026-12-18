---
name: nothing-os-design
description: >-
  Use when designing, theming, reviewing, or refining any visual element of the
  Hyprland + Quickshell desktop in the Nothing OS (Nothing Phone) aesthetic:
  palette tokens, typography, dot-matrix accents, pill/capsule geometry,
  Glyph-inspired indicators, lockscreen clock, wallpapers, motion curves, or
  the HTML/CSS visual preview.
---

# Nothing OS Design System

Design an authentic **Nothing OS 3.x / 4.x** hardware-inspired desktop shell — crisp OLED monochrome, architectural grid discipline, restrained red focal dots, and zero generic "Linux rice" slop.

## 1. Single Source of Truth

- Seed `theme/tokens.json` from [tokens.example.json](./references/tokens.example.json).
- Derive **all** downstream palettes from `theme/tokens.json`:
  - Quickshell `Theme.qml` (singleton)
  - Hyprland `hypr/colors.lua`
  - Terminal (`kitty` / `ghostty` / `foot`) & launcher/editor snippets
  - Interactive Windows preview `preview/index.html`
- Never scatter raw hex values inside UI widget files.

## 2. Core Visual Principles

1. **OLED Monochrome + Singular Red:**
   - Primary surfaces are `#000000`, `#0A0A0A`, `#141414`, `#1C1C1E` separated by **1px hairline borders** (`#2A2A2D`), **not** heavy drop shadows or milky glassmorphism.
   - Use **Nothing Red (`#D71921`)** with extreme discipline — **at most 2–3 focal elements per viewport** (e.g., active recording/mute dot, urgent badge, primary destructive button, live media dot, or active toggle indicator). Everything else stays monochrome white/gray.
   - Provide an optional crisp **Light Theme** token map (`#F4F4F4` / `#FFFFFF` / `#0A0A0A` / `#D71921`) switched via `Theme.isDark`.
2. **Concentric Geometry & Pill Rhythm:**
   - Use **circles**, **capsules/pills (`9999`)**, and **generously rounded hardware cards (`16–28px`)**.
   - Enforce `outerRadius = innerRadius + padding` so nested buttons inside cards never look pinched or mismatched.
   - Top bar uses clean floating modular pills (or a single precision hairline bar with capsule clusters) — maintain uniform outer margin (`8px`) and inner gaps (`8px`).
3. **Dot-Matrix & Glyph Signature:**
   - Subtle dotted canvas backgrounds (`dotGrid`, ~18–25% opacity) inside cards, widgets, OSDs, or lockscreen wallpaper — never overpowering body text.
   - **Glyph-inspired indicators:** render volume, brightness, battery, media progress, and workspace timers as crisp segmented dot/bar arrays (bright `#FFFFFF` active segments vs `#262629` inactive segments, single `#D71921` dot for alerts/mute/recording).
   - Use editorial Nothing punctuation sparingly for hardware headers: `( 01 )`, `CPU · 42%`, `SYS / 2026`.
4. **Typography & Mandatory Cyrillic Rule:**
   - **`Doto`** (OFL dot-matrix font, Google Fonts) and **`Space Grotesk`** do **NOT** natively support Cyrillic. Proprietary `NDot` also lacks reliable Cyrillic and carries licensing restrictions — do **not** redistribute proprietary fonts in Git.
   - **`JetBrains Mono`** has full native Cyrillic. **`Inter`** and **`Noto Sans`** have full native Cyrillic.
   - **Strict Pairing:**
     - `displayDot` (`Doto`, fallback `JetBrains Mono`): **Latin & digits ONLY** (clocks `23:46`, workspace `01–09`, KPI `64%`, `VOL`, `BAT`, `WIFI`).
     - `sans` (`Inter`, fallback `Noto Sans`): all Russian + English body text, notification titles/bodies, launcher entries, settings labels.
     - `mono` (`JetBrains Mono`): micro-labels, keyboard hints (`SUPER + K`), technical readouts, terminals.
   - Maintain clear typographic scale: uppercase tracked micro-labels (`10–11px`, tracking `0.6–1.2px`, `#76767C`) above crisp primary readouts (`13–22px`, `#FFFFFF`).
5. **Motion Grammar:**
   - Mechanical, damped, decisive — **no** bouncy cartoons or sluggish fades.
   - Fast state toggles: `90–160ms`. Drawer/panel reveals: `220–260ms`. Curve: `[0.22, 1.0, 0.36, 1.0]` (sharp start, clean settle).
   - Honor reduced-motion flag (`Theme.reduceMotion`).

## 3. Anti-Slop Checklist (Reject Immediately If Present)

- Purple/blue/cyan neon gradients or rainbow borders (`border_color`).
- Heavy `blur` behind illegible low-contrast text (prefer solid `#0A0A0A`–`#141414` at `0.94–1.0` opacity with `1px` hairline border).
- Red used on every icon, slider, border, and heading (destroys the Nothing Red focal effect).
- Cyrillic sentences rendered in `Doto` or `NDot` (causes mixed-font tofu fallback!).
- Cluttered bar stuffed with 15+ ungrouped widgets; aim for **calm breathing room** (Left: workspace pills + active window hint; Center: clock/date/media capsule; Right: tray toggle + quick status icons + battery/power).
- Unreadable low-contrast muted text below WCAG 4.5:1 on interactive labels (`#76767C` is for secondary metadata; interactive text uses `#FFFFFF` or `#B3B3B8`).

## 4. Recommended Shell Surface Map

| Surface | Nothing OS Signature |
| :--- | :--- |
| Top Bar | Floating monochrome pill clusters; workspace dots/pills (`01` active elongated white pill, urgent red dot); center `Doto` clock + compact media pulse |
| Control Center | 2×2 tactile circle/pill quick toggles (`Wi-Fi`, `BT`, `DND`, `Theme`/`Caffeine`), segmented Glyph volume & brightness sliders, MPRIS dot-matrix card, system mini-stats |
| App Launcher | Centered OLED modal (`1px` border, `24px` radius), monospace `>` search prompt, crisp list with icon tinting & keyboard hint footer (`ESC`, `ENTER`, `TAB`) |
| Notifications | Right-edge hairline cards with sender micro-label, optional Glyph countdown bar, monochrome action pills; critical urgency gets a single `#D71921` left dot |
| OSD | Bottom-center pill with dot-matrix/segmented progress for volume, brightness, mic mute (red dot when muted), keyboard layout (`EN` / `RU`) |
| Lockscreen | Massive `Doto` stacked clock (`23` / `46`), date & weather pill, circular monochrome battery/Glyph ring, minimal password dot field |
| Wallpaper | Procedural SVG/Canvas monochrome dot-matrix / concentric hardware ring wallpaper generator (both OLED dark & light variants, zero copyrighted assets!) |
