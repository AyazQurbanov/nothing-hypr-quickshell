pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: bt

  property bool available: Config.mockMode ? MockState.btAvailable : false
  property bool powered: Config.mockMode ? MockState.btPowered : false
  property string connectedDevice: Config.mockMode ? MockState.btConnectedDevice : ""

  readonly property string statusText: {
    if (!available) {
      return "No Adapter";
    }
    if (!powered) {
      return "Off";
    }
    return connectedDevice.length > 0 ? connectedDevice : "Ready";
  }

  function refresh(): void {
    if (Config.mockMode) {
      available = MockState.btAvailable;
      powered = MockState.btPowered;
      connectedDevice = MockState.btConnectedDevice;
      return;
    }
    if (!showProc.running) {
      showProc.running = true;
    }
  }

  function togglePower(): void {
    if (!available) {
      return;
    }
    if (Config.mockMode) {
      MockState.btPowered = !MockState.btPowered;
      if (!MockState.btPowered) {
        MockState.btConnectedDevice = "";
      } else {
        MockState.btConnectedDevice = "Ear (a)";
      }
      refresh();
      return;
    }
    toggleProc.command = ["bluetoothctl", "power", powered ? "off" : "on"];
    toggleProc.running = true;
  }

  Timer {
    interval: Config.controlCenterOpen ? 5000 : 15000
    running: !Config.mockMode
    repeat: true
    triggeredOnStart: true
    onTriggered: bt.refresh()
  }

  Process {
    id: showProc
    command: ["bluetoothctl", "show"]
    running: false
    stdout: StdioCollector {
      onStreamFinished: {
        const out = this.text || "";
        if (out.indexOf("Controller ") === -1) {
          bt.available = false;
          bt.powered = false;
          bt.connectedDevice = "";
          return;
        }
        bt.available = true;
        bt.powered = out.indexOf("Powered: yes") !== -1;
        if (bt.powered && !devProc.running) {
          devProc.running = true;
        } else if (!bt.powered) {
          bt.connectedDevice = "";
        }
      }
    }
  }

  Process {
    id: devProc
    command: ["bluetoothctl", "devices", "Connected"]
    running: false
    stdout: StdioCollector {
      onStreamFinished: {
        const lines = (this.text || "").trim().split("\n");
        for (let i = 0; i < lines.length; i++) {
          const line = lines[i].trim();
          if (line.indexOf("Device ") === 0) {
            const parts = line.split(" ");
            if (parts.length >= 3) {
              bt.connectedDevice = parts.slice(2).join(" ");
              return;
            }
          }
        }
        bt.connectedDevice = "";
      }
    }
  }

  Process {
    id: toggleProc
    command: ["bluetoothctl", "power", "on"]
    running: false
    onExited: bt.refresh()
  }
}
