import QtQuick
import "../theme"

Canvas {
  id: canvas

  property color dotColor: Theme.dotGrid
  property real dotOpacity: Theme.dotMatrixOpacity
  property int gridStep: 10
  property real dotRadius: 1.0

  opacity: dotOpacity
  antialiasing: false
  renderStrategy: Canvas.Threaded

  onDotColorChanged: requestPaint()
  onGridStepChanged: requestPaint()
  onDotRadiusChanged: requestPaint()
  onWidthChanged: requestPaint()
  onHeightChanged: requestPaint()

  onPaint: {
    const ctx = getContext("2d");
    ctx.clearRect(0, 0, width, height);
    if (width <= 0 || height <= 0 || gridStep < 4) {
      return;
    }
    ctx.fillStyle = dotColor;
    const offset = Math.floor(gridStep / 2);
    for (let y = offset; y < height; y += gridStep) {
      for (let x = offset; x < width; x += gridStep) {
        ctx.beginPath();
        ctx.arc(x, y, dotRadius, 0, Math.PI * 2);
        ctx.fill();
      }
    }
  }
}
