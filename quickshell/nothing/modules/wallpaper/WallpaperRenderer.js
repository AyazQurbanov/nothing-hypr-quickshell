// Shared procedural Nothing OS 3/4 wallpaper renderer (used by Wallpaper.qml and WallpaperPicker.qml)
.pragma library

function drawPreset(ctx, width, height, presetId, colors, isDark, isThumb) {
  ctx.clearRect(0, 0, width, height);
  if (width <= 0 || height <= 0) {
    return;
  }

  var bgCol = colors.bgVoid;
  var dotCol = colors.dotGrid;
  var ringCol = colors.borderHairline;
  var strongCol = colors.borderStrong;
  var markerCol = colors.textSecondary;

  ctx.save();
  ctx.fillStyle = bgCol;
  ctx.fillRect(0, 0, width, height);

  var scale = isThumb ? 0.36 : 1.0;
  var unit = Math.min(width, height);
  var cx = width * 0.5;
  var cy = height * 0.52;

  if (presetId === "dot-horizon") {
    // Architectural halftone dot-matrix horizon wave
    var stepH = isThumb ? 7 : 18;
    ctx.fillStyle = strongCol;
    for (var y = stepH * 0.5; y < height; y += stepH) {
      var ny = y / height;
      for (var x = stepH * 0.5; x < width; x += stepH) {
        var nx = x / width;
        var wave = 0.58 + Math.sin(nx * Math.PI * 2.0 - 0.5) * 0.08 + Math.cos(nx * Math.PI * 4.0) * 0.025;
        var dist = Math.abs(ny - wave);
        var below = ny >= wave;
        var r = below ? Math.max(0.7, (2.6 - dist * 5.2) * (isThumb ? 0.55 : 1.0)) : (isThumb ? 0.45 : 0.8);
        ctx.globalAlpha = below
          ? Math.max(0.14, Math.min(0.88, 0.88 - dist * 1.9))
          : (isDark ? 0.24 : 0.32);
        ctx.fillStyle = dist < 0.06 ? markerCol : (below ? strongCol : dotCol);
        ctx.beginPath();
        ctx.arc(x, y, r, 0, Math.PI * 2);
        ctx.fill();
      }
    }
    // Crisp horizon datum hairline
    ctx.globalAlpha = 0.65;
    ctx.strokeStyle = ringCol;
    ctx.lineWidth = 1;
    ctx.beginPath();
    ctx.moveTo(width * 0.08, height * 0.58);
    ctx.lineTo(width * 0.92, height * 0.58);
    ctx.stroke();
  } else if (presetId === "matrix-grid") {
    // Swiss engineering coordinate grid + crosshair registration marks
    var cell = isThumb ? 18 : 64;
    ctx.strokeStyle = ringCol;
    ctx.lineWidth = 1;
    ctx.globalAlpha = isDark ? 0.42 : 0.58;
    for (var gx = cell; gx < width; gx += cell) {
      ctx.beginPath();
      ctx.moveTo(gx, 0);
      ctx.lineTo(gx, height);
      ctx.stroke();
    }
    for (var gy = cell; gy < height; gy += cell) {
      ctx.beginPath();
      ctx.moveTo(0, gy);
      ctx.lineTo(width, gy);
      ctx.stroke();
    }
    // Registration crosshairs at grid intersections along diagonal
    ctx.strokeStyle = markerCol;
    ctx.globalAlpha = 0.72;
    var arm = isThumb ? 3 : 7;
    for (var ix = cell; ix < width; ix += cell * 2) {
      for (var iy = cell; iy < height; iy += cell * 2) {
        ctx.beginPath();
        ctx.moveTo(ix - arm, iy);
        ctx.lineTo(ix + arm, iy);
        ctx.moveTo(ix, iy - arm);
        ctx.lineTo(ix, iy + arm);
        ctx.stroke();
      }
    }
    // Central precision frame
    ctx.strokeStyle = strongCol;
    ctx.globalAlpha = 0.75;
    var fw = width * 0.42;
    var fh = height * 0.42;
    ctx.strokeRect(cx - fw / 2, cy - fh / 2, fw, fh);
  } else if (presetId === "radial-pulse") {
    // Polar dotted concentric acoustic pulse rings
    var ringCount = isThumb ? 7 : 11;
    var maxR = unit * 0.46;
    for (var ri = 1; ri <= ringCount; ri++) {
      var frac = ri / ringCount;
      var rr = maxR * frac;
      var dots = Math.max(12, Math.round(ri * (isThumb ? 8 : 12)));
      var rad = (ri % 3 === 0 ? 2.1 : 1.25) * (isThumb ? 0.6 : 1.0);
      ctx.fillStyle = ri % 3 === 0 ? markerCol : strongCol;
      ctx.globalAlpha = Math.max(0.18, 0.85 - frac * 0.55);
      for (var di = 0; di < dots; di++) {
        var a = (di / dots) * Math.PI * 2;
        ctx.beginPath();
        ctx.arc(cx + Math.cos(a) * rr, cy + Math.sin(a) * rr, rad, 0, Math.PI * 2);
        ctx.fill();
      }
    }
    ctx.globalAlpha = 0.7;
    ctx.beginPath();
    ctx.arc(cx, cy, isThumb ? 2.2 : 4.5, 0, Math.PI * 2);
    ctx.fillStyle = markerCol;
    ctx.fill();
  } else if (presetId === "diagonal-scan") {
    // 45-degree industrial halftone dot band + twin hairline rails
    var stepD = isThumb ? 7 : 18;
    for (var dy = stepD * 0.5; dy < height; dy += stepD) {
      for (var dx = stepD * 0.5; dx < width; dx += stepD) {
        var diag = Math.abs((dx / width) - (dy / height));
        var inBand = diag < 0.24;
        ctx.globalAlpha = inBand ? Math.max(0.22, 0.82 - diag * 2.4) : (isDark ? 0.20 : 0.28);
        ctx.fillStyle = inBand ? strongCol : dotCol;
        var dr = inBand ? (isThumb ? 1.15 : 2.1) : (isThumb ? 0.55 : 0.9);
        ctx.beginPath();
        ctx.arc(dx, dy, dr, 0, Math.PI * 2);
        ctx.fill();
      }
    }
    ctx.globalAlpha = 0.72;
    ctx.strokeStyle = strongCol;
    ctx.lineWidth = 1;
    var offset = width * 0.14;
    ctx.beginPath();
    ctx.moveTo(offset, 0);
    ctx.lineTo(width, height - offset * (height / width));
    ctx.moveTo(0, offset * (height / width));
    ctx.lineTo(width - offset, height);
    ctx.stroke();
  } else if (presetId === "pure-oled") {
    // Minimalist OLED void with restrained perimeter micro-frame & corner registration marks
    var pad = isThumb ? 10 : 32;
    ctx.strokeStyle = ringCol;
    ctx.lineWidth = 1;
    ctx.globalAlpha = 0.55;
    ctx.strokeRect(pad, pad, width - pad * 2, height - pad * 2);

    ctx.strokeStyle = markerCol;
    ctx.globalAlpha = 0.75;
    var cLen = isThumb ? 5 : 14;
    var corners = [
      [pad, pad, 1, 1],
      [width - pad, pad, -1, 1],
      [pad, height - pad, 1, -1],
      [width - pad, height - pad, -1, -1]
    ];
    for (var ci = 0; ci < corners.length; ci++) {
      var cp = corners[ci];
      ctx.beginPath();
      ctx.moveTo(cp[0], cp[1] + cp[3] * cLen);
      ctx.lineTo(cp[0], cp[1]);
      ctx.lineTo(cp[0] + cp[2] * cLen, cp[1]);
      ctx.stroke();
    }
    ctx.globalAlpha = 0.45;
    ctx.beginPath();
    ctx.arc(cx, cy, isThumb ? 1.5 : 2.5, 0, Math.PI * 2);
    ctx.fillStyle = markerCol;
    ctx.fill();
  } else {
    // Default: "glyph-rings" — Concentric Nothing hardware coils + segmented Glyph arc + dot substrate
    var step = isThumb ? 9 : 22;
    ctx.fillStyle = dotCol;
    ctx.globalAlpha = isDark ? 0.55 : 0.65;
    for (var y2 = step * 0.5; y2 < height; y2 += step) {
      for (var x2 = step * 0.5; x2 < width; x2 += step) {
        ctx.beginPath();
        ctx.arc(x2, y2, isThumb ? 0.65 : 1.0, 0, Math.PI * 2);
        ctx.fill();
      }
    }

    var radii = [unit * 0.14, unit * 0.24, unit * 0.34, unit * 0.44];
    ctx.globalAlpha = isDark ? 0.72 : 0.85;
    for (var i = 0; i < radii.length; i++) {
      ctx.beginPath();
      ctx.strokeStyle = i === 1 ? strongCol : ringCol;
      ctx.lineWidth = i === 1 ? (isThumb ? 1.0 : 1.25) : 1.0;
      if (i === 2) {
        ctx.setLineDash(isThumb ? [2, 4] : [4, 8]);
      } else {
        ctx.setLineDash([]);
      }
      ctx.arc(cx, cy, radii[i], 0, Math.PI * 2);
      ctx.stroke();
    }
    ctx.setLineDash([]);

    ctx.globalAlpha = isDark ? 0.46 : 0.58;
    var arcR = unit * 0.29;
    for (var s = 0; s < 16; s++) {
      var ang = -Math.PI * 0.42 + s * 0.055;
      ctx.beginPath();
      ctx.arc(cx + Math.cos(ang) * arcR, cy + Math.sin(ang) * arcR, isThumb ? 1.1 : 1.8, 0, Math.PI * 2);
      ctx.fillStyle = strongCol;
      ctx.fill();
    }

    if (!isThumb) {
      ctx.globalAlpha = 0.55;
      ctx.strokeStyle = ringCol;
      ctx.lineWidth = 1;
      var m = 36;
      var arm2 = 8;
      var marks = [
        [m, height - m],
        [width - m, height - m]
      ];
      for (var mi = 0; mi < marks.length; mi++) {
        var px = marks[mi][0];
        var py = marks[mi][1];
        ctx.beginPath();
        ctx.moveTo(px - arm2, py);
        ctx.lineTo(px + arm2, py);
        ctx.moveTo(px, py - arm2);
        ctx.lineTo(px, py + arm2);
        ctx.stroke();
      }
    }

    ctx.globalAlpha = 0.75;
    ctx.beginPath();
    ctx.arc(cx + radii[1], cy, Math.max(1.4, 2.5 * scale), 0, Math.PI * 2);
    ctx.fillStyle = markerCol;
    ctx.fill();
  }

  ctx.globalAlpha = 1.0;
  ctx.restore();
}
