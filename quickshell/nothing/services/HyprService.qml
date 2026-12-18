pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Singleton {
  id: hypr

  property string keyboardLayout: Config.mockMode ? MockState.keyboardLayout : "EN"
  signal layoutSwitched(string layoutCode)

  readonly property int activeWorkspaceId: {
    if (Config.mockMode) {
      return MockState.activeWorkspace;
    }
    return Hyprland.focusedMonitor?.activeWorkspace?.id ?? 1;
  }

  readonly property string activeWindowTitle: {
    if (Config.mockMode) {
      return MockState.activeWindowTitle;
    }
    const ws = Hyprland.focusedMonitor?.activeWorkspace;
    if (!ws || !ws.toplevels || !ws.toplevels.values) {
      return "";
    }
    const list = ws.toplevels.values;
    for (let i = 0; i < list.length; i++) {
      const item = list[i];
      if (item && item.activated) {
        return item.title || "";
      }
    }
    return list.length > 0 && list[0] ? (list[0].title || "") : "";
  }

  function activeWorkspaceForScreen(screenObj): int {
    if (Config.mockMode) {
      return MockState.activeWorkspace;
    }
    const mon = screenObj ? Hyprland.monitorFor(screenObj) : Hyprland.focusedMonitor;
    return mon?.activeWorkspace?.id ?? activeWorkspaceId;
  }

  function workspaceObject(wsId: int): var {
    const vals = Hyprland.workspaces?.values ?? [];
    for (let i = 0; i < vals.length; i++) {
      if (vals[i] && vals[i].id === wsId) {
        return vals[i];
      }
    }
    return null;
  }

  function isOccupied(wsId: int): bool {
    if (Config.mockMode) {
      return MockState.occupiedWorkspaces.indexOf(wsId) !== -1;
    }
    return workspaceObject(wsId) !== null;
  }

  function isUrgent(wsId: int): bool {
    if (Config.mockMode) {
      return MockState.urgentWorkspaces.indexOf(wsId) !== -1;
    }
    const ws = workspaceObject(wsId);
    return ws ? Boolean(ws.urgent) : false;
  }

  function switchWorkspace(wsId: int): void {
    if (Config.mockMode) {
      MockState.activeWorkspace = wsId;
      return;
    }
    Hyprland.dispatch("workspace " + wsId);
  }

  function normalizeLayoutCode(rawName: string): string {
    const lower = (rawName || "").toLowerCase();
    if (lower.indexOf("russian") !== -1 || lower.indexOf("ru") === 0) {
      return "RU";
    }
    if (lower.indexOf("english") !== -1 || lower.indexOf("us") === 0) {
      return "EN";
    }
    const cleaned = (rawName || "EN").trim().slice(0, 2).toUpperCase();
    return cleaned.length > 0 ? cleaned : "EN";
  }

  function cycleKeyboardLayout(): void {
    if (Config.mockMode) {
      MockState.keyboardLayout = MockState.keyboardLayout === "EN" ? "RU" : "EN";
      keyboardLayout = MockState.keyboardLayout;
      layoutSwitched(keyboardLayout);
      return;
    }
    layoutSwitchProc.running = true;
  }

  Connections {
    target: Hyprland

    function onRawEvent(event) {
      if (!event || event.name !== "activelayout") {
        return;
      }
      const raw = String(event.data || "");
      const sep = raw.indexOf(",");
      const layoutName = sep !== -1 ? raw.slice(sep + 1) : raw;
      const nextCode = hypr.normalizeLayoutCode(layoutName);
      if (nextCode !== hypr.keyboardLayout) {
        hypr.keyboardLayout = nextCode;
        hypr.layoutSwitched(nextCode);
      }
    }
  }

  Process {
    id: initLayoutProc
    command: ["hyprctl", "-j", "devices"]
    running: !Config.mockMode
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          const parsed = JSON.parse(this.text || "{}");
          const kbs = parsed.keyboards || [];
          for (let i = 0; i < kbs.length; i++) {
            if (kbs[i] && kbs[i].main && kbs[i].active_keymap) {
              hypr.keyboardLayout = hypr.normalizeLayoutCode(kbs[i].active_keymap);
              return;
            }
          }
          if (kbs.length > 0 && kbs[0] && kbs[0].active_keymap) {
            hypr.keyboardLayout = hypr.normalizeLayoutCode(kbs[0].active_keymap);
          }
        } catch (err) {
          // Non-fatal fallback to EN when hyprctl is absent
        }
      }
    }
  }

  Process {
    id: layoutSwitchProc
    command: ["hyprctl", "switchxkblayout", "all", "next"]
    running: false
  }
}
