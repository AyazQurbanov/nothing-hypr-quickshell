pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
  id: audio

  readonly property var sink: Pipewire.defaultAudioSink
  readonly property var source: Pipewire.defaultAudioSource

  // Track PipeWire default sink & source so audio.volume and audio.muted stay reactive
  PwObjectTracker {
    objects: {
      const list = [];
      if (audio.sink) {
        list.push(audio.sink);
      }
      if (audio.source) {
        list.push(audio.source);
      }
      return list;
    }
  }

  readonly property bool available: Config.mockMode || (sink !== null && sink.audio !== null)

  readonly property int volumePercent: {
    if (Config.mockMode) {
      return MockState.volumePercent;
    }
    const v = sink?.audio?.volume ?? 0;
    return Math.max(0, Math.min(100, Math.round(v * 100)));
  }

  readonly property bool muted: {
    if (Config.mockMode) {
      return MockState.volumeMuted;
    }
    return Boolean(sink?.audio?.muted ?? false);
  }

  readonly property bool micMuted: {
    if (Config.mockMode) {
      return MockState.micMuted;
    }
    return Boolean(source?.audio?.muted ?? false);
  }

  readonly property string sinkLabel: {
    if (Config.mockMode) {
      return "Nothing Ear (a)";
    }
    return sink?.description || sink?.nickname || sink?.name || "Audio Output";
  }

  function setVolume(percent: int): void {
    const clamped = Math.max(0, Math.min(100, percent));
    if (Config.mockMode) {
      MockState.volumePercent = clamped;
      if (clamped > 0) {
        MockState.volumeMuted = false;
      }
      return;
    }
    if (sink && sink.audio) {
      sink.audio.volume = clamped / 100.0;
      if (clamped > 0 && sink.audio.muted) {
        sink.audio.muted = false;
      }
    }
  }

  function stepVolume(delta: int): void {
    setVolume(volumePercent + delta);
  }

  function toggleMute(): void {
    if (Config.mockMode) {
      MockState.volumeMuted = !MockState.volumeMuted;
      return;
    }
    if (sink && sink.audio) {
      sink.audio.muted = !sink.audio.muted;
    }
  }

  function toggleMicMute(): void {
    if (Config.mockMode) {
      MockState.micMuted = !MockState.micMuted;
      return;
    }
    if (source && source.audio) {
      source.audio.muted = !source.audio.muted;
    }
  }
}
