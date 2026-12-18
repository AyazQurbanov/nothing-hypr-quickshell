import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../theme"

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

  Canvas {
    id: wallpaperCanvas
    anchors.fill: parent
    antialiasing: true

    property color bgCol: Theme.bgVoid
    property color dotCol: Theme.dotGrid
    property color ringCol: Theme.borderHairline
    property color strongRingCol: Theme.borderStrong
    property color markerCol: Theme.textSecondary
    property bool darkFlag: Theme.isDark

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
      ctx.clearRect(0, 0, width, height);
      if (width <= 0 || height <= 0) {
        return;
      }

      // Base OLED void or Crisp Light backdrop
      ctx.fillStyle = bgCol;
      ctx.fillRect(0, 0, width, height);

      // Architectural dot-matrix substrate
      const step = 22;
      ctx.fillStyle = dotCol;
      ctx.globalAlpha = darkFlag ? 0.55 : 0.65;
      for (let y = 11; y < height; y += step) {
        for (let x = 11; x < width; x += step) {
          ctx.beginPath();
          ctx.arc(x, y, 1.0, 0, Math.PI * 2);
          ctx.fill();
        }
      }

      // Concentric Nothing hardware rings (inspired by Glyph coil geometry)
      const cx = width * 0.5;
      const cy = height * 0.52;
      const unit = Math.min(width, height);
      const radii = [unit * 0.14, unit * 0.24, unit * 0.34, unit * 0.44];

      ctx.globalAlpha = darkFlag ? 0.72 : 0.85;
      for (let i = 0; i < radii.length; i++) {
        ctx.beginPath();
        ctx.strokeStyle = i === 1 ? strongRingCol : ringCol;
        ctx.lineWidth = i === 1 ? 1.25 : 1.0;
        if (i === 2) {
          ctx.setLineDash([4, 8]);
        } else {
          ctx.setLineDash([]);
        }
        ctx.arc(cx, cy, radii[i], 0, Math.PI * 2);
        ctx.stroke();
      }
      ctx.setLineDash([]);

      // Subtle segmented Glyph arc on upper-right quadrant
      ctx.globalAlpha = darkFlag ? 0.42 : 0.55;
      const arcR = unit * 0.29;
      for (let s = 0; s < 16; s++) {
        const ang = -Math.PI * 0.42 + s * 0.055;
        ctx.beginPath();
        ctx.arc(cx + Math.cos(ang) * arcR, cy + Math.sin(ang) * arcR, 1.8, 0, Math.PI * 2);
        ctx.fillStyle = strongRingCol;
        ctx.fill();
      }

      // Precision alignment crosshairs at bottom corners
      ctx.globalAlpha = 0.55;
      ctx.strokeStyle = ringCol;
      ctx.lineWidth = 1;
      const m = 36;
      const arm = 8;
      const corners = [
        [m, height - m],
        [width - m, height - m]
      ];
      for (let c = 0; c < corners.length; c++) {
        const px = corners[c][0];
        const py = corners[c][1];
        ctx.beginPath();
        ctx.moveTo(px - arm, py);
        ctx.lineTo(px + arm, py);
        ctx.moveTo(px, py - arm);
        ctx.lineTo(px, py + arm);
        ctx.stroke();
      }

      // Restrained monochrome hardware calibration dot (keeps Nothing Red budget strictly for live UI alerts)
      ctx.globalAlpha = 0.7;
      ctx.beginPath();
      ctx.arc(cx + radii[1], cy, 2.5, 0, Math.PI * 2);
      ctx.fillStyle = markerCol;
      ctx.fill();
      ctx.globalAlpha = 1.0;
    }
  }
}
