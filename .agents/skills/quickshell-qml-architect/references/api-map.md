# Quickshell API Quick Map (Verify Live When Uncertain)

> Reference summary of standard Quickshell Qt6 modules for Arch/EndeavourOS builds. Double-check exact property/signal names against `https://quickshell.org/docs` before relying on edge-case APIs.

## Core Modules

| Import | Key Types | Purpose |
| :--- | :--- | :--- |
| `Quickshell` | `ShellRoot`, `PanelWindow`, `FloatingWindow`, `PopupWindow`, `Variants`, `Scope`, `Singleton`, `DesktopEntries`, `Quickshell.screens`, `Quickshell.env()` | Root lifecycle, windows, multi-screen instantiation, `.desktop` apps |
| `Quickshell.Wayland` | `WlrLayershell` (`layer`, `keyboardFocus`, `namespace`, `exclusionMode`), `WlrLayer` (`Background`, `Bottom`, `Top`, `Overlay`), `WlrKeyboardFocus` | Layer-shell surfaces (bars, OSD, launcher, wallpaper) |
| `Quickshell.Io` | `Process`, `FileView`, `SplitParser`, `StdioCollector`, `Socket`, `SocketServer`, `IpcHandler` | Subprocess argv execution, config/token JSON watching, `qs ipc call` |
| `Quickshell.Hyprland` | `Hyprland`, `HyprlandMonitor`, `HyprlandWorkspace`, `HyprlandToplevel`, `HyprlandFocusGrab`, `GlobalShortcut` | Native workspace list, active window, dispatchers, overlay focus grab |

## Native Services (Prefer Over Shell Polling!)

| Import | Key Types / Notes |
| :--- | :--- |
| `Quickshell.Services.Pipewire` | `Pipewire`, `PwNode`, `PwAudioChannel`, `PwLink`, `PwObjectTracker` — **remember to track nodes via `PwObjectTracker`** so `audio.volume` / `audio.muted` stay live! |
| `Quickshell.Services.Mpris` | `Mpris`, `MprisPlayer`, `MprisPlaybackState` — live play/pause/next/prev, track title/artist/art |
| `Quickshell.Services.Notifications` | `NotificationServer`, `Notification`, `NotificationAction` — instantiate server **once** globally |
| `Quickshell.Services.SystemTray` | `SystemTray`, `SystemTrayItem` — StatusNotifier tray items & menus |
| `Quickshell.Services.UPower` | `UPower`, `UPowerDevice`, `PowerProfiles` — battery %, charge state, power profile |

## Common Pitfalls to Avoid

1. **Forgotten `PwObjectTracker`:** Reading `Pipewire.defaultAudioSink.audio.volume` without binding the sink in `PwObjectTracker { objects: [Pipewire.defaultAudioSink] }` yields stale/null audio state.
2. **Mixing `anchors` and `Layout`:** Never set `anchors.centerIn` or `anchors.fill` on an item directly managed by `RowLayout` / `ColumnLayout` / `GridLayout` — Qt warns and breaks sizing.
3. **NotificationServer inside `Variants`:** Spawning one server per monitor causes D-Bus name collisions. Keep one `NotificationServer` in `shell.qml` (or a singleton service) and feed its `trackedNotifications` model to per-screen overlays.
4. **Hard `sh -c` string interpolation:** Pass command arrays `["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", "5%+"]` to `Process`.
5. **Qt5 Legacy Imports:** Never import `QtGraphicalEffects` — use Qt6 `QtQuick.Effects` (`MultiEffect`) or crisp `Rectangle` borders / `Canvas` SVGs.
6. **FileView reactivity:** Remember `watchChanges: true` + `onFileChanged: reload()` if live-reloading `theme/tokens.json` without restarting Quickshell!
7. **Wayland layer namespace:** Give every `PanelWindow` a unique `WlrLayershell.namespace` (e.g. `nothing-bar`, `nothing-launcher`, `nothing-osd`, `nothing-notifications`) so Hyprland `layer_rule` entries target them cleanly.
