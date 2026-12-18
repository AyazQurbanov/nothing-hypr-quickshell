pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: net

  property bool wifiEnabled: Config.mockMode ? MockState.wifiEnabled : false
  property bool connected: Config.mockMode ? MockState.wifiConnected : false
  property string ssid: Config.mockMode ? MockState.wifiSsid : ""
  property int signalStrength: Config.mockMode ? MockState.wifiSignal : 0
  property bool ethernetConnected: false
  property bool available: Config.mockMode ? true : false

  readonly property string statusText: {
    if (!available && !Config.mockMode) {
      return "Offline";
    }
    if (ethernetConnected) {
      return "Ethernet";
    }
    if (!wifiEnabled) {
      return "Wi-Fi Off";
    }
    return connected && ssid.length > 0 ? ssid : "Disconnected";
  }

  function refresh(): void {
    if (Config.mockMode) {
      wifiEnabled = MockState.wifiEnabled;
      connected = MockState.wifiConnected;
      ssid = MockState.wifiSsid;
      signalStrength = MockState.wifiSignal;
      available = true;
      return;
    }
    if (!radioProc.running) {
      radioProc.running = true;
    }
    if (!wifiProc.running) {
      wifiProc.running = true;
    }
    if (!devProc.running) {
      devProc.running = true;
    }
  }

  function toggleWifi(): void {
    if (Config.mockMode) {
      MockState.wifiEnabled = !MockState.wifiEnabled;
      MockState.wifiConnected = MockState.wifiEnabled;
      refresh();
      return;
    }
    const nextState = wifiEnabled ? "off" : "on";
    toggleProc.command = ["nmcli", "radio", "wifi", nextState];
    toggleProc.running = true;
  }

  Timer {
    interval: Config.controlCenterOpen ? 4000 : 12000
    running: !Config.mockMode
    repeat: true
    triggeredOnStart: true
    onTriggered: net.refresh()
  }

  Process {
    id: radioProc
    command: ["nmcli", "radio", "wifi"]
    running: false
    stdout: StdioCollector {
      onStreamFinished: {
        const out = (this.text || "").trim().toLowerCase();
        if (out === "enabled" || out === "disabled") {
          net.available = true;
          net.wifiEnabled = out === "enabled";
        }
      }
    }
  }

  Process {
    id: wifiProc
    command: ["nmcli", "-t", "-f", "ACTIVE,SSID,SIGNAL", "dev", "wifi"]
    running: false
    stdout: StdioCollector {
      onStreamFinished: {
        const lines = (this.text || "").split("\n");
        let found = false;
        for (let i = 0; i < lines.length; i++) {
          const line = lines[i].trim();
          if (line.indexOf("yes:") === 0) {
            const parts = line.split(":");
            net.connected = true;
            net.ssid = parts[1] || "Wi-Fi";
            net.signalStrength = parseInt(parts[2] || "0", 10) || 0;
            found = true;
            break;
          }
        }
        if (!found) {
          net.connected = false;
          net.ssid = "";
          net.signalStrength = 0;
        }
      }
    }
  }

  Process {
    id: devProc
    command: ["nmcli", "-t", "-f", "TYPE,STATE", "dev"]
    running: false
    stdout: StdioCollector {
      onStreamFinished: {
        const lines = (this.text || "").split("\n");
        let eth = false;
        for (let i = 0; i < lines.length; i++) {
          if (lines[i].indexOf("ethernet:connected") === 0) {
            eth = true;
            break;
          }
        }
        net.ethernetConnected = eth;
        if (eth) {
          net.available = true;
        }
      }
    }
  }

  Process {
    id: toggleProc
    command: ["nmcli", "radio", "wifi", "on"]
    running: false
    onExited: net.refresh()
  }
}
