import QtQuick
import Quickshell
import Quickshell.Io
import "theme"
import "services"
import "modules/wallpaper"
import "modules/bar"
import "modules/control"
import "modules/launcher"
import "modules/notifications"
import "modules/osd"
import "modules/lockscreen"
import "modules/cheatsheet"

ShellRoot {
  id: shellRoot

  // Per-monitor procedural Nothing OS wallpaper (background layer)
  Variants {
    model: Quickshell.screens
    delegate: Wallpaper {
      required property var modelData
      targetScreen: modelData
    }
  }

  // Per-monitor floating OLED capsule top bar
  Variants {
    model: Quickshell.screens
    delegate: TopBar {
      required property var modelData
      targetScreen: modelData
    }
  }

  // Focused-monitor overlay surfaces (singletons/overlays, zero duplicate daemons)
  ControlCenter {}
  Launcher {}
  WallpaperPicker {}
  NotificationOverlay {}
  OsdOverlay {}
  KeybindSheet {}
  LockView {}

  // IPC Endpoints invoked by Hyprland keybinds (`qs -c nothing ipc call <target> <fn>`)
  IpcHandler {
    target: "launcher"

    function toggle(): void {
      Config.toggleLauncher(false);
    }

    function toggleClipboard(): void {
      Config.toggleLauncher(true);
    }

    function close(): void {
      Config.launcherOpen = false;
      Config.launcherClipboardMode = false;
    }
  }

  IpcHandler {
    target: "controlCenter"

    function toggle(): void {
      Config.toggleControlCenter();
    }

    function close(): void {
      Config.controlCenterOpen = false;
    }
  }

  IpcHandler {
    target: "cheatsheet"

    function toggle(): void {
      Config.toggleCheatsheet();
    }

    function close(): void {
      Config.cheatsheetOpen = false;
    }
  }

  IpcHandler {
    target: "notifications"

    function toggleHistory(): void {
      Config.toggleNotificationHistory();
    }

    function clear(): void {
      SystemState.clearHistory();
    }

    function testNormal(): void {
      SystemState.pushSyntheticNotification(
        "Telegram",
        "Новое сообщение",
        "Проверка кириллицы в Nothing OS (Inter + JetBrains Mono).",
        false
      );
    }

    function testCritical(): void {
      SystemState.pushSyntheticNotification(
        "System",
        "Критическое предупреждение",
        "Температура CPU или заряд батареи требует внимания.",
        true
      );
    }
  }

  IpcHandler {
    target: "osd"

    function showVolume(percent: int, muted: bool): void {
      SystemState.showVolumeOsd(percent, muted);
    }

    function showBrightness(percent: int): void {
      SystemState.showBrightnessOsd(percent);
    }

    function showMic(muted: bool): void {
      SystemState.showMicOsd(muted);
    }

    function showLayout(code: string): void {
      SystemState.showLayoutOsd(code);
    }
  }

  IpcHandler {
    target: "lock"

    function lock(): void {
      Config.closeAllPopups();
      Config.lockActive = true;
    }
  }

  IpcHandler {
    target: "theme"

    function toggle(): void {
      Config.toggleTheme();
    }

    function setDark(dark: bool): void {
      Theme.setDark(dark);
    }
  }

  IpcHandler {
    target: "wallpaper"

    function toggle(): void {
      Config.toggleWallpaperPicker();
    }

    function next(): void {
      WallpaperService.cycleNext();
    }

    function set(id: string): void {
      WallpaperService.applyById(id);
    }

    function close(): void {
      WallpaperService.clearPreview();
      Config.wallpaperPickerOpen = false;
    }
  }
}
