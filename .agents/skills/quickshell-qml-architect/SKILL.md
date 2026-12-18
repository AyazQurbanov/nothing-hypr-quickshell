---
name: quickshell-qml-architect
description: >-
  Use when designing, writing, refactoring, or statically auditing Quickshell
  QML files (ShellRoot, PanelWindow, FloatingWindow, WlrLayershell, Services,
  Theme singleton, Process/FileView IO, IpcHandler, mock data mode, multi-monitor
  Variants, or performance/binding-loop hygiene).
---

# Quickshell QML Architect

Build a **clean, crash-resistant, zero-lag Quickshell desktop** targeting Qt6 / QML on Arch/EndeavourOS Hyprland.

## 1. Recommended Module Layout (`quickshell/nothing/`)

```text
quickshell/nothing/
├── shell.qml                   # Thin ShellRoot: loads Theme, Services, Variants(screens), IpcHandlers
├── theme/
│   └── Theme.qml               # pragma Singleton — loads ../theme/tokens.json (with safe defaults!)
├── services/
│   ├── Config.qml              # pragma Singleton — user prefs (24h/12h, weather city, mockMode, dark/light)
│   ├── SystemState.qml         # Aggregator: Pipewire, UPower, Mpris, Notifications, Network, BT, KB layout
│   ├── MockState.qml           # Realistic fallback snapshot when mockMode=true or daemons absent
│   ├── HyprService.qml         # Safe wrapper over Quickshell.Hyprland (workspaces, active window, layout)
│   ├── NetworkService.qml      # nmcli via Quickshell.Io.Process (debounced, graceful if missing)
│   ├── BluetoothService.qml    # bluetoothctl wrapper (graceful when no adapter)
│   ├── SysStatsService.qml     # Lightweight CPU/RAM/Temp/Disk reader (low polling interval, paused hidden)
│   └── AudioService.qml        # Quickshell.Services.Pipewire wrapper (sink/source volume + mute)
├── components/                 # Reusable Nothing OS primitives (NO raw hex!)
│   ├── NothingCard.qml         # 1px hairline border, OLED fill, optional subtle dot-matrix canvas
│   ├── PillButton.qml          # Concentric capsule button with active monochrome/red states
│   ├── GlyphBar.qml            # Segmented dot/bar progress indicator (volume/brightness/media/battery)
│   ├── DotMatrixText.qml       # Auto-switches to Inter/JetBrains Mono when text contains Cyrillic!
│   ├── DotGridBg.qml           # Lightweight Canvas/Shader dot-matrix backdrop (cached)
│   └── IconGlyph.qml           # Consistent monochrome SVG/NerdFont icon wrapper
├── modules/
│   ├── bar/TopBar.qml          # PanelWindow (exclusiveZone, multi-monitor via Variants)
│   ├── control/ControlCenter.qml  # Quick toggles, Glyph sliders, MPRIS card, system tiles
│   ├── launcher/Launcher.qml   # DesktopEntries search + math/command mode + keyboard nav
│   ├── notifications/          # NotificationServer + toast stack + history list
│   ├── osd/OsdOverlay.qml      # Volume, brightness, mic mute, RU/EN layout pill
│   ├── lockscreen/LockView.qml # WlSessionLock (verify exact Quickshell API!) + fallback doc
│   ├── wallpaper/Wallpaper.qml # Procedural Nothing dot-matrix/ring layer-shell wallpaper
│   └── cheatsheet/KeybindSheet.qml # Minimal SUPER+/ overlay
└── assets/                     # Monochrome SVGs only (small, crisp, MIT/CC0)
```

## 2. Non-Negotiable QML Engineering Rules

1. **Multi-Monitor First:** Always wrap `PanelWindow` bars/wallpapers/OSDs in `Variants { model: Quickshell.screens; delegate: ... }` and assign `screen: modelData`. Never assume a single monitor.
2. **Automatic Cyrillic Font Routing (`DotMatrixText.qml`):** Detect `/[\u0400-\u04FF]/` in text strings — render Latin/digits in `Theme.fontDot` (`Doto`) and transparently switch strings containing Cyrillic to `Theme.fontSans` or `Theme.fontMono` so **zero tofu boxes** ever appear!
3. **Null-Safety & Daemon Absence:** Every service property must tolerate `null` / missing hardware:
   - Desktop PC without battery (`UPower.displayDevice?.isLaptopBattery ?? false` — hide battery pill cleanly!).
   - No MPRIS player (`players.values.length === 0`).
   - Missing `nmcli` / `bluetoothctl` / PipeWire sink.
   - Use optional chaining (`?.`) and nullish coalescing (`??`) everywhere.
4. **No Binding Loops or Polling Storms:**
   - Never assign `implicitWidth: child.width` when `child` binds to `parent.width`.
   - Prefer reactive Quickshell services (`Pipewire`, `Mpris`, `UPower`, `Notifications`, `Hyprland`) over shell polling!
   - When `Process` polling is unavoidable (CPU/RAM/Wi-Fi signal), poll modestly (`2000–5000ms`), pause timers while drawers are closed, and **never** concatenate untrusted strings into `sh -c "..."` — pass argv arrays (`command: ["nmcli", "-t", ...]`).
5. **Single Notification Server:** `NotificationServer` must be instantiated **once** at root scope (not inside per-screen `Variants`!), while toast `PanelWindow`s render per screen or on the focused monitor.
6. **IPC for Hyprland Keybinds:** Expose crisp `IpcHandler` targets (`target: "launcher"`, `"controlCenter"`, `"osd"`, `"lock"`, `"theme"`) so Hyprland invokes `qs ipc call <target> <fn>` instead of spawning duplicate processes.
7. **Token Sync:** Load `tokens.json` with `FileView` + `JSON.parse()` inside `Theme.qml` (with hardcoded fallback object mirroring `tokens.json` defaults so QML still boots cleanly even if the JSON fails to parse!).
8. **API Verification:** Before writing Lockscreen (`WlSessionLock`), `HyprlandFocusGrab`, `DesktopEntries`, or `GlobalShortcut`, consult [api-map.md](./references/api-map.md) and double-check live `quickshell.org/docs` so zero hallucinated properties slip in.
9. **On-Windows Reality:** `qmllint` / `qml6` are **not** installed here. Keep QML strictly Qt6-clean (no Qt5 `QtGraphicalEffects`, no `anchors` conflicts inside `Layout` children — use `Layout.fillWidth` / `Layout.alignment` inside `RowLayout`/`ColumnLayout`, always declare explicit `implicitWidth`/`implicitHeight` on root `Item`s!).
