pragma Singleton

import QtQuick
import Quickshell
import "../theme"

Singleton {
  id: cfg

  // Runtime preferences (override via NOTHING_MOCK=1 for UI testing without live daemons)
  property bool mockMode: (Quickshell.env("NOTHING_MOCK") || "") === "1"
  property bool use24Hour: true
  property bool showSeconds: false
  property bool dndEnabled: false
  property bool caffeineEnabled: false
  property int workspaceCount: 9
  property string terminalCommand: "kitty"
  property string ctlScriptPath: (Quickshell.env("HOME") || "") + "/.config/nothing/scripts/nothing-ctl.sh"

  // Global overlay visibility flags
  property bool controlCenterOpen: false
  property bool launcherOpen: false
  property bool launcherClipboardMode: false
  property bool notificationHistoryOpen: false
  property bool cheatsheetOpen: false
  property bool wallpaperPickerOpen: false
  property bool lockActive: false

  function closeAllPopups(): void {
    controlCenterOpen = false;
    launcherOpen = false;
    launcherClipboardMode = false;
    notificationHistoryOpen = false;
    cheatsheetOpen = false;
    wallpaperPickerOpen = false;
  }

  function toggleControlCenter(): void {
    const next = !controlCenterOpen;
    closeAllPopups();
    controlCenterOpen = next;
  }

  function toggleLauncher(clipboardMode: bool): void {
    const openClip = clipboardMode === true;
    if (launcherOpen && launcherClipboardMode === openClip) {
      launcherOpen = false;
      launcherClipboardMode = false;
      return;
    }
    closeAllPopups();
    launcherClipboardMode = openClip;
    launcherOpen = true;
  }

  function toggleCheatsheet(): void {
    const next = !cheatsheetOpen;
    closeAllPopups();
    cheatsheetOpen = next;
  }

  function toggleNotificationHistory(): void {
    const next = !notificationHistoryOpen;
    closeAllPopups();
    notificationHistoryOpen = next;
  }

  function toggleWallpaperPicker(): void {
    const next = !wallpaperPickerOpen;
    closeAllPopups();
    wallpaperPickerOpen = next;
  }

  function toggleTheme(): void {
    Theme.toggleDark();
  }
}
