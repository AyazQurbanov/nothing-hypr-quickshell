import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../services"
import "../../components"

PanelWindow {
  id: notifWin

  readonly property bool hasItems: SystemState.activeToasts.length > 0 || Config.notificationHistoryOpen
  visible: hasItems && !Config.controlCenterOpen

  anchors {
    top: true
    right: true
  }
  margins {
    top: Theme.barHeight + Theme.barOuterMargin * 2
    right: Theme.barOuterMargin
  }

  implicitWidth: Theme.notificationWidth
  implicitHeight: notifStack.implicitHeight
  color: "transparent"

  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "nothing-notifications"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  exclusionMode: ExclusionMode.Ignore

  ColumnLayout {
    id: notifStack
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: parent.top
    spacing: Theme.spaceSm

    // History Header Bar (shown when history drawer is toggled)
    NothingCard {
      visible: Config.notificationHistoryOpen
      Layout.fillWidth: true
      radius: Theme.radiusPill
      implicitHeight: 36

      RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.spaceMd
        anchors.rightMargin: Theme.spaceSm
        spacing: Theme.spaceSm

        Text {
          text: "( NOTIFICATIONS · " + SystemState.historyItems.length + " )"
          font.family: Theme.fontMono
          font.pixelSize: Theme.sizeMicro
          font.letterSpacing: Theme.trackingMicro
          color: Theme.textSecondary
          Layout.fillWidth: true
        }

        PillButton {
          label: "CLEAR"
          ghost: true
          implicitHeight: 24
          paddingH: Theme.spaceSm
          paddingV: 2
          onClicked: SystemState.clearHistory()
        }

        PillButton {
          iconName: "close"
          ghost: true
          implicitWidth: 24
          implicitHeight: 24
          paddingH: 0
          paddingV: 0
          onClicked: Config.notificationHistoryOpen = false
        }
      }
    }

    Repeater {
      model: Config.notificationHistoryOpen ? SystemState.historyItems.slice(0, 6) : SystemState.activeToasts

      delegate: NothingCard {
        id: toastCard
        required property var modelData

        property real countdownProgress: 1.0

        Layout.fillWidth: true
        radius: Theme.radiusLg
        cardPadding: Theme.spaceMd
        showDotGrid: modelData.critical
        implicitHeight: toastCol.implicitHeight + Theme.spaceMd * 2

        Timer {
          id: expiryTimer
          interval: 100
          running: !Config.notificationHistoryOpen && !modelData.critical && (modelData.timeoutMs || 5000) > 0
          repeat: true
          onTriggered: {
            const total = modelData.timeoutMs || 5000;
            toastCard.countdownProgress = Math.max(0, toastCard.countdownProgress - (100 / total));
            if (toastCard.countdownProgress <= 0) {
              stop();
              SystemState.dismissToast(modelData.id);
            }
          }
        }

        ColumnLayout {
          id: toastCol
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.top: parent.top
          anchors.margins: Theme.spaceMd
          spacing: Theme.spaceXs + 2

          RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceSm

            // Single Nothing Red focal dot ONLY for critical urgency
            Rectangle {
              visible: Boolean(modelData.critical)
              implicitWidth: 7
              implicitHeight: 7
              radius: Theme.radiusPill
              color: Theme.accentRed
              Layout.alignment: Qt.AlignVCenter
            }

            Text {
              text: (modelData.appName || "SYSTEM").toUpperCase()
              font.family: Theme.fontMono
              font.pixelSize: Theme.sizeMicro
              font.letterSpacing: Theme.trackingMicro
              color: Theme.textMuted
              elide: Text.ElideRight
              Layout.fillWidth: true
            }

            DotMatrixText {
              text: modelData.timeLabel || ""
              font.pixelSize: Theme.sizeMicro
              color: Theme.textMuted
            }

            PillButton {
              iconName: "close"
              ghost: true
              implicitWidth: 22
              implicitHeight: 22
              paddingH: 0
              paddingV: 0
              onClicked: SystemState.dismissToast(modelData.id)
            }
          }

          Text {
            text: modelData.summary || ""
            textFormat: Text.PlainText
            font.family: Theme.fontSans
            font.pixelSize: Theme.sizeBody
            font.weight: Font.DemiBold
            color: Theme.textPrimary
            wrapMode: Text.Wrap
            Layout.fillWidth: true
          }

          Text {
            visible: Boolean(modelData.body && modelData.body.length > 0)
            text: modelData.body || ""
            textFormat: Text.PlainText
            font.family: Theme.fontSans
            font.pixelSize: Theme.sizeLabel + 1
            color: Theme.textSecondary
            wrapMode: Text.Wrap
            maximumLineCount: 3
            elide: Text.ElideRight
            Layout.fillWidth: true
          }

          // Action pills row
          RowLayout {
            visible: Boolean(modelData.actions && modelData.actions.length > 0)
            Layout.fillWidth: true
            spacing: Theme.spaceXs + 2
            Layout.topMargin: Theme.spaceXs

            Repeater {
              model: modelData.actions || []

              delegate: PillButton {
                required property string modelData
                required property int index
                label: modelData
                implicitHeight: 28
                paddingH: Theme.spaceMd
                paddingV: Theme.spaceXs
                onClicked: SystemState.invokeNotificationAction(toastCard.modelData.id, index)
              }
            }
          }

          // Glyph countdown bar for auto-dismissing normal toasts
          GlyphBar {
            visible: !Config.notificationHistoryOpen && !modelData.critical
            Layout.fillWidth: true
            Layout.topMargin: Theme.spaceXs
            segments: 18
            barHeight: 4
            value: toastCard.countdownProgress
          }
        }
      }
    }
  }
}
