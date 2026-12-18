import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../../theme"
import "../../services"
import "../../components"

PanelWindow {
  id: ccWin

  visible: Config.controlCenterOpen

  anchors {
    top: true
    right: true
  }
  margins {
    top: Theme.barHeight + Theme.barOuterMargin * 2
    right: Theme.barOuterMargin
  }

  implicitWidth: Theme.panelWidth
  implicitHeight: ccCard.implicitHeight
  color: "transparent"

  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "nothing-control-center"
  WlrLayershell.keyboardFocus: Config.controlCenterOpen ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
  exclusionMode: ExclusionMode.Ignore

  HyprlandFocusGrab {
    active: Config.controlCenterOpen
    windows: [ccWin]
    onCleared: Config.controlCenterOpen = false
  }

  NothingCard {
    id: ccCard
    anchors.left: parent.left
    anchors.right: parent.right
    radius: Theme.radiusXl
    cardPadding: Theme.spaceLg
    showDotGrid: true
    implicitHeight: ccCol.implicitHeight + Theme.spaceLg * 2

    Keys.onEscapePressed: Config.controlCenterOpen = false

    ColumnLayout {
      id: ccCol
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: Theme.spaceLg
      spacing: Theme.spaceMd

      // Header
      RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceSm

        Text {
          text: "( CONTROL · OS )"
          font.family: Theme.fontMono
          font.pixelSize: Theme.sizeMicro
          font.letterSpacing: Theme.trackingMicro
          color: Theme.textMuted
          Layout.fillWidth: true
        }

        PillButton {
          iconName: "coffee"
          label: "CAFFEINE"
          active: Config.caffeineEnabled
          implicitHeight: 26
          paddingH: Theme.spaceSm + 2
          paddingV: Theme.spaceXs
          onClicked: SystemState.toggleCaffeine()
        }

        PillButton {
          iconName: "close"
          ghost: true
          implicitWidth: 26
          implicitHeight: 26
          paddingH: 0
          paddingV: 0
          onClicked: Config.controlCenterOpen = false
        }
      }

      // 2x2 Tactile Quick Toggles (Wi-Fi, Bluetooth, DND, Dark/Light)
      GridLayout {
        Layout.fillWidth: true
        columns: 2
        rowSpacing: Theme.spaceSm
        columnSpacing: Theme.spaceSm

        PillButton {
          Layout.fillWidth: true
          implicitHeight: 54
          radius: Theme.radiusLg
          iconName: "wifi"
          label: "Wi-Fi"
          subtitle: NetworkService.statusText
          active: NetworkService.wifiEnabled && (NetworkService.connected || Config.mockMode)
          onClicked: NetworkService.toggleWifi()
        }

        PillButton {
          Layout.fillWidth: true
          implicitHeight: 54
          radius: Theme.radiusLg
          iconName: "bluetooth"
          label: "Bluetooth"
          subtitle: BluetoothService.statusText
          active: BluetoothService.available && BluetoothService.powered
          disabled: !BluetoothService.available
          onClicked: BluetoothService.togglePower()
        }

        PillButton {
          Layout.fillWidth: true
          implicitHeight: 54
          radius: Theme.radiusLg
          iconName: Config.dndEnabled ? "bell-off" : "bell"
          label: "DND"
          subtitle: Config.dndEnabled ? "Тихий режим" : "Уведомления"
          active: Config.dndEnabled
          redDot: Config.dndEnabled
          onClicked: SystemState.toggleDnd()
        }

        PillButton {
          Layout.fillWidth: true
          implicitHeight: 54
          radius: Theme.radiusLg
          iconName: Theme.isDark ? "moon" : "sun"
          label: Theme.isDark ? "OLED Dark" : "Crisp Light"
          subtitle: Theme.isDark ? "Ночная тема" : "Светлая тема"
          active: !Theme.isDark
          onClicked: Config.toggleTheme()
        }
      }

      // Segmented Glyph Sliders Card
      NothingCard {
        Layout.fillWidth: true
        elevated: true
        radius: Theme.radiusMd
        cardPadding: Theme.spaceMd
        implicitHeight: slidersCol.implicitHeight + Theme.spaceMd * 2

        ColumnLayout {
          id: slidersCol
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.top: parent.top
          anchors.margins: Theme.spaceMd
          spacing: Theme.spaceMd

          // Volume Glyph Slider
          ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceXs + 2

            RowLayout {
              Layout.fillWidth: true
              spacing: Theme.spaceSm

              IconGlyph {
                name: AudioService.muted ? "volume-mute" : "volume"
                size: 14
                glyphColor: AudioService.muted ? Theme.accentRed : Theme.textPrimary
                Layout.alignment: Qt.AlignVCenter
              }

              Text {
                text: "VOLUME"
                font.family: Theme.fontMono
                font.pixelSize: Theme.sizeMicro
                font.letterSpacing: Theme.trackingMicro
                color: Theme.textMuted
                Layout.fillWidth: true
              }

              DotMatrixText {
                text: AudioService.muted ? "MUTE" : (AudioService.volumePercent + "%")
                font.pixelSize: Theme.sizeLabel
                color: AudioService.muted ? Theme.accentRed : Theme.textPrimary
              }
            }

            GlyphBar {
              Layout.fillWidth: true
              segments: 16
              interactive: true
              muted: AudioService.muted
              value: AudioService.volumePercent / 100.0
              onMoved: ratio => {
                const pct = Math.round(ratio * 100);
                AudioService.setVolume(pct);
                SystemState.showVolumeOsd(pct, false);
              }
            }
          }

          // Brightness Glyph Slider (auto-hidden when desktop has no backlight)
          ColumnLayout {
            visible: SysStatsService.hasBacklight
            Layout.fillWidth: true
            spacing: Theme.spaceXs + 2

            RowLayout {
              Layout.fillWidth: true
              spacing: Theme.spaceSm

              IconGlyph {
                name: "brightness"
                size: 14
                glyphColor: Theme.textPrimary
                Layout.alignment: Qt.AlignVCenter
              }

              Text {
                text: "BRIGHTNESS"
                font.family: Theme.fontMono
                font.pixelSize: Theme.sizeMicro
                font.letterSpacing: Theme.trackingMicro
                color: Theme.textMuted
                Layout.fillWidth: true
              }

              DotMatrixText {
                text: SysStatsService.brightnessPercent + "%"
                font.pixelSize: Theme.sizeLabel
                color: Theme.textPrimary
              }
            }

            GlyphBar {
              Layout.fillWidth: true
              segments: 16
              interactive: true
              value: SysStatsService.brightnessPercent / 100.0
              onMoved: ratio => {
                const pct = Math.round(ratio * 100);
                SysStatsService.setBrightness(pct);
                SystemState.showBrightnessOsd(pct);
              }
            }
          }
        }
      }

      // MPRIS Dot-Matrix Media Card
      NothingCard {
        Layout.fillWidth: true
        elevated: true
        showDotGrid: true
        radius: Theme.radiusMd
        cardPadding: Theme.spaceMd
        implicitHeight: mediaCol.implicitHeight + Theme.spaceMd * 2

        ColumnLayout {
          id: mediaCol
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.top: parent.top
          anchors.margins: Theme.spaceMd
          spacing: Theme.spaceSm

          RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceSm

            ColumnLayout {
              Layout.fillWidth: true
              spacing: 2

              Text {
                text: SystemState.mediaPlaying ? "NOW PLAYING" : "MEDIA IDLE"
                font.family: Theme.fontMono
                font.pixelSize: Theme.sizeMicro
                font.letterSpacing: Theme.trackingMicro
                color: Theme.textMuted
              }

              Text {
                text: SystemState.mediaTitle
                font.family: Theme.fontSans
                font.pixelSize: Theme.sizeBody
                font.weight: Font.DemiBold
                color: Theme.textPrimary
                elide: Text.ElideRight
                Layout.fillWidth: true
              }

              Text {
                text: SystemState.mediaArtist
                font.family: Theme.fontSans
                font.pixelSize: Theme.sizeLabel
                color: Theme.textSecondary
                elide: Text.ElideRight
                Layout.fillWidth: true
              }
            }

            RowLayout {
              spacing: Theme.spaceXs

              PillButton {
                iconName: "prev"
                implicitWidth: 32
                implicitHeight: 32
                paddingH: 0
                paddingV: 0
                disabled: !SystemState.mediaAvailable
                onClicked: SystemState.mediaPrev()
              }

              PillButton {
                iconName: SystemState.mediaPlaying ? "pause" : "play"
                active: SystemState.mediaPlaying
                implicitWidth: 36
                implicitHeight: 36
                paddingH: 0
                paddingV: 0
                disabled: !SystemState.mediaAvailable
                onClicked: SystemState.mediaToggle()
              }

              PillButton {
                iconName: "next"
                implicitWidth: 32
                implicitHeight: 32
                paddingH: 0
                paddingV: 0
                disabled: !SystemState.mediaAvailable
                onClicked: SystemState.mediaNext()
              }
            }
          }

          GlyphBar {
            Layout.fillWidth: true
            segments: 18
            barHeight: 6
            value: SystemState.mediaProgress
          }
        }
      }

      // Compact System Telemetry Tiles (CPU / RAM / TEMP)
      RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceSm

        Repeater {
          model: [
            { tag: "CPU", val: SysStatsService.cpuPercent + "%" },
            { tag: "RAM", val: SysStatsService.ramPercent + "%" },
            { tag: "TEMP", val: SysStatsService.tempCelsius + "C" }
          ]

          delegate: NothingCard {
            required property var modelData
            Layout.fillWidth: true
            elevated: true
            radius: Theme.radiusMd
            implicitHeight: 54

            ColumnLayout {
              anchors.centerIn: parent
              spacing: 2

              Text {
                text: modelData.tag
                font.family: Theme.fontMono
                font.pixelSize: Theme.sizeMicro
                font.letterSpacing: Theme.trackingMicro
                color: Theme.textMuted
                Layout.alignment: Qt.AlignHCenter
              }

              DotMatrixText {
                text: modelData.val
                font.pixelSize: Theme.sizeTitle
                font.weight: Font.Bold
                color: Theme.textPrimary
                Layout.alignment: Qt.AlignHCenter
              }
            }
          }
        }
      }

      // Quick Actions Footer (Wallpapers / Screenshot / Lock / Power)
      RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceSm

        PillButton {
          Layout.fillWidth: true
          iconName: "wallpaper"
          label: "Обои"
          implicitHeight: 36
          onClicked: Config.toggleWallpaperPicker()
        }

        PillButton {
          Layout.fillWidth: true
          iconName: "camera"
          label: "Снимок"
          implicitHeight: 36
          onClicked: {
            Config.controlCenterOpen = false;
            SystemState.runCtl(["screenshot-region"]);
          }
        }

        PillButton {
          Layout.fillWidth: true
          iconName: "lock"
          label: "Блок"
          implicitHeight: 36
          onClicked: {
            Config.controlCenterOpen = false;
            Config.lockActive = true;
          }
        }

        PillButton {
          iconName: "power"
          danger: true
          implicitWidth: 40
          implicitHeight: 36
          paddingH: 0
          paddingV: 0
          onClicked: {
            Config.controlCenterOpen = false;
            SystemState.runCtl(["power", "shutdown"]);
          }
        }
      }
    }
  }
}
