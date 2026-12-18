pragma Singleton

import QtQuick
import Quickshell

Singleton {
  id: mock

  property int activeWorkspace: 1
  property var occupiedWorkspaces: [1, 2, 3, 5]
  property var urgentWorkspaces: [3]
  property string activeWindowTitle: "kitty — hyprland.lua"
  property string keyboardLayout: "EN"

  property int volumePercent: 64
  property bool volumeMuted: false
  property bool micMuted: false
  property int brightnessPercent: 78
  property bool hasBacklight: true

  property bool hasBattery: true
  property int batteryPercent: 82
  property bool batteryCharging: false

  property bool wifiEnabled: true
  property bool wifiConnected: true
  property string wifiSsid: "NOTHING-5G"
  property int wifiSignal: 84

  property bool btAvailable: true
  property bool btPowered: true
  property string btConnectedDevice: "Ear (a)"

  property int cpuPercent: 28
  property int ramPercent: 46
  property int tempCelsius: 51

  property bool mediaAvailable: true
  property bool mediaPlaying: true
  property string mediaTitle: "Glyph Pulse (Extended)"
  property string mediaArtist: "Nothing Sound Lab"
  property real mediaProgress: 0.42

  property var sampleApps: [
    { name: "Kitty Terminal", genericName: "Терминал", comment: "Fast GPU terminal with Cyrillic support", icon: "terminal", exec: ["kitty"] },
    { name: "Helium Browser", genericName: "Браузер", comment: "Fast minimal Chromium browser", icon: "globe", exec: ["helium-browser"] },
    { name: "AyuGram Desktop", genericName: "Мессенджер", comment: "Сообщения и каналы", icon: "message", exec: ["AyuGram"] },
    { name: "Thunar", genericName: "Файловый менеджер", comment: "Browse files and folders", icon: "folder", exec: ["thunar"] },
    { name: "Настройки системы", genericName: "Qt6 / GTK", comment: "Конфигурация темы и шрифтов", icon: "sliders", exec: ["qt6ct"] },
    { name: "Pavucontrol", genericName: "Аудио микшер", comment: "PipeWire volume mixer", icon: "volume", exec: ["pavucontrol"] },
    { name: "Network Connections", genericName: "Сеть", comment: "Wi-Fi и Ethernet профили", icon: "wifi", exec: ["nm-connection-editor"] }
  ]

  property var sampleNotifications: [
    {
      id: 101,
      appName: "AyuGram",
      summary: "Новое сообщение",
      body: "Сборка EndeavourOS прошла успешно — проверь шрифты и раскладку RU/EN.",
      critical: false,
      timeLabel: "23:44",
      actions: ["Ответить", "Прочитано"]
    },
    {
      id: 102,
      appName: "System Monitor",
      summary: "Battery below 15%",
      body: "Connect USB-C charger or switch to Power Saver profile.",
      critical: true,
      timeLabel: "23:45",
      actions: ["Power Saver"]
    }
  ]

  property var sampleClipboard: [
    "python scripts/sync_tokens.py --check",
    "qs -c nothing ipc call controlCenter toggle",
    "Привет, EndeavourOS · Nothing OS 3/4",
    "hyprctl monitors"
  ]
}
