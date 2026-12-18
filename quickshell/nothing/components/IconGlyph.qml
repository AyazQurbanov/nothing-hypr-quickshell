import QtQuick
import "../theme"

Canvas {
  id: icon

  property string name: "dot"
  property int size: 16
  property color glyphColor: Theme.textPrimary
  property real strokeWidth: 1.5

  implicitWidth: size
  implicitHeight: size
  width: size
  height: size
  antialiasing: true

  onNameChanged: requestPaint()
  onGlyphColorChanged: requestPaint()
  onSizeChanged: requestPaint()

  onPaint: {
    const ctx = getContext("2d");
    ctx.clearRect(0, 0, width, height);
    ctx.save();
    ctx.strokeStyle = glyphColor;
    ctx.fillStyle = glyphColor;
    ctx.lineWidth = strokeWidth;
    ctx.lineCap = "round";
    ctx.lineJoin = "round";

    const s = Math.min(width, height);
    const c = s / 2;

    if (name === "wifi") {
      ctx.beginPath();
      ctx.arc(c, s * 0.78, s * 0.56, Math.PI * 1.22, Math.PI * 1.78);
      ctx.stroke();
      ctx.beginPath();
      ctx.arc(c, s * 0.78, s * 0.34, Math.PI * 1.22, Math.PI * 1.78);
      ctx.stroke();
      ctx.beginPath();
      ctx.arc(c, s * 0.76, s * 0.08, 0, Math.PI * 2);
      ctx.fill();
    } else if (name === "bluetooth") {
      ctx.beginPath();
      ctx.moveTo(c - s * 0.16, s * 0.32);
      ctx.lineTo(c + s * 0.22, s * 0.68);
      ctx.lineTo(c, s * 0.86);
      ctx.lineTo(c, s * 0.14);
      ctx.lineTo(c + s * 0.22, s * 0.32);
      ctx.lineTo(c - s * 0.16, s * 0.68);
      ctx.stroke();
    } else if (name === "volume" || name === "volume-mute") {
      ctx.beginPath();
      ctx.moveTo(s * 0.16, s * 0.40);
      ctx.lineTo(s * 0.34, s * 0.40);
      ctx.lineTo(s * 0.54, s * 0.22);
      ctx.lineTo(s * 0.54, s * 0.78);
      ctx.lineTo(s * 0.34, s * 0.60);
      ctx.lineTo(s * 0.16, s * 0.60);
      ctx.closePath();
      ctx.stroke();
      if (name === "volume-mute") {
        ctx.beginPath();
        ctx.moveTo(s * 0.68, s * 0.36);
        ctx.lineTo(s * 0.88, s * 0.64);
        ctx.moveTo(s * 0.88, s * 0.36);
        ctx.lineTo(s * 0.68, s * 0.64);
        ctx.stroke();
      } else {
        ctx.beginPath();
        ctx.arc(s * 0.56, c, s * 0.22, -0.7, 0.7);
        ctx.stroke();
      }
    } else if (name === "mic" || name === "mic-mute") {
      ctx.beginPath();
      ctx.roundedRect(c - s * 0.14, s * 0.14, s * 0.28, s * 0.42, s * 0.14, s * 0.14);
      ctx.stroke();
      ctx.beginPath();
      ctx.arc(c, s * 0.48, s * 0.26, 0.15, Math.PI - 0.15);
      ctx.stroke();
      ctx.beginPath();
      ctx.moveTo(c, s * 0.74);
      ctx.lineTo(c, s * 0.88);
      ctx.stroke();
      if (name === "mic-mute") {
        ctx.beginPath();
        ctx.moveTo(s * 0.20, s * 0.20);
        ctx.lineTo(s * 0.80, s * 0.80);
        ctx.stroke();
      }
    } else if (name === "brightness" || name === "sun") {
      ctx.beginPath();
      ctx.arc(c, c, s * 0.19, 0, Math.PI * 2);
      ctx.stroke();
      for (let i = 0; i < 8; i++) {
        const a = (i * Math.PI) / 4;
        ctx.beginPath();
        ctx.moveTo(c + Math.cos(a) * s * 0.30, c + Math.sin(a) * s * 0.30);
        ctx.lineTo(c + Math.cos(a) * s * 0.40, c + Math.sin(a) * s * 0.40);
        ctx.stroke();
      }
    } else if (name === "moon") {
      ctx.beginPath();
      ctx.arc(c, c, s * 0.32, 0.4, Math.PI * 1.75);
      ctx.stroke();
    } else if (name === "bell" || name === "bell-off") {
      ctx.beginPath();
      ctx.arc(c, s * 0.44, s * 0.24, Math.PI, 0);
      ctx.lineTo(c + s * 0.28, s * 0.72);
      ctx.lineTo(c - s * 0.28, s * 0.72);
      ctx.closePath();
      ctx.stroke();
      if (name === "bell-off") {
        ctx.beginPath();
        ctx.moveTo(s * 0.20, s * 0.20);
        ctx.lineTo(s * 0.80, s * 0.80);
        ctx.stroke();
      }
    } else if (name === "coffee") {
      ctx.beginPath();
      ctx.rect(s * 0.22, s * 0.36, s * 0.44, s * 0.40);
      ctx.stroke();
      ctx.beginPath();
      ctx.arc(s * 0.66, s * 0.54, s * 0.12, -Math.PI / 2, Math.PI / 2);
      ctx.stroke();
    } else if (name === "search") {
      ctx.beginPath();
      ctx.arc(s * 0.44, s * 0.44, s * 0.26, 0, Math.PI * 2);
      ctx.stroke();
      ctx.beginPath();
      ctx.moveTo(s * 0.63, s * 0.63);
      ctx.lineTo(s * 0.84, s * 0.84);
      ctx.stroke();
    } else if (name === "lock") {
      ctx.beginPath();
      ctx.rect(s * 0.22, s * 0.46, s * 0.56, s * 0.38);
      ctx.stroke();
      ctx.beginPath();
      ctx.arc(c, s * 0.46, s * 0.18, Math.PI, 0);
      ctx.stroke();
    } else if (name === "camera") {
      ctx.beginPath();
      ctx.rect(s * 0.14, s * 0.28, s * 0.72, s * 0.50);
      ctx.stroke();
      ctx.beginPath();
      ctx.arc(c, s * 0.53, s * 0.15, 0, Math.PI * 2);
      ctx.stroke();
    } else if (name === "power") {
      ctx.beginPath();
      ctx.arc(c, s * 0.54, s * 0.28, -0.95, Math.PI + 0.95);
      ctx.stroke();
      ctx.beginPath();
      ctx.moveTo(c, s * 0.16);
      ctx.lineTo(c, s * 0.50);
      ctx.stroke();
    } else if (name === "play") {
      ctx.beginPath();
      ctx.moveTo(s * 0.30, s * 0.22);
      ctx.lineTo(s * 0.78, c);
      ctx.lineTo(s * 0.30, s * 0.78);
      ctx.closePath();
      ctx.fill();
    } else if (name === "pause") {
      ctx.fillRect(s * 0.28, s * 0.22, s * 0.15, s * 0.56);
      ctx.fillRect(s * 0.57, s * 0.22, s * 0.15, s * 0.56);
    } else if (name === "next") {
      ctx.beginPath();
      ctx.moveTo(s * 0.24, s * 0.26);
      ctx.lineTo(s * 0.62, c);
      ctx.lineTo(s * 0.24, s * 0.74);
      ctx.closePath();
      ctx.fill();
      ctx.fillRect(s * 0.68, s * 0.26, s * 0.10, s * 0.48);
    } else if (name === "prev") {
      ctx.fillRect(s * 0.22, s * 0.26, s * 0.10, s * 0.48);
      ctx.beginPath();
      ctx.moveTo(s * 0.76, s * 0.26);
      ctx.lineTo(s * 0.38, c);
      ctx.lineTo(s * 0.76, s * 0.74);
      ctx.closePath();
      ctx.fill();
    } else if (name === "sliders") {
      const ys = [s * 0.28, c, s * 0.72];
      const xs = [s * 0.36, s * 0.66, s * 0.44];
      for (let i = 0; i < 3; i++) {
        ctx.beginPath();
        ctx.moveTo(s * 0.16, ys[i]);
        ctx.lineTo(s * 0.84, ys[i]);
        ctx.stroke();
        ctx.beginPath();
        ctx.arc(xs[i], ys[i], s * 0.08, 0, Math.PI * 2);
        ctx.fill();
      }
    } else if (name === "close") {
      ctx.beginPath();
      ctx.moveTo(s * 0.26, s * 0.26);
      ctx.lineTo(s * 0.74, s * 0.74);
      ctx.moveTo(s * 0.74, s * 0.26);
      ctx.lineTo(s * 0.26, s * 0.74);
      ctx.stroke();
    } else if (name === "wallpaper") {
      ctx.beginPath();
      ctx.rect(s * 0.14, s * 0.22, s * 0.72, s * 0.56);
      ctx.stroke();
      ctx.beginPath();
      ctx.arc(s * 0.36, s * 0.42, s * 0.08, 0, Math.PI * 2);
      ctx.fill();
      ctx.beginPath();
      ctx.moveTo(s * 0.20, s * 0.72);
      ctx.lineTo(s * 0.46, s * 0.48);
      ctx.lineTo(s * 0.62, s * 0.62);
      ctx.lineTo(s * 0.74, s * 0.50);
      ctx.lineTo(s * 0.84, s * 0.72);
      ctx.stroke();
    } else if (name === "battery" || name === "battery-charging") {
      ctx.beginPath();
      ctx.rect(s * 0.12, s * 0.28, s * 0.68, s * 0.44);
      ctx.stroke();
      ctx.fillRect(s * 0.82, s * 0.40, s * 0.08, s * 0.20);
      if (name === "battery-charging") {
        ctx.beginPath();
        ctx.moveTo(s * 0.50, s * 0.34);
        ctx.lineTo(s * 0.38, s * 0.52);
        ctx.lineTo(s * 0.48, s * 0.52);
        ctx.lineTo(s * 0.44, s * 0.66);
        ctx.lineTo(s * 0.58, s * 0.48);
        ctx.lineTo(s * 0.48, s * 0.48);
        ctx.closePath();
        ctx.fill();
      }
    } else {
      ctx.beginPath();
      ctx.arc(c, c, s * 0.22, 0, Math.PI * 2);
      ctx.fill();
    }

    ctx.restore();
  }
}
