import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../../theme"
import "../../services"
import "../../components"
import "WallpaperRenderer.js" as Renderer

PanelWindow {
  id: pickerWin

  visible: Config.wallpaperPickerOpen

  anchors {
    bottom: true
  }
  margins {
    bottom: 24
  }

  implicitWidth: 744
  implicitHeight: pickerCard.implicitHeight
  color: "transparent"

  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "nothing-wallpaper-picker"
  WlrLayershell.keyboardFocus: Config.wallpaperPickerOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
  exclusionMode: ExclusionMode.Ignore

  property int selectedIndex: 0

  function syncSelectedToActive(): void {
    const items = WallpaperService.allItems;
    for (let i = 0; i < items.length; i++) {
      if (items[i].id === WallpaperService.activeId) {
        selectedIndex = i;
        return;
      }
    }
    selectedIndex = 0;
  }

  function previewAt(idx: int): void {
    const items = WallpaperService.allItems;
    if (items.length === 0) {
      return;
    }
    const bounded = (idx + items.length) % items.length;
    selectedIndex = bounded;
    WallpaperService.startPreview(items[bounded]);
  }

  function confirmSelection(): void {
    const items = WallpaperService.allItems;
    if (items.length > 0) {
      const idx = Math.max(0, Math.min(items.length - 1, selectedIndex));
      WallpaperService.applyItem(items[idx]);
    }
    Config.wallpaperPickerOpen = false;
  }

  function cancelAndClose(): void {
    WallpaperService.clearPreview();
    Config.wallpaperPickerOpen = false;
  }

  onVisibleChanged: {
    if (visible) {
      WallpaperService.scanCustomWallpapers();
      syncSelectedToActive();
      keyHandler.forceActiveFocus();
    } else {
      WallpaperService.clearPreview();
    }
  }

  HyprlandFocusGrab {
    active: Config.wallpaperPickerOpen
    windows: [pickerWin]
    onCleared: pickerWin.cancelAndClose()
  }

  NothingCard {
    id: pickerCard
    anchors.left: parent.left
    anchors.right: parent.right
    radius: Theme.radiusXl
    cardPadding: Theme.spaceLg
    showDotGrid: false
    implicitHeight: pickerCol.implicitHeight + Theme.spaceLg * 2

    Item {
      id: keyHandler
      focus: Config.wallpaperPickerOpen

      Keys.onEscapePressed: pickerWin.cancelAndClose()
      Keys.onReturnPressed: pickerWin.confirmSelection()
      Keys.onEnterPressed: pickerWin.confirmSelection()
      Keys.onLeftPressed: pickerWin.previewAt(pickerWin.selectedIndex - 1)
      Keys.onRightPressed: pickerWin.previewAt(pickerWin.selectedIndex + 1)
      Keys.onUpPressed: pickerWin.previewAt(pickerWin.selectedIndex - 3)
      Keys.onDownPressed: pickerWin.previewAt(pickerWin.selectedIndex + 3)

      Keys.onPressed: event => {
        if (event.key === Qt.Key_H) {
          pickerWin.previewAt(pickerWin.selectedIndex - 1);
          event.accepted = true;
        } else if (event.key === Qt.Key_L) {
          pickerWin.previewAt(pickerWin.selectedIndex + 1);
          event.accepted = true;
        } else if (event.key === Qt.Key_K) {
          pickerWin.previewAt(pickerWin.selectedIndex - 3);
          event.accepted = true;
        } else if (event.key === Qt.Key_J) {
          pickerWin.previewAt(pickerWin.selectedIndex + 3);
          event.accepted = true;
        } else if (event.key === Qt.Key_R) {
          WallpaperService.scanCustomWallpapers();
          event.accepted = true;
        } else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_9) {
          const num = event.key - Qt.Key_1;
          if (num < WallpaperService.allItems.length) {
            pickerWin.previewAt(num);
            event.accepted = true;
          }
        }
      }
    }

    ColumnLayout {
      id: pickerCol
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: Theme.spaceLg
      spacing: Theme.spaceMd

      // Header Row
      RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceSm

        IconGlyph {
          name: "wallpaper"
          size: 15
          glyphColor: Theme.textPrimary
          Layout.alignment: Qt.AlignVCenter
        }

        Text {
          text: "( WALLPAPER STUDIO · " + WallpaperService.allItems.length + " )"
          font.family: Theme.fontMono
          font.pixelSize: Theme.sizeMicro
          font.letterSpacing: Theme.trackingMicro
          color: Theme.textMuted
          Layout.fillWidth: true
        }

        PillButton {
          label: Theme.isDark ? "DARK" : "LIGHT"
          iconName: Theme.isDark ? "moon" : "sun"
          implicitHeight: 26
          paddingH: Theme.spaceSm + 2
          paddingV: Theme.spaceXs
          onClicked: Config.toggleTheme()
        }

        PillButton {
          iconName: "close"
          ghost: true
          implicitWidth: 26
          implicitHeight: 26
          paddingH: 0
          paddingV: 0
          onClicked: pickerWin.cancelAndClose()
        }
      }

      // 3-Column Live Thumbnail Grid
      Flickable {
        Layout.fillWidth: true
        implicitHeight: Math.min(350, thumbGrid.implicitHeight)
        contentWidth: width
        contentHeight: thumbGrid.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        GridLayout {
          id: thumbGrid
          width: parent.width
          columns: 3
          rowSpacing: Theme.spaceSm + 2
          columnSpacing: Theme.spaceSm + 2

          Repeater {
            model: WallpaperService.allItems

            delegate: Rectangle {
              id: thumbCard
              required property var modelData
              required property int index

              readonly property bool isSelected: index === pickerWin.selectedIndex
              readonly property bool isApplied: modelData.id === WallpaperService.activeId

              Layout.fillWidth: true
              implicitHeight: 162
              radius: Theme.radiusMd
              color: isSelected ? Theme.bgElevated : Theme.bgBase
              border.width: isSelected ? 2 : Theme.borderWidth
              border.color: isSelected ? Theme.textPrimary : (thumbArea.containsMouse ? Theme.borderStrong : Theme.borderHairline)
              clip: true

              Behavior on border.color {
                ColorAnimation {
                  duration: Theme.durInstant
                  easing.type: Easing.OutCubic
                }
              }

              ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.spaceXs + 2
                spacing: Theme.spaceXs + 2

                // 16:9 Live Preview Canvas or Image Thumbnail
                Rectangle {
                  Layout.fillWidth: true
                  Layout.fillHeight: true
                  radius: Theme.radiusSm
                  color: Theme.bgVoid
                  border.width: Theme.borderWidth
                  border.color: Theme.borderHairline
                  clip: true

                  Canvas {
                    anchors.fill: parent
                    visible: thumbCard.modelData.kind !== "image"
                    antialiasing: true

                    property string preset: thumbCard.modelData.id
                    property color bgCol: Theme.bgVoid
                    property color dotCol: Theme.dotGrid
                    property color ringCol: Theme.borderHairline
                    property color strongCol: Theme.borderStrong
                    property color markerCol: Theme.textSecondary
                    property bool darkFlag: Theme.isDark

                    onPresetChanged: requestPaint()
                    onBgColChanged: requestPaint()
                    onDarkFlagChanged: requestPaint()
                    onWidthChanged: requestPaint()
                    onHeightChanged: requestPaint()

                    onPaint: {
                      const ctx = getContext("2d");
                      Renderer.drawPreset(
                        ctx,
                        width,
                        height,
                        preset,
                        {
                          bgVoid: String(bgCol),
                          dotGrid: String(dotCol),
                          borderHairline: String(ringCol),
                          borderStrong: String(strongCol),
                          textSecondary: String(markerCol)
                        },
                        darkFlag,
                        true
                      );
                    }
                  }

                  Image {
                    anchors.fill: parent
                    visible: thumbCard.modelData.kind === "image"
                    source: thumbCard.modelData.kind === "image" ? thumbCard.modelData.imagePath : ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    sourceSize.width: 320
                    smooth: true
                  }

                  // Index Pill (top-left)
                  Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: Theme.spaceXs + 2
                    implicitWidth: idxTxt.implicitWidth + 12
                    implicitHeight: 20
                    radius: Theme.radiusPill
                    color: thumbCard.isSelected ? Theme.textPrimary : Theme.bgBase
                    border.width: Theme.borderWidth
                    border.color: thumbCard.isSelected ? Theme.textPrimary : Theme.borderHairline

                    DotMatrixText {
                      id: idxTxt
                      anchors.centerIn: parent
                      text: thumbCard.modelData.indexLabel || "01"
                      font.pixelSize: Theme.sizeMicro
                      font.weight: Font.Bold
                      color: thumbCard.isSelected ? Theme.textInverted : Theme.textPrimary
                    }
                  }

                  // Active Marker Pill (top-right)
                  Rectangle {
                    visible: thumbCard.isApplied
                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.margins: Theme.spaceXs + 2
                    implicitWidth: actTxt.implicitWidth + 12
                    implicitHeight: 20
                    radius: Theme.radiusPill
                    color: Theme.bgBase
                    border.width: Theme.borderWidth
                    border.color: Theme.borderStrong

                    Text {
                      id: actTxt
                      anchors.centerIn: parent
                      text: "ACTIVE"
                      font.family: Theme.fontMono
                      font.pixelSize: Theme.sizeMicro - 1
                      font.letterSpacing: Theme.trackingMicro
                      color: Theme.textPrimary
                    }
                  }
                }

                // Card Caption
                RowLayout {
                  Layout.fillWidth: true
                  Layout.leftMargin: Theme.spaceXs
                  Layout.rightMargin: Theme.spaceXs
                  spacing: Theme.spaceXs

                  ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    Text {
                      text: thumbCard.modelData.title || ""
                      font.family: Theme.fontSans
                      font.pixelSize: Theme.sizeLabel + 1
                      font.weight: Font.DemiBold
                      color: Theme.textPrimary
                      elide: Text.ElideRight
                      Layout.fillWidth: true
                    }

                    Text {
                      text: thumbCard.modelData.subtitle || ""
                      font.family: Theme.fontSans
                      font.pixelSize: Theme.sizeMicro
                      color: Theme.textSecondary
                      elide: Text.ElideRight
                      Layout.fillWidth: true
                    }
                  }
                }
              }

              MouseArea {
                id: thumbArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: pickerWin.previewAt(thumbCard.index)
                onClicked: {
                  pickerWin.selectedIndex = thumbCard.index;
                  pickerWin.confirmSelection();
                }
              }
            }
          }
        }
      }

      // Footer Hints + Apply Pill
      Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Theme.borderHairline
      }

      RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceMd

        Text {
          text: "←/→ PREVIEW  ·  ENTER APPLY  ·  ESC CANCEL  ·  ~/Pictures/Wallpapers"
          font.family: Theme.fontMono
          font.pixelSize: Theme.sizeMicro
          font.letterSpacing: Theme.trackingMicro
          color: Theme.textMuted
          elide: Text.ElideRight
          Layout.fillWidth: true
        }

        PillButton {
          label: "Отмена"
          ghost: true
          implicitHeight: 30
          paddingH: Theme.spaceMd
          paddingV: Theme.spaceXs
          onClicked: pickerWin.cancelAndClose()
        }

        PillButton {
          label: "Применить"
          active: true
          implicitHeight: 30
          paddingH: Theme.spaceLg
          paddingV: Theme.spaceXs
          onClicked: pickerWin.confirmSelection()
        }
      }
    }
  }
}
