pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: stats

  property int cpuPercent: Config.mockMode ? MockState.cpuPercent : 0
  property int ramPercent: Config.mockMode ? MockState.ramPercent : 0
  property int tempCelsius: Config.mockMode ? MockState.tempCelsius : 0

  property bool hasBacklight: Config.mockMode ? MockState.hasBacklight : false
  property int brightnessPercent: Config.mockMode ? MockState.brightnessPercent : 75
  property int brightnessMax: 100

  property real prevCpuTotal: 0
  property real prevCpuIdle: 0

  function parseProcStat(content: string): void {
    if (!content) {
      return;
    }
    const firstLine = content.split("\n")[0] || "";
    const parts = firstLine.trim().split(/\s+/);
    if (parts.length < 5 || parts[0] !== "cpu") {
      return;
    }
    let total = 0;
    for (let i = 1; i < parts.length; i++) {
      total += parseFloat(parts[i]) || 0;
    }
    const idle = (parseFloat(parts[4]) || 0) + (parseFloat(parts[5]) || 0);
    if (prevCpuTotal > 0 && total > prevCpuTotal) {
      const diffTotal = total - prevCpuTotal;
      const diffIdle = idle - prevCpuIdle;
      cpuPercent = Math.max(0, Math.min(100, Math.round(((diffTotal - diffIdle) / diffTotal) * 100)));
    }
    prevCpuTotal = total;
    prevCpuIdle = idle;
  }

  function parseMemInfo(content: string): void {
    if (!content) {
      return;
    }
    const totalMatch = content.match(/^MemTotal:\s+(\d+)/m);
    const availMatch = content.match(/^MemAvailable:\s+(\d+)/m);
    if (totalMatch && availMatch) {
      const total = parseFloat(totalMatch[1]);
      const avail = parseFloat(availMatch[1]);
      if (total > 0) {
        ramPercent = Math.max(0, Math.min(100, Math.round(((total - avail) / total) * 100)));
      }
    }
  }

  function parseTemp(content: string): void {
    const raw = parseInt((content || "").trim(), 10);
    if (!isNaN(raw) && raw > 0) {
      tempCelsius = raw > 1000 ? Math.round(raw / 1000) : raw;
    }
  }

  function refreshStats(): void {
    if (Config.mockMode) {
      cpuPercent = MockState.cpuPercent;
      ramPercent = MockState.ramPercent;
      tempCelsius = MockState.tempCelsius;
      hasBacklight = MockState.hasBacklight;
      brightnessPercent = MockState.brightnessPercent;
      return;
    }
    cpuFile.reload();
    memFile.reload();
    tempFile.reload();
    if (!brightInfoProc.running) {
      brightInfoProc.running = true;
    }
  }

  function setBrightness(percent: int): void {
    const clamped = Math.max(5, Math.min(100, percent));
    brightnessPercent = clamped;
    if (Config.mockMode) {
      MockState.brightnessPercent = clamped;
      return;
    }
    if (!hasBacklight) {
      return;
    }
    brightSetProc.command = ["brightnessctl", "-q", "set", clamped + "%"];
    brightSetProc.running = true;
  }

  // Only poll system stats while Control Center is open to guarantee zero idle drain
  Timer {
    interval: 3000
    running: !Config.mockMode && Config.controlCenterOpen
    repeat: true
    triggeredOnStart: true
    onTriggered: stats.refreshStats()
  }

  FileView {
    id: cpuFile
    path: "/proc/stat"
    onLoaded: stats.parseProcStat(text())
  }

  FileView {
    id: memFile
    path: "/proc/meminfo"
    onLoaded: stats.parseMemInfo(text())
  }

  FileView {
    id: tempFile
    path: "/sys/class/thermal/thermal_zone0/temp"
    onLoaded: stats.parseTemp(text())
  }

  Process {
    id: brightInfoProc
    command: ["brightnessctl", "-m", "-c", "backlight", "info"]
    running: !Config.mockMode
    stdout: StdioCollector {
      onStreamFinished: {
        const line = (this.text || "").trim().split("\n")[0] || "";
        const parts = line.split(",");
        if (parts.length >= 4 && parts[1] === "backlight") {
          stats.hasBacklight = true;
          const pctStr = (parts[3] || "").replace("%", "");
          const pct = parseInt(pctStr, 10);
          if (!isNaN(pct)) {
            stats.brightnessPercent = Math.max(0, Math.min(100, pct));
          }
        } else {
          stats.hasBacklight = false;
        }
      }
    }
  }

  Process {
    id: brightSetProc
    command: ["brightnessctl", "-q", "set", "75%"]
    running: false
  }
}
