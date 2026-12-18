import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../../theme"
import "../../services"
import "../../components"

PanelWindow {
  id: sheetWin

  visible: Config.cheatsheetOpen

  anchors {
    top: true
  }
  margins {
    top: 84
  }

  implicitWidth: 660
  implicitHeight: sheetCard.implicitHeight
  color: "transparent"

  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "nothing-cheatsheet"
  WlrLayershell.keyboardFocus: Config.cheatsheetOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
  exclusionMode: ExclusionMode.Ignore

  HyprlandFocusGrab {
    active: Config.cheatsheetOpen
    windows: [sheetWin]
    onCleared: Config.cheatsheetOpen = false
  }

  readonly property var sections: [
    {
      title: "SHELL & APPS",
      items: [
        { keys: "SUPER + ENTER", desc: "Терминал (Kitty)" },
        { keys: "SUPER + B", desc: "Браузер (Helium)" },
        { keys: "SUPER + T", desc: "AyuGram Desktop" },
        { keys: "SUPER + E", desc: "Файлы (Thunar)" },
        { keys: "SUPER + SPACE", desc: "App Launcher / Калькулятор" },
        { keys: "SUPER + N", desc: "Control Center" },
        { keys: "SUPER + W", desc: "Выбор обоев с превью" },
        { keys: "SUPER + SHIFT + W", desc: "Следующие обои (+OSD)" },
        { keys: "SUPER + V", desc: "История буфера (cliphist)" },
        { keys: "SUPER + SHIFT + T", desc: "Тема Dark / Light" }
      ]
    },
    {
      title: "WINDOWS & WORKSPACES",
      items: [
        { keys: "SUPER + Q", desc: "Закрыть окно" },
        { keys: "SUPER + F / SHIFT+F", desc: "Полный экран / Floating" },
        { keys: "SUPER + 1..9", desc: "Переключить воркспейс" },
        { keys: "SUPER + SHIFT + 1..9", desc: "Перенести окно" },
        { keys: "SUPER + ARROWS", desc: "Фокус (SHIFT: обмен)" },
        { keys: "ALT + SHIFT", desc: "Смена раскладки EN / RU" }
      ]
    },
    {
      title: "CAPTURE & SESSION",
      items: [
        { keys: "SUPER + SHIFT + S", desc: "Скриншот области + Satty" },
        { keys: "SUPER + SHIFT + P", desc: "Скриншот всего экрана" },
        { keys: "SUPER + L", desc: "Экран блокировки" },
        { keys: "SUPER + SHIFT + R", desc: "Перезагрузить Hypr + QS" }
      ]
    }
  ]

  NothingCard {
    id: sheetCard
    anchors.left: parent.left
    anchors.right: parent.right
    radius: Theme.radiusXl
    cardPadding: Theme.spaceLg
    showDotGrid: true
    implicitHeight: sheetCol.implicitHeight + Theme.spaceLg * 2

    focus: Config.cheatsheetOpen
    Keys.onEscapePressed: Config.cheatsheetOpen = false

    ColumnLayout {
      id: sheetCol
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: Theme.spaceLg
      spacing: Theme.spaceMd

      RowLayout {
        Layout.fillWidth: true

        Text {
          text: "( KEYBIND MATRIX · HYPRLAND LUA )"
          font.family: Theme.fontMono
          font.pixelSize: Theme.sizeMicro
          font.letterSpacing: Theme.trackingMicro
          color: Theme.textMuted
          Layout.fillWidth: true
        }

        PillButton {
          iconName: "close"
          ghost: true
          implicitWidth: 26
          implicitHeight: 26
          paddingH: 0
          paddingV: 0
          onClicked: Config.cheatsheetOpen = false
        }
      }

      ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceMd

        Repeater {
          model: sheetWin.sections

          delegate: NothingCard {
            required property var modelData
            Layout.fillWidth: true
            elevated: true
            radius: Theme.radiusMd
            implicitHeight: secCol.implicitHeight + Theme.spaceMd * 2

            ColumnLayout {
              id: secCol
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.top: parent.top
              anchors.margins: Theme.spaceMd
              spacing: Theme.spaceSm

              Text {
                text: modelData.title
                font.family: Theme.fontMono
                font.pixelSize: Theme.sizeMicro
                font.letterSpacing: Theme.trackingMicro
                color: Theme.textSecondary
              }

              GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: Theme.spaceLg
                rowSpacing: Theme.spaceXs + 2

                Repeater {
                  model: modelData.items

                  delegate: RowLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: Theme.spaceSm

                    Rectangle {
                      implicitWidth: keyLbl.implicitWidth + Theme.spaceSm * 2
                      implicitHeight: 22
                      radius: Theme.radiusXs
                      color: Theme.bgBase
                      border.width: Theme.borderWidth
                      border.color: Theme.borderHairline

                      Text {
                        id: keyLbl
                        anchors.centerIn: parent
                        text: modelData.keys
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.sizeMicro
                        color: Theme.textPrimary
                      }
                    }

                    Text {
                      text: modelData.desc
                      font.family: Theme.fontSans
                      font.pixelSize: Theme.sizeLabel + 1
                      color: Theme.textSecondary
                      elide: Text.ElideRight
                      Layout.fillWidth: true
                    }
                  }
                }
              }
            }
          }
        }
      }

      Text {
        text: "PRESS ESC TO CLOSE"
        font.family: Theme.fontMono
        font.pixelSize: Theme.sizeMicro
        font.letterSpacing: Theme.trackingMicro
        color: Theme.textMuted
        Layout.alignment: Qt.AlignRight
      }
    }
  }
}
