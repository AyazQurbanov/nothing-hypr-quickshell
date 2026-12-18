import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../services"
import "../../components"

PanelWindow {
  id: osdWin

  visible: SystemState.osdVisible && !Config.lockActive

  anchors {
    bottom: true
  }
  margins {
    bottom: 40
  }

  implicitWidth: Theme.osdWidth
  implicitHeight: 52
  color: "transparent"

  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "nothing-osd"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  exclusionMode: ExclusionMode.Ignore

  readonly property string osdIconName: {
    if (SystemState.osdKind === "brightness") {
      return "brightness";
    }
    if (SystemState.osdKind === "mic") {
      return SystemState.osdMuted ? "mic-mute" : "mic";
    }
    if (SystemState.osdKind === "layout") {
      return "dot";
    }
    if (SystemState.osdKind === "wallpaper") {
      return "wallpaper";
    }
    return SystemState.osdMuted ? "volume-mute" : "volume";
  }

  readonly property bool showBar: SystemState.osdKind === "volume" || SystemState.osdKind === "brightness"

  NothingCard {
    anchors.fill: parent
    radius: Theme.radiusPill
    elevated: false

    RowLayout {
      anchors.fill: parent
      anchors.leftMargin: Theme.spaceLg
      anchors.rightMargin: Theme.spaceLg
      spacing: Theme.spaceMd

      // Red focal dot for muted mic / muted audio only
      Rectangle {
        visible: SystemState.osdMuted
        implicitWidth: 7
        implicitHeight: 7
        radius: Theme.radiusPill
        color: Theme.accentRed
        Layout.alignment: Qt.AlignVCenter
      }

      IconGlyph {
        visible: SystemState.osdKind !== "layout"
        name: osdWin.osdIconName
        size: 16
        glyphColor: SystemState.osdMuted ? Theme.textMuted : Theme.textPrimary
        Layout.alignment: Qt.AlignVCenter
      }

      Text {
        text: SystemState.osdLabel
        font.family: Theme.fontMono
        font.pixelSize: Theme.sizeMicro
        font.letterSpacing: Theme.trackingMicro
        color: Theme.textMuted
        Layout.alignment: Qt.AlignVCenter
      }

      GlyphBar {
        visible: osdWin.showBar
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignVCenter
        segments: 12
        barHeight: 7
        muted: SystemState.osdMuted
        value: SystemState.osdValue / 100.0
      }

      Item {
        visible: !osdWin.showBar
        Layout.fillWidth: true
        implicitHeight: 1
      }

      DotMatrixText {
        text: SystemState.osdText
        font.pixelSize: Theme.sizeBody
        font.weight: Font.Bold
        color: SystemState.osdMuted ? Theme.accentRed : Theme.textPrimary
        Layout.alignment: Qt.AlignVCenter
      }
    }
  }
}
