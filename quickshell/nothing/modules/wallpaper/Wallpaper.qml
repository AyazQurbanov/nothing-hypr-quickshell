import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../services"
import "WallpaperRenderer.js" as Renderer

PanelWindow {
  id: wallWin

  required property var targetScreen
  screen: targetScreen

  anchors {
    top: true
    bottom: true
    left: true
    right: true
  }

  color: Theme.bgVoid

  WlrLayershell.layer: WlrLayer.Background
  WlrLayershell.namespace: "nothing-wallpaper"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  exclusionMode: ExclusionMode.Ignore

  // Procedural Nothing OS wallpaper canvas
  Canvas {
    id: wallpaperCanvas
    anchors.fill: parent
    visible: WallpaperService.effectiveKind !== "image"
    antialiasing: true

    property string presetId: WallpaperService.effectiveId
    property color bgCol: Theme.bgVoid
    property color dotCol: Theme.dotGrid
    property color ringCol: Theme.borderHairline
    property color strongRingCol: Theme.borderStrong
    property color markerCol: Theme.textSecondary
    property bool darkFlag: Theme.isDark

    onPresetIdChanged: requestPaint()
    onBgColChanged: requestPaint()
    onDotColChanged: requestPaint()
    onRingColChanged: requestPaint()
    onStrongRingColChanged: requestPaint()
    onMarkerColChanged: requestPaint()
    onDarkFlagChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
      const ctx = getContext("2d");
      Renderer.drawPreset(
        ctx,
        width,
        height,
        presetId,
        {
          bgVoid: String(bgCol),
          dotGrid: String(dotCol),
          borderHairline: String(ringCol),
          borderStrong: String(strongRingCol),
          textSecondary: String(markerCol)
        },
        darkFlag,
        false
      );
    }
  }

  // Optional custom local image wallpaper (from ~/Pictures/Wallpapers)
  Image {
    anchors.fill: parent
    visible: WallpaperService.effectiveKind === "image" && WallpaperService.effectiveImagePath.length > 0
    source: WallpaperService.effectiveKind === "image" ? WallpaperService.effectiveImagePath : ""
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
    smooth: true
    cache: true
  }
}
