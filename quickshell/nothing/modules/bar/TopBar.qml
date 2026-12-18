import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import "../../theme"
import "../../services"
import "../../components"

PanelWindow {
  id: barWin

  required property var targetScreen
  screen: targetScreen

  anchors {
    top: true
    left: true
    right: true
  }
  margins {
    top: Theme.barOuterMargin
    left: Theme.barOuterMargin
    right: Theme.barOuterMargin
  }

  implicitHeight: Theme.barHeight
  color: "transparent"

  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.namespace: "nothing-bar"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  exclusionMode: ExclusionMode.Auto

  readonly property int monitorActiveWs: HyprService.activeWorkspaceForScreen(barWin.targetScreen)

  Item {
    anchors.fill: parent

    // LEFT CLUSTER: Workspaces 01-09 + Active Window Pill
    RowLayout {
      id: leftCluster
      anchors.left: parent.left
      anchors.verticalCenter: parent.verticalCenter
      spacing: Theme.barGap

      Rectangle {
        implicitWidth: wsRow.implicitWidth + Theme.spaceSm * 2
        implicitHeight: Theme.barHeight - 2
        radius: Theme.radiusPill
        color: Theme.bgBase
        border.width: Theme.borderWidth
        border.color: Theme.borderHairline

        RowLayout {
          id: wsRow
          anchors.centerIn: parent
          spacing: Theme.spaceXs

          Repeater {
            model: Config.workspaceCount

            delegate: Rectangle {
              required property int index
              readonly property int wsId: index + 1
              readonly property bool isActive: barWin.monitorActiveWs === wsId
              readonly property bool isOccupied: HyprService.isOccupied(wsId)
              readonly property bool isUrgent: HyprService.isUrgent(wsId)

              implicitWidth: isActive ? 34 : (isOccupied ? 22 : 14)
              implicitHeight: 22
              radius: Theme.radiusPill
              color: isActive ? Theme.textPrimary : (wsArea.containsMouse ? Theme.bgElevated : "transparent")

              Behavior on implicitWidth {
                NumberAnimation {
                  duration: Theme.durFast
                  easing.type: Easing.OutCubic
                }
              }

              Behavior on color {
                ColorAnimation {
                  duration: Theme.durInstant
                  easing.type: Easing.OutCubic
                }
              }

              DotMatrixText {
                anchors.centerIn: parent
                visible: isActive
                text: wsId < 10 ? ("0" + wsId) : String(wsId)
                font.pixelSize: Theme.sizeLabel
                font.weight: Font.Bold
                color: Theme.textInverted
              }

              Rectangle {
                anchors.centerIn: parent
                visible: !isActive
                width: isUrgent ? 6 : (isOccupied ? 5 : 3)
                height: width
                radius: Theme.radiusPill
                color: isUrgent ? Theme.accentRed : (isOccupied ? Theme.textSecondary : Theme.borderStrong)
              }

              MouseArea {
                id: wsArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: HyprService.switchWorkspace(wsId)
              }
            }
          }
        }
      }

      Rectangle {
        visible: HyprService.activeWindowTitle.length > 0
        implicitWidth: Math.min(240, winTitleText.implicitWidth + Theme.spaceMd * 2)
        implicitHeight: Theme.barHeight - 2
        radius: Theme.radiusPill
        color: Theme.bgBase
        border.width: Theme.borderWidth
        border.color: Theme.borderHairline

        Text {
          id: winTitleText
          anchors.verticalCenter: parent.verticalCenter
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.leftMargin: Theme.spaceMd
          anchors.rightMargin: Theme.spaceMd
          text: HyprService.activeWindowTitle
          font.family: Theme.fontSans
          font.pixelSize: Theme.sizeLabel + 1
          color: Theme.textSecondary
          elide: Text.ElideRight
        }
      }
    }

    // CENTER CLUSTER: Doto Clock + Date + Compact Media Pulse
    Rectangle {
      id: centerCluster
      anchors.centerIn: parent
      implicitWidth: centerRow.implicitWidth + Theme.spaceLg * 2
      implicitHeight: Theme.barHeight - 2
      radius: Theme.radiusPill
      color: Theme.bgBase
      border.width: Theme.borderWidth
      border.color: Theme.borderHairline

      RowLayout {
        id: centerRow
        anchors.centerIn: parent
        spacing: Theme.spaceSm + 2

        DotMatrixText {
          text: SystemState.clockBarText
          font.pixelSize: Theme.sizeClockBar + 1
          font.weight: Font.Bold
          color: Theme.textPrimary
          Layout.alignment: Qt.AlignVCenter
        }

        Rectangle {
          implicitWidth: 3
          implicitHeight: 3
          radius: Theme.radiusPill
          color: Theme.borderStrong
          Layout.alignment: Qt.AlignVCenter
        }

        Text {
          text: SystemState.dateShortText
          font.family: Theme.fontMono
          font.pixelSize: Theme.sizeMicro
          font.letterSpacing: Theme.trackingMicro
          color: Theme.textSecondary
          Layout.alignment: Qt.AlignVCenter
        }

        Rectangle {
          visible: SystemState.mediaAvailable
          implicitWidth: 1
          implicitHeight: 14
          color: Theme.borderHairline
          Layout.alignment: Qt.AlignVCenter
        }

        Item {
          visible: SystemState.mediaAvailable
          implicitWidth: mediaBarRow.implicitWidth
          implicitHeight: Theme.barHeight - 8
          Layout.alignment: Qt.AlignVCenter

          RowLayout {
            id: mediaBarRow
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spaceXs + 2

            Rectangle {
              implicitWidth: 6
              implicitHeight: 6
              radius: Theme.radiusPill
              color: SystemState.mediaPlaying ? Theme.textPrimary : Theme.textMuted
              Layout.alignment: Qt.AlignVCenter
            }

            Text {
              text: SystemState.mediaTitle
              font.family: Theme.fontSans
              font.pixelSize: Theme.sizeLabel
              color: Theme.textSecondary
              elide: Text.ElideRight
              Layout.maximumWidth: 140
              Layout.alignment: Qt.AlignVCenter
            }
          }

          MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: SystemState.mediaToggle()
          }
        }
      }
    }

    // RIGHT CLUSTER: SystemTray + Status Cluster + EN/RU + Battery + Control Center Trigger
    RowLayout {
      id: rightCluster
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      spacing: Theme.barGap

      // System Tray Capsule (auto-hidden when empty)
      Rectangle {
        visible: trayRepeater.count > 0
        implicitWidth: trayRow.implicitWidth + Theme.spaceSm * 2
        implicitHeight: Theme.barHeight - 2
        radius: Theme.radiusPill
        color: Theme.bgBase
        border.width: Theme.borderWidth
        border.color: Theme.borderHairline

        RowLayout {
          id: trayRow
          anchors.centerIn: parent
          spacing: Theme.spaceXs + 2

          Repeater {
            id: trayRepeater
            model: SystemTray.items

            delegate: Item {
              required property var modelData
              implicitWidth: 20
              implicitHeight: 20

              QsMenuAnchor {
                id: trayMenu
                anchor.item: parent
                menu: modelData.menu
              }

              Image {
                anchors.centerIn: parent
                width: 15
                height: 15
                source: modelData.icon || ""
                sourceSize.width: 16
                sourceSize.height: 16
                smooth: true
              }

              MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => {
                  if ((mouse.button === Qt.RightButton || modelData.onlyMenu) && modelData.hasMenu && modelData.menu) {
                    trayMenu.open();
                  } else if (modelData.activate) {
                    modelData.activate();
                  }
                }
              }
            }
          }
        }
      }

      // Keyboard Layout Pill (EN / RU)
      PillButton {
        label: HyprService.keyboardLayout
        useDotLabel: true
        implicitHeight: Theme.barHeight - 2
        paddingH: Theme.spaceMd
        paddingV: Theme.spaceXs
        onClicked: HyprService.cycleKeyboardLayout()
      }

      // Unified Status Capsule: Net + BT + Audio + Optional Battery
      Rectangle {
        implicitWidth: statusRow.implicitWidth + Theme.spaceMd * 2
        implicitHeight: Theme.barHeight - 2
        radius: Theme.radiusPill
        color: Theme.bgBase
        border.width: Theme.borderWidth
        border.color: Theme.borderHairline

        RowLayout {
          id: statusRow
          anchors.centerIn: parent
          spacing: Theme.spaceSm + 2

          // Network indicator
          IconGlyph {
            name: "wifi"
            size: 14
            glyphColor: (NetworkService.connected || NetworkService.ethernetConnected) ? Theme.textPrimary : Theme.textMuted
            Layout.alignment: Qt.AlignVCenter
          }

          // Bluetooth indicator (only shown when adapter exists)
          IconGlyph {
            visible: BluetoothService.available
            name: "bluetooth"
            size: 14
            glyphColor: BluetoothService.powered ? Theme.textPrimary : Theme.textMuted
            Layout.alignment: Qt.AlignVCenter
          }

          // Audio + scroll wheel volume + red mute dot
          Item {
            implicitWidth: audioBarRow.implicitWidth
            implicitHeight: Theme.barHeight - 8
            Layout.alignment: Qt.AlignVCenter

            RowLayout {
              id: audioBarRow
              anchors.verticalCenter: parent.verticalCenter
              spacing: Theme.spaceXs

              IconGlyph {
                name: AudioService.muted ? "volume-mute" : "volume"
                size: 14
                glyphColor: AudioService.muted ? Theme.textMuted : Theme.textPrimary
                Layout.alignment: Qt.AlignVCenter
              }

              DotMatrixText {
                text: AudioService.muted ? "00" : String(AudioService.volumePercent)
                font.pixelSize: Theme.sizeLabel
                color: AudioService.muted ? Theme.textMuted : Theme.textSecondary
                Layout.alignment: Qt.AlignVCenter
              }

              Rectangle {
                visible: AudioService.muted || AudioService.micMuted
                implicitWidth: 5
                implicitHeight: 5
                radius: Theme.radiusPill
                color: Theme.accentRed
                Layout.alignment: Qt.AlignVCenter
              }
            }

            MouseArea {
              anchors.fill: parent
              cursorShape: Qt.PointingHandCursor
              onClicked: AudioService.toggleMute()
              onWheel: wheel => {
                AudioService.stepVolume(wheel.angleDelta.y > 0 ? 5 : -5);
                SystemState.showVolumeOsd(AudioService.volumePercent, AudioService.muted);
              }
            }
          }

          // Battery Pill (automatically hidden on desktop PCs without battery!)
          RowLayout {
            visible: SystemState.hasBattery
            spacing: Theme.spaceXs
            Layout.alignment: Qt.AlignVCenter

            Rectangle {
              implicitWidth: 1
              implicitHeight: 12
              color: Theme.borderHairline
              Layout.alignment: Qt.AlignVCenter
            }

            IconGlyph {
              name: SystemState.batteryCharging ? "battery-charging" : "battery"
              size: 14
              glyphColor: SystemState.batteryPercent <= 15 && !SystemState.batteryCharging
                ? Theme.accentRed
                : Theme.textPrimary
              Layout.alignment: Qt.AlignVCenter
            }

            DotMatrixText {
              text: SystemState.batteryPercent + "%"
              font.pixelSize: Theme.sizeLabel
              color: SystemState.batteryPercent <= 15 && !SystemState.batteryCharging
                ? Theme.accentRed
                : Theme.textPrimary
              Layout.alignment: Qt.AlignVCenter
            }
          }
        }
      }

      // Control Center Button (never duplicates a red dot already shown on an active critical toast)
      PillButton {
        iconName: "sliders"
        active: Config.controlCenterOpen
        redDot: Config.dndEnabled || (SystemState.activeToasts.length === 0 && SystemState.historyItems.some(n => n.critical))
        implicitHeight: Theme.barHeight - 2
        paddingH: Theme.spaceMd
        paddingV: Theme.spaceXs
        onClicked: Config.toggleControlCenter()
        onRightClicked: Config.toggleNotificationHistory()
      }
    }
  }
}
