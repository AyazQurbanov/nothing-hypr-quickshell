import QtQuick
import QtQuick.Layouts
import "../theme"

Item {
  id: bar

  property real value: 0.5
  property int segments: 14
  property bool interactive: false
  property bool muted: false
  property bool alertMode: false
  property int barHeight: 10
  property int segmentGap: 3

  signal moved(real newValue)

  implicitWidth: 160
  implicitHeight: Math.max(barHeight, interactive ? 22 : barHeight)

  readonly property real clampedValue: Math.max(0, Math.min(1, value))
  readonly property int activeCount: muted ? 0 : Math.round(clampedValue * segments)

  RowLayout {
    id: segRow
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    height: bar.barHeight
    spacing: bar.segmentGap

    Repeater {
      model: bar.segments

      delegate: Rectangle {
        required property int index

        readonly property bool isLit: index < bar.activeCount
        readonly property bool isAlertDot: (bar.muted || bar.alertMode) && index === 0

        Layout.fillWidth: true
        Layout.fillHeight: true
        radius: Theme.radiusPill

        color: {
          if (isAlertDot) {
            return Theme.accentRed;
          }
          return isLit ? Theme.glyphActive : Theme.glyphInactive;
        }

        Behavior on color {
          ColorAnimation {
            duration: Theme.durInstant
            easing.type: Easing.OutCubic
          }
        }
      }
    }
  }

  MouseArea {
    anchors.fill: parent
    enabled: bar.interactive
    hoverEnabled: bar.interactive
    cursorShape: bar.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor

    function emitAt(mouseX: real): void {
      if (width <= 0) {
        return;
      }
      const ratio = Math.max(0, Math.min(1, mouseX / width));
      bar.moved(ratio);
    }

    onPressed: mouse => emitAt(mouse.x)
    onPositionChanged: mouse => {
      if (pressed) {
        emitAt(mouse.x);
      }
    }
  }
}
