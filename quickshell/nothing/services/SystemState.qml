pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications
import Quickshell.Services.UPower

Singleton {
  id: state

  // 1. Live System Clock (zero polling drift)
  SystemClock {
    id: sysClock
    precision: SystemClock.Seconds
  }

  readonly property date nowDate: sysClock.date
  readonly property string hoursText: Qt.formatDateTime(nowDate, Config.use24Hour ? "HH" : "hh")
  readonly property string minutesText: Qt.formatDateTime(nowDate, "mm")
  readonly property string clockBarText: Qt.formatDateTime(nowDate, Config.showSeconds ? "HH:mm:ss" : "HH:mm")
  readonly property string dateShortText: Qt.formatDateTime(nowDate, "ddd · dd MMM").toUpperCase()
  readonly property string dateLongText: Qt.formatDateTime(nowDate, "dddd, dd MMMM")

  // 2. Battery & Power Profiles (gracefully hides battery on desktop PCs)
  readonly property bool hasBattery: {
    if (Config.mockMode) {
      return MockState.hasBattery;
    }
    return Boolean(UPower.displayDevice?.ready && UPower.displayDevice?.isLaptopBattery);
  }

  readonly property int batteryPercent: {
    if (Config.mockMode) {
      return MockState.batteryPercent;
    }
    const raw = UPower.displayDevice?.percentage ?? 0;
    return Math.max(0, Math.min(100, Math.round(raw * 100)));
  }

  readonly property bool batteryCharging: {
    if (Config.mockMode) {
      return MockState.batteryCharging;
    }
    const st = UPower.displayDevice?.state;
    return st === UPowerDeviceState.Charging || st === UPowerDeviceState.FullyCharged;
  }

  readonly property string powerProfileLabel: {
    if (Config.mockMode) {
      return "BALANCED";
    }
    const p = PowerProfiles.profile;
    if (p === PowerProfile.Performance) {
      return "PERF";
    }
    if (p === PowerProfile.PowerSaver) {
      return "SAVER";
    }
    return "BALANCED";
  }

  function cyclePowerProfile(): void {
    if (Config.mockMode) {
      return;
    }
    const p = PowerProfiles.profile;
    if (p === PowerProfile.PowerSaver) {
      PowerProfiles.profile = PowerProfile.Balanced;
    } else if (p === PowerProfile.Balanced && PowerProfiles.hasPerformanceProfile) {
      PowerProfiles.profile = PowerProfile.Performance;
    } else {
      PowerProfiles.profile = PowerProfile.PowerSaver;
    }
  }

  // 3. MPRIS Media Aggregator (null-safe when no player is running)
  readonly property var activePlayer: {
    const players = Mpris.players?.values ?? [];
    for (let i = 0; i < players.length; i++) {
      if (players[i] && players[i].playbackState === MprisPlaybackState.Playing) {
        return players[i];
      }
    }
    return players.length > 0 ? players[0] : null;
  }

  readonly property bool mediaAvailable: Config.mockMode ? MockState.mediaAvailable : (activePlayer !== null)

  readonly property bool mediaPlaying: {
    if (Config.mockMode) {
      return MockState.mediaPlaying;
    }
    return activePlayer ? activePlayer.playbackState === MprisPlaybackState.Playing : false;
  }

  readonly property string mediaTitle: {
    if (Config.mockMode) {
      return MockState.mediaTitle;
    }
    return activePlayer?.trackTitle || "Nothing Playing";
  }

  readonly property string mediaArtist: {
    if (Config.mockMode) {
      return MockState.mediaArtist;
    }
    return activePlayer?.trackArtist || activePlayer?.identity || "MPRIS Idle";
  }

  readonly property real mediaProgress: {
    if (Config.mockMode) {
      return MockState.mediaProgress;
    }
    if (!activePlayer || !activePlayer.length || activePlayer.length <= 0) {
      return 0;
    }
    return Math.max(0, Math.min(1, (activePlayer.position || 0) / activePlayer.length));
  }

  function mediaToggle(): void {
    if (Config.mockMode) {
      MockState.mediaPlaying = !MockState.mediaPlaying;
      return;
    }
    if (activePlayer && activePlayer.canTogglePlaying) {
      activePlayer.togglePlaying();
    }
  }

  function mediaNext(): void {
    if (Config.mockMode) {
      return;
    }
    if (activePlayer && activePlayer.canGoNext) {
      activePlayer.next();
    }
  }

  function mediaPrev(): void {
    if (Config.mockMode) {
      return;
    }
    if (activePlayer && activePlayer.canGoPrevious) {
      activePlayer.previous();
    }
  }

  // 4. Single Root NotificationServer (NEVER instantiate per-monitor!)
  property var activeToasts: Config.mockMode ? MockState.sampleNotifications.slice() : []
  property var historyItems: Config.mockMode ? MockState.sampleNotifications.slice() : []
  property var liveNotificationRefs: ({})
  property int nextSyntheticId: 9000

  NotificationServer {
    id: notifServer
    actionsSupported: true
    bodySupported: true
    bodyMarkupSupported: false
    imageSupported: false
    keepOnReload: false

    onNotification: notif => {
      if (!notif) {
        return;
      }
      notif.tracked = true;
      const nid = notif.id;
      const isCrit = notif.urgency === NotificationUrgency.Critical;
      const acts = [];
      const rawActs = notif.actions || [];
      for (let i = 0; i < rawActs.length; i++) {
        if (rawActs[i] && rawActs[i].text) {
          acts.push(rawActs[i].text);
        }
      }
      const entry = {
        id: nid,
        appName: notif.appName || "System",
        summary: notif.summary || "Notification",
        body: notif.body || "",
        critical: isCrit,
        timeLabel: Qt.formatDateTime(new Date(), "HH:mm"),
        actions: acts,
        timeoutMs: isCrit ? 0 : Math.max(3500, notif.expireTimeout > 0 ? notif.expireTimeout : 5000)
      };

      const refs = Object.assign({}, state.liveNotificationRefs);
      refs[nid] = notif;
      state.liveNotificationRefs = refs;

      state.historyItems = [entry].concat(state.historyItems).slice(0, 30);
      if (!Config.dndEnabled || isCrit) {
        state.activeToasts = [entry].concat(state.activeToasts).slice(0, 4);
      }
    }
  }

  function dismissToast(nid: int): void {
    activeToasts = activeToasts.filter(item => item.id !== nid);
    const ref = liveNotificationRefs[nid];
    if (ref) {
      try {
        ref.dismiss();
      } catch (err) {
        // Already closed by client
      }
    }
  }

  function invokeNotificationAction(nid: int, actionIndex: int): void {
    const ref = liveNotificationRefs[nid];
    if (ref && ref.actions && ref.actions[actionIndex]) {
      try {
        ref.actions[actionIndex].invoke();
      } catch (err) {
        // Ignore stale action
      }
    }
    dismissToast(nid);
  }

  function clearHistory(): void {
    activeToasts = [];
    historyItems = [];
  }

  function pushSyntheticNotification(app: string, title: string, body: string, critical: bool): void {
    nextSyntheticId += 1;
    const entry = {
      id: nextSyntheticId,
      appName: app,
      summary: title,
      body: body,
      critical: critical,
      timeLabel: Qt.formatDateTime(new Date(), "HH:mm"),
      actions: [],
      timeoutMs: critical ? 0 : 4500
    };
    historyItems = [entry].concat(historyItems).slice(0, 30);
    if (!Config.dndEnabled || critical) {
      activeToasts = [entry].concat(activeToasts).slice(0, 4);
    }
  }

  // 5. Transient OSD state (Volume, Brightness, Mic Mute, Keyboard Layout)
  property bool osdVisible: false
  property string osdKind: "volume"
  property string osdLabel: "VOL"
  property int osdValue: 0
  property bool osdMuted: false
  property string osdText: ""

  Timer {
    id: osdHideTimer
    interval: 1600
    repeat: false
    onTriggered: state.osdVisible = false
  }

  function triggerOsd(kind: string, label: string, value: int, muted: bool, textVal: string): void {
    osdKind = kind;
    osdLabel = label;
    osdValue = Math.max(0, Math.min(100, value));
    osdMuted = muted;
    osdText = textVal;
    osdVisible = true;
    osdHideTimer.restart();
  }

  function showVolumeOsd(percent: int, muted: bool): void {
    triggerOsd("volume", muted ? "MUTE" : "VOL", percent, muted, muted ? "MUTED" : (percent + "%"));
  }

  function showBrightnessOsd(percent: int): void {
    triggerOsd("brightness", "BRIGHT", percent, false, percent + "%");
  }

  function showMicOsd(muted: bool): void {
    triggerOsd("mic", "MIC", muted ? 0 : 100, muted, muted ? "MIC OFF" : "MIC LIVE");
  }

  function showLayoutOsd(layoutCode: string): void {
    triggerOsd("layout", "KEYMAP", 100, false, layoutCode);
  }

  function showWallpaperOsd(indexCode: string, title: string): void {
    triggerOsd("wallpaper", "WALL", 100, false, indexCode);
  }

  Connections {
    target: HyprService
    function onLayoutSwitched(layoutCode) {
      state.showLayoutOsd(layoutCode);
    }
  }

  // 6. Caffeine (systemd-inhibit toggle) & helper script launcher
  Process {
    id: caffeineProc
    command: ["systemd-inhibit", "--what=idle", "--who=Nothing OS", "--why=Caffeine active", "sleep", "infinity"]
    running: !Config.mockMode && Config.caffeineEnabled
  }

  function toggleCaffeine(): void {
    Config.caffeineEnabled = !Config.caffeineEnabled;
  }

  function toggleDnd(): void {
    Config.dndEnabled = !Config.dndEnabled;
    if (Config.dndEnabled) {
      activeToasts = activeToasts.filter(item => item.critical);
    }
  }

  function runCtl(args): void {
    if (Config.mockMode) {
      return;
    }
    Quickshell.execDetached([Config.ctlScriptPath].concat(args));
  }
}
