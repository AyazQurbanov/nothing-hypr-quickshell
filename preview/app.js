/* Interactive Windows Dry-Run Controller for Nothing OS 3/4 Preview */
(function () {
  "use strict";

  const ICONS = {
    wifi: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"><path d="M2.2 6.4a8.2 8.2 0 0 1 11.6 0"/><path d="M4.6 9.1a4.8 4.8 0 0 1 6.8 0"/><circle cx="8" cy="12.2" r="1.2" fill="currentColor" stroke="none"/></svg>',
    bluetooth: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M4.8 5.2 11.2 10.8 8 13.5V2.5l3.2 2.7-6.4 5.6"/></svg>',
    volume: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M2.5 6.4h2.8L8.8 3.5v9L5.3 9.6H2.5z"/><path d="M11.3 5.7a3.2 3.2 0 0 1 0 4.6"/></svg>',
    "volume-mute": '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M2.5 6.4h2.8L8.8 3.5v9L5.3 9.6H2.5z"/><path d="m11 6 3 4m0-4-3 4"/></svg>',
    mic: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"><rect x="5.8" y="2.2" width="4.4" height="6.8" rx="2.2"/><path d="M3.8 7.8a4.2 4.2 0 0 0 8.4 0M8 12v2.2"/></svg>',
    "mic-mute": '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"><rect x="5.8" y="2.2" width="4.4" height="6.8" rx="2.2"/><path d="M3.8 7.8a4.2 4.2 0 0 0 8.4 0M8 12v2.2M3 3l10 10"/></svg>',
    brightness: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"><circle cx="8" cy="8" r="2.8"/><path d="M8 1.8v1.6M8 12.6v1.6M1.8 8h1.6M12.6 8h1.6M3.6 3.6l1.1 1.1M11.3 11.3l1.1 1.1M12.4 3.6l-1.1 1.1M4.7 11.3l-1.1 1.1"/></svg>',
    moon: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"><path d="M12.6 10.2A5.2 5.2 0 1 1 5.8 3.4a4.2 4.2 0 0 0 6.8 6.8Z"/></svg>',
    sun: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"><circle cx="8" cy="8" r="2.8"/><path d="M8 1.8v1.6M8 12.6v1.6M1.8 8h1.6M12.6 8h1.6"/></svg>',
    bell: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M4.2 7a3.8 3.8 0 1 1 7.6 0l.8 4.4H3.4Z"/></svg>',
    "bell-off": '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M4.2 7a3.8 3.8 0 1 1 7.6 0l.8 4.4H3.4Z"/><path d="m2.8 2.8 10.4 10.4"/></svg>',
    battery: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5"><rect x="1.8" y="4.5" width="10.8" height="7" rx="1.2"/><path d="M13.8 6.6v2.8" stroke-linecap="round"/></svg>',
    sliders: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"><path d="M2.5 4.5h11M2.5 8h11M2.5 11.5h11"/><circle cx="5.8" cy="4.5" r="1.4" fill="currentColor"/><circle cx="10.5" cy="8" r="1.4" fill="currentColor"/><circle cx="6.8" cy="11.5" r="1.4" fill="currentColor"/></svg>',
    close: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"><path d="m4 4 8 8m0-8-8 8"/></svg>',
    play: '<svg viewBox="0 0 16 16" fill="currentColor"><path d="M4.5 3.2 12.6 8l-8.1 4.8Z"/></svg>',
    pause: '<svg viewBox="0 0 16 16" fill="currentColor"><rect x="4.2" y="3.2" width="2.6" height="9.6" rx="0.8"/><rect x="9.2" y="3.2" width="2.6" height="9.6" rx="0.8"/></svg>',
    prev: '<svg viewBox="0 0 16 16" fill="currentColor"><rect x="3.2" y="3.8" width="1.8" height="8.4" rx="0.6"/><path d="M12.4 3.8 6.1 8l6.3 4.2Z"/></svg>',
    next: '<svg viewBox="0 0 16 16" fill="currentColor"><path d="M3.6 3.8 9.9 8l-6.3 4.2Z"/><rect x="11" y="3.8" width="1.8" height="8.4" rx="0.6"/></svg>',
    power: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"><path d="M5 3.8a5 5 0 1 0 6 0M8 2.2v5"/></svg>',
    wallpaper: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect x="2" y="3.2" width="12" height="9.6" rx="1.6"/><circle cx="5.6" cy="6.4" r="1.1" fill="currentColor" stroke="none"/><path d="M3 11.4 7.2 7.5l2.5 2.4 1.8-1.8 1.5 1.7"/></svg>'
  };

  const WALLPAPER_PRESETS = [
    { id: "glyph-rings", indexLabel: "01", title: "Glyph Rings", subtitle: "Концентрические кольца", kind: "procedural", imageUrl: "" },
    { id: "dot-horizon", indexLabel: "02", title: "Dot Horizon", subtitle: "Точечная волна", kind: "procedural", imageUrl: "" },
    { id: "matrix-grid", indexLabel: "03", title: "Matrix Grid", subtitle: "Инженерная сетка", kind: "procedural", imageUrl: "" },
    { id: "radial-pulse", indexLabel: "04", title: "Radial Pulse", subtitle: "Акустический импульс", kind: "procedural", imageUrl: "" },
    { id: "diagonal-scan", indexLabel: "05", title: "Diagonal Scan", subtitle: "Диагональный растр", kind: "procedural", imageUrl: "" },
    { id: "pure-oled", indexLabel: "06", title: "Pure OLED", subtitle: "Чистый минимализм", kind: "procedural", imageUrl: "" }
  ];

  const APPS = [
    { name: "Kitty Terminal", sub: "Терминал · JetBrains Mono (RU/EN)", kind: "APP" },
    { name: "Helium Browser", sub: "Браузер · helium-browser (SUPER+B)", kind: "APP" },
    { name: "AyuGram Desktop", sub: "Мессенджер · Сообщения и каналы (SUPER+T)", kind: "APP" },
    { name: "Thunar", sub: "Файловый менеджер · GTK3", kind: "APP" },
    { name: "Настройки системы", sub: "Qt6 / GTK · Конфигурация темы и шрифтов", kind: "APP" },
    { name: "Pavucontrol", sub: "Аудио микшер · PipeWire", kind: "APP" },
    { name: "Network Connections", sub: "Сеть · Wi-Fi и Ethernet профили", kind: "APP" },
    { name: "Satty Annotator", sub: "Редактор скриншотов · grim + slurp", kind: "APP" }
  ];

  const CLIPBOARD = [
    "python scripts/sync_tokens.py --check",
    "qs -c nothing ipc call controlCenter toggle",
    "Привет, EndeavourOS · Nothing OS 3/4",
    "hyprctl monitors"
  ];

  const WORKSPACE_TITLES = {
    1: "kitty — hyprland.lua",
    2: "Helium Browser — wiki.hypr.land",
    3: "AyuGram — Новое сообщение",
    4: "",
    5: "Thunar — ~/Documents/dotfiles",
    6: "",
    7: "",
    8: "",
    9: ""
  };

  const KEYBIND_SECTIONS = [
    {
      title: "SHELL & APPS",
      items: [
        ["SUPER + ENTER", "Терминал (Kitty)"],
        ["SUPER + B", "Браузер (Helium)"],
        ["SUPER + T", "AyuGram Desktop"],
        ["SUPER + E", "Файлы (Thunar)"],
        ["SUPER + SPACE", "App Launcher / Калькулятор"],
        ["SUPER + N", "Control Center"],
        ["SUPER + W", "Выбор обоев с превью"],
        ["SUPER + SHIFT + W", "Следующие обои (+OSD)"],
        ["SUPER + V", "История буфера (cliphist)"],
        ["SUPER + SHIFT + T", "Тема Dark / Light"]
      ]
    },
    {
      title: "WINDOWS & WORKSPACES",
      items: [
        ["SUPER + Q", "Закрыть окно"],
        ["SUPER + F / SHIFT+F", "Полный экран / Floating"],
        ["SUPER + 1..9", "Переключить воркспейс"],
        ["SUPER + SHIFT + 1..9", "Перенести окно"],
        ["SUPER + ARROWS", "Фокус (SHIFT: обмен)"],
        ["ALT + SHIFT", "Смена раскладки EN / RU"]
      ]
    },
    {
      title: "CAPTURE & SESSION",
      items: [
        ["SUPER + SHIFT + S", "Скриншот области + Satty"],
        ["SUPER + SHIFT + P", "Скриншот всего экрана"],
        ["SUPER + L", "Экран блокировки"],
        ["SUPER + SHIFT + R", "Перезагрузить Hypr + QS"]
      ]
    }
  ];

  const TRACKS = [
    { title: "Glyph Pulse (Extended)", artist: "Nothing Sound Lab", progress: 0.44 },
    { title: "Ночной Трамвай · Mono", artist: "Кино / Synth Archive", progress: 0.68 },
    { title: "Dot Matrix Study 04", artist: "Industrial Audio", progress: 0.27 }
  ];

  const state = {
    isDark: true,
    isLaptop: true,
    activeWs: 1,
    occupiedWs: new Set([1, 2, 3, 5]),
    urgentWs: new Set([3]),
    layout: "EN",
    wifi: true,
    bt: true,
    dnd: false,
    caffeine: false,
    volume: 64,
    muted: false,
    micMuted: false,
    brightness: 78,
    battery: 82,
    mediaPlaying: true,
    trackIdx: 0,
    ccOpen: false,
    launcherOpen: false,
    launcherClipMode: false,
    launcherIndex: 0,
    sheetOpen: false,
    wallpaperOpen: false,
    wallpapers: WALLPAPER_PRESETS.slice(),
    activeWallpaperId: "glyph-rings",
    previewWallpaperId: "",
    wallpaperSelectedIdx: 0,
    lockOpen: false,
    lockPass: "",
    toasts: [
      {
        id: 1,
        app: "AyuGram",
        title: "Новое сообщение",
        body: "Сборка EndeavourOS прошла успешно — проверь шрифты и раскладку RU/EN.",
        critical: false,
        time: "23:44",
        actions: ["Ответить", "Прочитано"],
        progress: 0.72
      }
    ],
    nextToastId: 2,
    osdTimer: null
  };

  const el = id => document.getElementById(id);

  function setIcon(target, name) {
    if (target) {
      target.innerHTML = ICONS[name] || "";
    }
  }

  function hasCyrillic(str) {
    return /[\u0400-\u04FF]/.test(str || "");
  }

  function safeMath(expr) {
    const clean = (expr || "").replace(/\s+/g, "");
    if (!/^[0-9+\-*/().]+$/.test(clean) || !clean.length) return "";
    try {
      const tokens = clean.match(/\d+(?:\.\d+)?|[+\-*/()]/g);
      if (!tokens) return "";
      let pos = 0;
      const parseExpr = () => {
        let v = parseTerm();
        while (pos < tokens.length && (tokens[pos] === "+" || tokens[pos] === "-")) {
          const op = tokens[pos++];
          const r = parseTerm();
          v = op === "+" ? v + r : v - r;
        }
        return v;
      };
      const parseTerm = () => {
        let v = parseFactor();
        while (pos < tokens.length && (tokens[pos] === "*" || tokens[pos] === "/")) {
          const op = tokens[pos++];
          const r = parseFactor();
          v = op === "*" ? v * r : (r !== 0 ? v / r : NaN);
        }
        return v;
      };
      const parseFactor = () => {
        if (tokens[pos] === "(") {
          pos++;
          const v = parseExpr();
          if (tokens[pos] === ")") pos++;
          return v;
        }
        if (tokens[pos] === "-") {
          pos++;
          return -parseFactor();
        }
        return parseFloat(tokens[pos++]);
      };
      const res = parseExpr();
      if (pos !== tokens.length || !isFinite(res)) return "";
      return String(Math.round(res * 100000) / 100000);
    } catch (_) {
      return "";
    }
  }

  function renderGlyphBar(container, segments, ratio, muted) {
    if (!container) return;
    const clamped = Math.max(0, Math.min(1, ratio));
    const lit = muted ? 0 : Math.round(clamped * segments);
    let html = "";
    for (let i = 0; i < segments; i++) {
      const cls = muted && i === 0 ? "glyph-seg alert" : (i < lit ? "glyph-seg lit" : "glyph-seg");
      const attr = muted && i === 0 ? ' data-red-focal="glyph-mute"' : "";
      html += `<span class="${cls}"${attr}></span>`;
    }
    container.innerHTML = html;
  }

  function drawWallpaperPreset(ctx, w, h, presetId, isThumb) {
    const cs = getComputedStyle(document.documentElement);
    const bg = cs.getPropertyValue("--color-bg-void").trim();
    const dot = cs.getPropertyValue("--color-dot-grid").trim();
    const hairline = cs.getPropertyValue("--color-border-hairline").trim();
    const strong = cs.getPropertyValue("--color-border-strong").trim();
    const marker = cs.getPropertyValue("--color-text-secondary").trim();

    ctx.save();
    ctx.clearRect(0, 0, w, h);
    ctx.fillStyle = bg;
    ctx.fillRect(0, 0, w, h);

    const cx = w * 0.5;
    const cy = h * 0.52;
    const unit = Math.min(w, h);

    if (presetId === "dot-horizon") {
      const step = isThumb ? 7 : 18;
      for (let y = step * 0.5; y < h; y += step) {
        const ny = y / h;
        for (let x = step * 0.5; x < w; x += step) {
          const nx = x / w;
          const wave = 0.58 + Math.sin(nx * Math.PI * 2 - 0.5) * 0.08 + Math.cos(nx * Math.PI * 4) * 0.025;
          const dist = Math.abs(ny - wave);
          const below = ny >= wave;
          const r = below ? Math.max(0.7, (2.6 - dist * 5.2) * (isThumb ? 0.55 : 1.0)) : (isThumb ? 0.45 : 0.8);
          ctx.globalAlpha = below
            ? Math.max(0.14, Math.min(0.88, 0.88 - dist * 1.9))
            : (state.isDark ? 0.24 : 0.32);
          ctx.fillStyle = dist < 0.06 ? marker : (below ? strong : dot);
          ctx.beginPath();
          ctx.arc(x, y, r, 0, Math.PI * 2);
          ctx.fill();
        }
      }
      ctx.globalAlpha = 0.65;
      ctx.strokeStyle = hairline;
      ctx.lineWidth = 1;
      ctx.beginPath();
      ctx.moveTo(w * 0.08, h * 0.58);
      ctx.lineTo(w * 0.92, h * 0.58);
      ctx.stroke();
    } else if (presetId === "matrix-grid") {
      const cell = isThumb ? 18 : 64;
      ctx.strokeStyle = hairline;
      ctx.lineWidth = 1;
      ctx.globalAlpha = state.isDark ? 0.44 : 0.58;
      for (let gx = cell; gx < w; gx += cell) {
        ctx.beginPath();
        ctx.moveTo(gx, 0);
        ctx.lineTo(gx, h);
        ctx.stroke();
      }
      for (let gy = cell; gy < h; gy += cell) {
        ctx.beginPath();
        ctx.moveTo(0, gy);
        ctx.lineTo(w, gy);
        ctx.stroke();
      }
      ctx.strokeStyle = marker;
      ctx.globalAlpha = 0.72;
      const arm = isThumb ? 3 : 7;
      for (let ix = cell; ix < w; ix += cell * 2) {
        for (let iy = cell; iy < h; iy += cell * 2) {
          ctx.beginPath();
          ctx.moveTo(ix - arm, iy);
          ctx.lineTo(ix + arm, iy);
          ctx.moveTo(ix, iy - arm);
          ctx.lineTo(ix, iy + arm);
          ctx.stroke();
        }
      }
      ctx.strokeStyle = strong;
      ctx.globalAlpha = 0.75;
      ctx.strokeRect(cx - w * 0.21, cy - h * 0.21, w * 0.42, h * 0.42);
    } else if (presetId === "radial-pulse") {
      const rings = isThumb ? 7 : 11;
      const maxR = unit * 0.46;
      for (let ri = 1; ri <= rings; ri++) {
        const frac = ri / rings;
        const rr = maxR * frac;
        const dots = Math.max(12, Math.round(ri * (isThumb ? 8 : 12)));
        const rad = (ri % 3 === 0 ? 2.1 : 1.25) * (isThumb ? 0.6 : 1.0);
        ctx.fillStyle = ri % 3 === 0 ? marker : strong;
        ctx.globalAlpha = Math.max(0.18, 0.85 - frac * 0.55);
        for (let di = 0; di < dots; di++) {
          const a = (di / dots) * Math.PI * 2;
          ctx.beginPath();
          ctx.arc(cx + Math.cos(a) * rr, cy + Math.sin(a) * rr, rad, 0, Math.PI * 2);
          ctx.fill();
        }
      }
      ctx.globalAlpha = 0.7;
      ctx.beginPath();
      ctx.arc(cx, cy, isThumb ? 2.2 : 4.5, 0, Math.PI * 2);
      ctx.fillStyle = marker;
      ctx.fill();
    } else if (presetId === "diagonal-scan") {
      const step = isThumb ? 7 : 18;
      for (let dy = step * 0.5; dy < h; dy += step) {
        for (let dx = step * 0.5; dx < w; dx += step) {
          const diag = Math.abs(dx / w - dy / h);
          const inBand = diag < 0.24;
          ctx.globalAlpha = inBand ? Math.max(0.22, 0.82 - diag * 2.4) : (state.isDark ? 0.20 : 0.28);
          ctx.fillStyle = inBand ? strong : dot;
          const dr = inBand ? (isThumb ? 1.15 : 2.1) : (isThumb ? 0.55 : 0.9);
          ctx.beginPath();
          ctx.arc(dx, dy, dr, 0, Math.PI * 2);
          ctx.fill();
        }
      }
      ctx.globalAlpha = 0.72;
      ctx.strokeStyle = strong;
      ctx.lineWidth = 1;
      const offset = w * 0.14;
      ctx.beginPath();
      ctx.moveTo(offset, 0);
      ctx.lineTo(w, h - offset * (h / w));
      ctx.moveTo(0, offset * (h / w));
      ctx.lineTo(w - offset, h);
      ctx.stroke();
    } else if (presetId === "pure-oled") {
      const pad = isThumb ? 10 : 32;
      ctx.strokeStyle = hairline;
      ctx.lineWidth = 1;
      ctx.globalAlpha = 0.55;
      ctx.strokeRect(pad, pad, w - pad * 2, h - pad * 2);
      ctx.strokeStyle = marker;
      ctx.globalAlpha = 0.75;
      const cLen = isThumb ? 5 : 14;
      [
        [pad, pad, 1, 1],
        [w - pad, pad, -1, 1],
        [pad, h - pad, 1, -1],
        [w - pad, h - pad, -1, -1]
      ].forEach(([px, py, sx, sy]) => {
        ctx.beginPath();
        ctx.moveTo(px, py + sy * cLen);
        ctx.lineTo(px, py);
        ctx.lineTo(px + sx * cLen, py);
        ctx.stroke();
      });
      ctx.globalAlpha = 0.45;
      ctx.beginPath();
      ctx.arc(cx, cy, isThumb ? 1.5 : 2.5, 0, Math.PI * 2);
      ctx.fillStyle = marker;
      ctx.fill();
    } else {
      // glyph-rings (default)
      const step = isThumb ? 9 : 22;
      ctx.fillStyle = dot;
      ctx.globalAlpha = state.isDark ? 0.58 : 0.68;
      for (let y = step * 0.5; y < h; y += step) {
        for (let x = step * 0.5; x < w; x += step) {
          ctx.beginPath();
          ctx.arc(x, y, isThumb ? 0.65 : 1.0, 0, Math.PI * 2);
          ctx.fill();
        }
      }
      const radii = [unit * 0.14, unit * 0.24, unit * 0.34, unit * 0.44];
      ctx.globalAlpha = state.isDark ? 0.72 : 0.85;
      radii.forEach((r, idx) => {
        ctx.beginPath();
        ctx.strokeStyle = idx === 1 ? strong : hairline;
        ctx.lineWidth = idx === 1 ? (isThumb ? 1.0 : 1.25) : 1.0;
        ctx.setLineDash(idx === 2 ? (isThumb ? [2, 4] : [4, 8]) : []);
        ctx.arc(cx, cy, r, 0, Math.PI * 2);
        ctx.stroke();
      });
      ctx.setLineDash([]);
      ctx.globalAlpha = state.isDark ? 0.46 : 0.58;
      const arcR = unit * 0.29;
      for (let s = 0; s < 16; s++) {
        const ang = -Math.PI * 0.42 + s * 0.055;
        ctx.beginPath();
        ctx.arc(cx + Math.cos(ang) * arcR, cy + Math.sin(ang) * arcR, isThumb ? 1.1 : 1.8, 0, Math.PI * 2);
        ctx.fillStyle = strong;
        ctx.fill();
      }
      ctx.globalAlpha = 0.72;
      ctx.beginPath();
      ctx.arc(cx + radii[1], cy, isThumb ? 1.4 : 2.5, 0, Math.PI * 2);
      ctx.fillStyle = marker;
      ctx.fill();
    }

    ctx.globalAlpha = 1;
    ctx.restore();
  }

  function getEffectiveWallpaper() {
    const id = state.previewWallpaperId || state.activeWallpaperId;
    return state.wallpapers.find(w => w.id === id) || state.wallpapers[0];
  }

  function drawWallpaper() {
    const canvas = el("wallpaper-canvas");
    const img = el("wallpaper-image");
    if (!canvas) return;

    const current = getEffectiveWallpaper();
    if (current && current.kind === "image" && current.imageUrl) {
      if (img) {
        img.src = current.imageUrl;
        img.classList.remove("hidden");
      }
      return;
    }

    if (img) {
      img.classList.add("hidden");
    }
    const dpr = window.devicePixelRatio || 1;
    const w = window.innerWidth;
    const h = window.innerHeight;
    canvas.width = Math.floor(w * dpr);
    canvas.height = Math.floor(h * dpr);
    const ctx = canvas.getContext("2d");
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    drawWallpaperPreset(ctx, w, h, current ? current.id : "glyph-rings", false);
  }

  function renderWallpaperPicker() {
    const grid = el("wallpaper-grid");
    if (!grid) return;
    el("wp-count-label").textContent = `( WALLPAPER STUDIO · ${state.wallpapers.length} )`;
    el("wp-theme-btn").textContent = state.isDark ? "DARK" : "LIGHT";

    grid.innerHTML = "";
    state.wallpapers.forEach((wp, idx) => {
      const isSelected = idx === state.wallpaperSelectedIdx;
      const isActive = wp.id === state.activeWallpaperId;
      const card = document.createElement("button");
      card.type = "button";
      card.className = "wp-card" + (isSelected ? " selected" : "");
      card.setAttribute("role", "option");
      card.setAttribute("aria-selected", String(isSelected));

      const mediaHtml = wp.kind === "image"
        ? `<img class="wp-thumb-img" src="${wp.imageUrl}" alt="${wp.title}">`
        : `<canvas class="wp-thumb-canvas" width="220" height="124"></canvas>`;

      card.innerHTML = `
        <div class="wp-thumb-box">
          ${mediaHtml}
          <span class="dot-display wp-badge">${wp.indexLabel}</span>
          ${isActive ? '<span class="wp-active-badge">ACTIVE</span>' : ""}
        </div>
        <div class="wp-card-meta">
          <div class="wp-card-title">${wp.title}</div>
          <div class="wp-card-sub">${wp.subtitle}</div>
        </div>
      `;

      if (wp.kind !== "image") {
        const c = card.querySelector("canvas");
        const ctx = c.getContext("2d");
        drawWallpaperPreset(ctx, c.width, c.height, wp.id, true);
      }

      card.addEventListener("mouseenter", () => {
        if (state.wallpaperSelectedIdx !== idx) {
          state.wallpaperSelectedIdx = idx;
          state.previewWallpaperId = wp.id;
          drawWallpaper();
          grid.querySelectorAll(".wp-card").forEach((node, nIdx) => {
            node.classList.toggle("selected", nIdx === idx);
          });
        }
      });

      card.addEventListener("click", () => {
        state.wallpaperSelectedIdx = idx;
        applySelectedWallpaper();
      });

      grid.appendChild(card);
    });
  }

  function openWallpaperPicker() {
    const opening = !state.wallpaperOpen;
    state.ccOpen = false;
    state.launcherOpen = false;
    state.sheetOpen = false;
    state.wallpaperOpen = opening;
    if (opening) {
      const curIdx = state.wallpapers.findIndex(w => w.id === state.activeWallpaperId);
      state.wallpaperSelectedIdx = curIdx >= 0 ? curIdx : 0;
      state.previewWallpaperId = state.wallpapers[state.wallpaperSelectedIdx].id;
    } else {
      state.previewWallpaperId = "";
    }
    renderAll();
  }

  function closeWallpaperPicker(cancel) {
    if (cancel) {
      state.previewWallpaperId = "";
    }
    state.wallpaperOpen = false;
    renderAll();
  }

  function previewWallpaperAt(nextIdx) {
    const len = state.wallpapers.length;
    if (!len) return;
    const bounded = (nextIdx + len) % len;
    state.wallpaperSelectedIdx = bounded;
    state.previewWallpaperId = state.wallpapers[bounded].id;
    renderWallpaperPicker();
    drawWallpaper();
  }

  function applySelectedWallpaper() {
    const item = state.wallpapers[state.wallpaperSelectedIdx];
    if (item) {
      state.activeWallpaperId = item.id;
      state.previewWallpaperId = "";
      state.wallpaperOpen = false;
      showOsd("wallpaper", "WALL", 100, false, item.indexLabel);
    }
    renderAll();
  }

  function cycleWallpaperNext() {
    const curIdx = state.wallpapers.findIndex(w => w.id === state.activeWallpaperId);
    const nextItem = state.wallpapers[(curIdx + 1) % state.wallpapers.length];
    if (nextItem) {
      state.activeWallpaperId = nextItem.id;
      state.previewWallpaperId = "";
      showOsd("wallpaper", "WALL", 100, false, nextItem.indexLabel);
      renderAll();
    }
  }

  function drawBatteryRing() {
    const canvas = el("lock-bat-canvas");
    if (!canvas) return;
    const ctx = canvas.getContext("2d");
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    const cs = getComputedStyle(document.documentElement);
    const litCol = cs.getPropertyValue("--color-glyph-active").trim();
    const dimCol = cs.getPropertyValue("--color-glyph-inactive").trim();
    const cx = canvas.width / 2;
    const cy = canvas.height / 2;
    const r = 30;
    const total = 20;
    const lit = Math.round((state.battery / 100) * total);
    for (let i = 0; i < total; i++) {
      const a = -Math.PI / 2 + (i / total) * Math.PI * 2;
      ctx.beginPath();
      ctx.arc(cx + Math.cos(a) * r, cy + Math.sin(a) * r, 2.1, 0, Math.PI * 2);
      ctx.fillStyle = i < lit ? litCol : dimCol;
      ctx.fill();
    }
  }

  function updateClock() {
    const now = new Date();
    const hh = String(now.getHours()).padStart(2, "0");
    const mm = String(now.getMinutes()).padStart(2, "0");
    el("bar-clock").textContent = `${hh}:${mm}`;
    el("lock-hours").textContent = hh;
    el("lock-minutes").textContent = mm;

    const daysEn = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"];
    const monthsEn = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"];
    el("bar-date").textContent = `${daysEn[now.getDay()]} · ${String(now.getDate()).padStart(2, "0")} ${monthsEn[now.getMonth()]}`;

    const daysRu = ["Воскресенье", "Понедельник", "Вторник", "Среда", "Четверг", "Пятница", "Суббота"];
    const monthsRu = ["января", "февраля", "марта", "апреля", "мая", "июня", "июля", "августа", "сентября", "октября", "ноября", "декабря"];
    el("lock-date").textContent = `${daysRu[now.getDay()]}, ${now.getDate()} ${monthsRu[now.getMonth()]}`;
  }

  function renderWorkspaces() {
    const wrap = el("ws-capsule");
    wrap.innerHTML = "";
    for (let i = 1; i <= 9; i++) {
      const btn = document.createElement("button");
      btn.type = "button";
      const isActive = state.activeWs === i;
      const isOccupied = state.occupiedWs.has(i);
      const isUrgent = state.urgentWs.has(i) && !isActive;
      btn.className = "ws-pill" + (isActive ? " active" : "") + (isOccupied ? " occupied" : "") + (isUrgent ? " urgent" : "");
      if (isActive) {
        btn.textContent = "0" + i;
      } else {
        const dot = document.createElement("span");
        dot.className = "ws-dot";
        if (isUrgent) {
          dot.setAttribute("data-red-focal", "ws-urgent");
        }
        btn.appendChild(dot);
      }
      btn.addEventListener("click", () => {
        state.activeWs = i;
        state.occupiedWs.add(i);
        state.urgentWs.delete(i);
        renderAll();
      });
      wrap.appendChild(btn);
    }

    const winTitle = WORKSPACE_TITLES[state.activeWs] || `Workspace 0${state.activeWs}`;
    const winPill = el("active-window-pill");
    winPill.textContent = winTitle;
    winPill.classList.toggle("hidden", !winTitle);
  }

  function renderToasts() {
    const stack = el("notifications-stack");
    stack.classList.toggle("hidden", state.ccOpen || state.lockOpen);
    stack.innerHTML = "";

    const visible = state.toasts.filter(t => !state.dnd || t.critical);
    visible.forEach(t => {
      const card = document.createElement("article");
      card.className = "nothing-card toast-card" + (t.critical ? " dot-grid-bg" : "");

      const actionsHtml = (t.actions || [])
        .map(a => `<button class="pill-btn mini-pill toast-act-btn" type="button">${a}</button>`)
        .join("");

      card.innerHTML = `
        <div class="toast-head">
          ${t.critical ? '<span class="red-dot" data-red-focal="notif-critical"></span>' : ""}
          <span class="mono-micro toast-app">${t.app}</span>
          <span class="dot-display mono-micro">${t.time}</span>
          <button class="pill-btn icon-only ghost toast-close" type="button" aria-label="Dismiss"></button>
        </div>
        <div class="toast-title">${t.title}</div>
        <div class="toast-body">${t.body}</div>
        ${actionsHtml ? `<div class="toast-actions">${actionsHtml}</div>` : ""}
        ${!t.critical ? '<div class="glyph-bar slim toast-timer"></div>' : ""}
      `;

      setIcon(card.querySelector(".toast-close"), "close");
      if (!t.critical) {
        renderGlyphBar(card.querySelector(".toast-timer"), 18, t.progress || 0.7, false);
      }

      const dismiss = () => {
        state.toasts = state.toasts.filter(x => x.id !== t.id);
        renderAll();
      };
      card.querySelector(".toast-close").addEventListener("click", dismiss);
      card.querySelectorAll(".toast-act-btn").forEach(b => b.addEventListener("click", dismiss));
      stack.appendChild(card);
    });
  }

  function renderLauncherResults() {
    const input = el("launcher-input");
    const q = (input.value || "").trim();
    const qLow = q.toLowerCase();
    const out = [];

    el("launcher-prompt").textContent = state.launcherClipMode ? "CLIP >" : ">";
    el("launcher-layout").textContent = state.layout;
    input.placeholder = state.launcherClipMode
      ? "Поиск в буфере обмена..."
      : "Поиск приложений, =калькулятор, >команда...";

    if (state.launcherClipMode) {
      CLIPBOARD.filter(c => !qLow || c.toLowerCase().includes(qLow)).forEach(c => {
        out.push({ title: c, sub: "Clipboard entry · Enter to copy", kind: "CLIP" });
      });
    } else {
      if (q.startsWith("=") && q.length > 1) {
        const ans = safeMath(q.slice(1));
        if (ans) {
          out.push({ title: ans, sub: `Calculator · ${q.slice(1).trim()}`, kind: "MATH" });
        }
      }
      if (q.startsWith(">") && q.length > 1) {
        out.push({ title: q.slice(1).trim(), sub: "Run command in background", kind: "CMD" });
      }
      APPS.filter(a => !qLow || (a.name + " " + a.sub).toLowerCase().includes(qLow)).forEach(a => {
        out.push({ title: a.name, sub: a.sub, kind: a.kind });
      });
    }

    if (state.launcherIndex >= out.length) state.launcherIndex = 0;
    const list = el("launcher-results");
    list.innerHTML = "";
    out.slice(0, 7).forEach((item, idx) => {
      const btn = document.createElement("button");
      btn.type = "button";
      btn.className = "launcher-row" + (idx === state.launcherIndex ? " selected" : "");
      btn.innerHTML = `
        <span class="dot-display launcher-row-idx">0${idx + 1}</span>
        <span class="launcher-row-meta">
          <div class="launcher-row-title">${item.title}</div>
          <div class="launcher-row-sub">${item.sub}</div>
        </span>
        <span class="mono-micro launcher-row-kind">${item.kind}</span>
      `;
      btn.addEventListener("mouseenter", () => {
        state.launcherIndex = idx;
        renderLauncherResults();
      });
      btn.addEventListener("click", () => {
        state.launcherOpen = false;
        showOsd("layout", item.kind, 100, false, hasCyrillic(item.title) ? "OK" : item.title.slice(0, 8).toUpperCase());
        renderAll();
      });
      list.appendChild(btn);
    });

    if (out.length === 0) {
      list.innerHTML = '<div class="mono-micro" style="padding:18px;text-align:center;">Ничего не найдено · No matches</div>';
    }
    el("launcher-count").textContent = `${out.length} ITEMS`;
  }

  function renderCheatSheet() {
    const body = el("cheatsheet-body");
    body.innerHTML = KEYBIND_SECTIONS.map(sec => `
      <div class="nothing-card elevated sheet-section">
        <div class="mono-micro">${sec.title}</div>
        <div class="sheet-grid">
          ${sec.items.map(([k, d]) => `
            <div class="sheet-item">
              <span class="sheet-key">${k}</span>
              <span class="sheet-desc">${d}</span>
            </div>
          `).join("")}
        </div>
      </div>
    `).join("");
  }

  function showOsd(kind, label, value, muted, text) {
    const pill = el("osd-pill");
    const icon = el("osd-icon");
    const glyph = el("osd-glyph");
    const valEl = el("osd-value");
    const redDot = el("osd-red-dot");

    el("osd-label").textContent = label;
    valEl.textContent = text;
    valEl.classList.toggle("muted", Boolean(muted));
    redDot.classList.toggle("hidden", !muted);

    if (kind === "layout") {
      icon.classList.add("hidden");
      glyph.classList.add("hidden");
    } else if (kind === "wallpaper") {
      icon.classList.remove("hidden");
      setIcon(icon, "wallpaper");
      glyph.classList.add("hidden");
    } else if (kind === "mic") {
      icon.classList.remove("hidden");
      setIcon(icon, muted ? "mic-mute" : "mic");
      glyph.classList.add("hidden");
    } else {
      icon.classList.remove("hidden");
      setIcon(icon, kind === "brightness" ? "brightness" : (muted ? "volume-mute" : "volume"));
      glyph.classList.remove("hidden");
      renderGlyphBar(glyph, 12, value / 100, muted);
    }

    pill.classList.remove("hidden");
    clearTimeout(state.osdTimer);
    state.osdTimer = setTimeout(() => {
      pill.classList.add("hidden");
      updateRedBudget();
    }, 1800);
    updateRedBudget();
  }

  function updateRedBudget() {
    const nodes = Array.from(document.querySelectorAll("[data-red-focal]"));
    let visibleCount = 0;
    nodes.forEach(n => {
      if (n.offsetParent !== null) {
        visibleCount += 1;
      }
    });
    const pill = el("red-budget-pill");
    if (pill) {
      pill.textContent = `RED · ${visibleCount}/3`;
      pill.classList.toggle("warn", visibleCount > 3);
    }
  }

  function renderAll() {
    document.documentElement.setAttribute("data-theme", state.isDark ? "dark" : "light");

    renderWorkspaces();

    // Media
    const track = TRACKS[state.trackIdx];
    el("bar-media-title").textContent = track.title;
    el("bar-media-dot").classList.toggle("playing", state.mediaPlaying);
    el("cc-media-state").textContent = state.mediaPlaying ? "NOW PLAYING" : "MEDIA PAUSED";
    el("cc-media-title").textContent = track.title;
    el("cc-media-artist").textContent = track.artist;
    setIcon(el("cc-play-btn"), state.mediaPlaying ? "pause" : "play");
    el("cc-play-btn").classList.toggle("active", state.mediaPlaying);
    renderGlyphBar(el("cc-media-glyph"), 18, track.progress, false);

    // Top bar right status
    el("bar-layout-btn").textContent = state.layout;
    el("lock-layout").textContent = state.layout;
    el("bar-wifi-icon").style.opacity = state.wifi ? "1" : "0.38";
    el("bar-bt-icon").style.opacity = state.bt ? "1" : "0.38";
    setIcon(el("bar-vol-icon"), state.muted ? "volume-mute" : "volume");
    el("bar-vol-val").textContent = state.muted ? "00" : String(state.volume);
    el("bar-audio-red-dot").classList.toggle("hidden", !(state.muted || state.micMuted));
    el("bar-bat-wrap").classList.toggle("hidden", !state.isLaptop);
    el("bar-bat-val").textContent = `${state.battery}%`;

    const hasCrit = state.toasts.some(t => t.critical);
    const critVisibleAsToast = !state.ccOpen && !state.lockOpen && hasCrit;
    el("bar-cc-btn").classList.toggle("active", state.ccOpen);
    el("bar-cc-red-dot").classList.toggle("hidden", !(state.dnd || (hasCrit && !critVisibleAsToast)));

    // Hardware mode spec
    el("spec-hw-val").textContent = state.isLaptop ? "LAPTOP" : "DESKTOP PC";
    el("spec-hw-sub").textContent = state.isLaptop
      ? "Battery + Backlight active"
      : "Battery & Backlight auto-hidden";

    // Control Center
    el("control-center").classList.toggle("hidden", !state.ccOpen);
    el("cc-caffeine-btn").classList.toggle("active", state.caffeine);

    el("cc-wifi-tile").classList.toggle("active", state.wifi);
    el("cc-wifi-sub").textContent = state.wifi ? "NOTHING-5G" : "Wi-Fi Off";

    el("cc-bt-tile").classList.toggle("active", state.bt);
    el("cc-bt-sub").textContent = state.bt ? "Ear (a)" : "Off";

    el("cc-dnd-tile").classList.toggle("active", state.dnd);
    el("cc-dnd-sub").textContent = state.dnd ? "Тихий режим" : "Уведомления";
    setIcon(el("cc-dnd-tile").querySelector(".tile-icon"), state.dnd ? "bell-off" : "bell");
    el("cc-dnd-red-dot").classList.toggle("hidden", !state.dnd);

    el("cc-theme-tile").classList.toggle("active", !state.isDark);
    el("cc-theme-title").textContent = state.isDark ? "OLED Dark" : "Crisp Light";
    el("cc-theme-sub").textContent = state.isDark ? "Ночная тема" : "Светлая тема";
    setIcon(el("cc-theme-tile").querySelector(".tile-icon"), state.isDark ? "moon" : "sun");

    setIcon(el("cc-vol-icon"), state.muted ? "volume-mute" : "volume");
    el("cc-vol-pct").textContent = state.muted ? "MUTE" : `${state.volume}%`;
    el("cc-vol-pct").classList.toggle("muted", state.muted);
    renderGlyphBar(el("cc-vol-glyph"), 16, state.volume / 100, state.muted);

    el("cc-bright-block").classList.toggle("hidden", !state.isLaptop);
    el("cc-bright-pct").textContent = `${state.brightness}%`;
    renderGlyphBar(el("cc-bright-glyph"), 16, state.brightness / 100, false);

    // Overlays
    el("launcher-backdrop").classList.toggle("hidden", !state.launcherOpen);
    if (state.launcherOpen) {
      renderLauncherResults();
    }
    el("cheatsheet-backdrop").classList.toggle("hidden", !state.sheetOpen);
    el("wallpaper-backdrop").classList.toggle("hidden", !state.wallpaperOpen);
    if (state.wallpaperOpen) {
      renderWallpaperPicker();
    }
    el("lockscreen").classList.toggle("hidden", !state.lockOpen);
    el("lock-bat-ring-wrap").classList.toggle("hidden", !state.isLaptop);
    el("lock-bat-pct").textContent = `${state.battery}%`;

    renderLockDots();
    renderToasts();
    drawWallpaper();
    if (state.lockOpen && state.isLaptop) {
      drawBatteryRing();
    }
    updateRedBudget();
  }

  function renderLockDots() {
    const dots = el("lock-dots");
    const placeholder = el("lock-placeholder");
    const count = Math.min(14, state.lockPass.length);
    dots.innerHTML = "";
    for (let i = 0; i < count; i++) {
      const d = document.createElement("span");
      d.className = "lock-dot";
      dots.appendChild(d);
    }
    placeholder.classList.toggle("hidden", count > 0);
  }

  function bindGlyphSlider(containerId, onChange) {
    const bar = el(containerId);
    let dragging = false;
    const apply = clientX => {
      const rect = bar.getBoundingClientRect();
      if (rect.width <= 0) return;
      const ratio = Math.max(0, Math.min(1, (clientX - rect.left) / rect.width));
      onChange(Math.round(ratio * 100));
    };
    bar.addEventListener("pointerdown", e => {
      dragging = true;
      bar.setPointerCapture(e.pointerId);
      apply(e.clientX);
    });
    bar.addEventListener("pointermove", e => {
      if (dragging) apply(e.clientX);
    });
    bar.addEventListener("pointerup", () => { dragging = false; });
  }

  function initIcons() {
    setIcon(el("bar-wifi-icon"), "wifi");
    setIcon(el("bar-bt-icon"), "bluetooth");
    setIcon(el("bar-bat-icon"), "battery");
    setIcon(el("bar-cc-icon"), "sliders");
    setIcon(el("cc-close-btn"), "close");
    setIcon(el("sheet-close-btn"), "close");
    setIcon(el("wp-close-btn"), "close");
    setIcon(el("wp-head-icon"), "wallpaper");
    setIcon(el("cc-bright-icon"), "brightness");
    setIcon(el("cc-prev-btn"), "prev");
    setIcon(el("cc-next-btn"), "next");
    setIcon(el("cc-power-btn"), "power");
    document.querySelectorAll("[data-icon]").forEach(node => {
      setIcon(node, node.getAttribute("data-icon"));
    });
  }

  function wireEvents() {
    el("bar-media-btn").addEventListener("click", () => {
      state.mediaPlaying = !state.mediaPlaying;
      renderAll();
    });

    const switchLayout = () => {
      state.layout = state.layout === "EN" ? "RU" : "EN";
      showOsd("layout", "KEYMAP", 100, false, state.layout);
      renderAll();
    };
    el("bar-layout-btn").addEventListener("click", switchLayout);

    el("bar-audio-btn").addEventListener("click", () => {
      state.muted = !state.muted;
      showOsd("volume", state.muted ? "MUTE" : "VOL", state.volume, state.muted, state.muted ? "MUTED" : `${state.volume}%`);
      renderAll();
    });

    el("bar-audio-btn").addEventListener("wheel", e => {
      e.preventDefault();
      state.muted = false;
      state.volume = Math.max(0, Math.min(100, state.volume + (e.deltaY < 0 ? 5 : -5)));
      showOsd("volume", "VOL", state.volume, false, `${state.volume}%`);
      renderAll();
    });

    el("bar-cc-btn").addEventListener("click", () => {
      state.ccOpen = !state.ccOpen;
      state.launcherOpen = false;
      state.sheetOpen = false;
      renderAll();
    });

    el("cc-close-btn").addEventListener("click", () => { state.ccOpen = false; renderAll(); });
    el("cc-caffeine-btn").addEventListener("click", () => { state.caffeine = !state.caffeine; renderAll(); });
    el("cc-wifi-tile").addEventListener("click", () => { state.wifi = !state.wifi; renderAll(); });
    el("cc-bt-tile").addEventListener("click", () => { state.bt = !state.bt; renderAll(); });
    el("cc-dnd-tile").addEventListener("click", () => { state.dnd = !state.dnd; renderAll(); });
    el("cc-theme-tile").addEventListener("click", () => { state.isDark = !state.isDark; renderAll(); });

    bindGlyphSlider("cc-vol-glyph", pct => {
      state.volume = pct;
      state.muted = pct === 0;
      showOsd("volume", state.muted ? "MUTE" : "VOL", pct, state.muted, state.muted ? "MUTED" : `${pct}%`);
      renderAll();
    });

    bindGlyphSlider("cc-bright-glyph", pct => {
      state.brightness = Math.max(5, pct);
      showOsd("brightness", "BRIGHT", state.brightness, false, `${state.brightness}%`);
      renderAll();
    });

    el("cc-play-btn").addEventListener("click", () => { state.mediaPlaying = !state.mediaPlaying; renderAll(); });
    el("cc-prev-btn").addEventListener("click", () => {
      state.trackIdx = (state.trackIdx - 1 + TRACKS.length) % TRACKS.length;
      renderAll();
    });
    el("cc-next-btn").addEventListener("click", () => {
      state.trackIdx = (state.trackIdx + 1) % TRACKS.length;
      renderAll();
    });

    el("cc-wall-btn").addEventListener("click", () => { openWallpaperPicker(); });
    el("cc-shot-btn").addEventListener("click", () => {
      state.ccOpen = false;
      pushToast("Screenshot", "Снимок сохранён", "Скопирован в буфер обмена и открыт в Satty.", false);
    });
    el("cc-lock-btn").addEventListener("click", () => { openLock(); });
    el("cc-power-btn").addEventListener("click", () => {
      state.ccOpen = false;
      pushToast("Power Manager", "Подтверждение выключения", "В реальном EndeavourOS вызывает systemctl poweroff.", true);
    });

    // Launcher events
    el("launcher-backdrop").addEventListener("click", e => {
      if (e.target === el("launcher-backdrop")) {
        state.launcherOpen = false;
        renderAll();
      }
    });
    el("launcher-input").addEventListener("input", () => {
      state.launcherIndex = 0;
      renderLauncherResults();
    });
    el("launcher-input").addEventListener("keydown", e => {
      if (e.key === "Escape") {
        state.launcherOpen = false;
        renderAll();
      } else if (e.key === "Tab") {
        e.preventDefault();
        state.launcherClipMode = !state.launcherClipMode;
        state.launcherIndex = 0;
        renderLauncherResults();
      } else if (e.key === "ArrowDown") {
        e.preventDefault();
        state.launcherIndex += 1;
        renderLauncherResults();
      } else if (e.key === "ArrowUp") {
        e.preventDefault();
        state.launcherIndex = Math.max(0, state.launcherIndex - 1);
        renderLauncherResults();
      } else if (e.key === "Enter") {
        const selected = el("launcher-results").querySelector(".launcher-row.selected");
        if (selected) selected.click();
      }
    });

    // Cheat sheet
    el("sheet-close-btn").addEventListener("click", () => { state.sheetOpen = false; renderAll(); });
    el("cheatsheet-backdrop").addEventListener("click", e => {
      if (e.target === el("cheatsheet-backdrop")) {
        state.sheetOpen = false;
        renderAll();
      }
    });

    // Wallpaper Studio events
    el("wp-close-btn").addEventListener("click", () => closeWallpaperPicker(true));
    el("wp-cancel-btn").addEventListener("click", () => closeWallpaperPicker(true));
    el("wp-apply-btn").addEventListener("click", () => applySelectedWallpaper());
    el("wp-theme-btn").addEventListener("click", () => { state.isDark = !state.isDark; renderAll(); });
    el("wallpaper-backdrop").addEventListener("click", e => {
      if (e.target === el("wallpaper-backdrop")) {
        closeWallpaperPicker(true);
      }
    });
    el("wp-file-input").addEventListener("change", e => {
      const file = e.target.files && e.target.files[0];
      if (!file) return;
      const reader = new FileReader();
      reader.onload = ev => {
        const nextNum = state.wallpapers.length + 1;
        const idxLabel = nextNum < 10 ? `0${nextNum}` : String(nextNum);
        const title = file.name.replace(/\.[^.]+$/, "");
        const customWp = {
          id: `custom-${Date.now()}`,
          indexLabel: idxLabel,
          title,
          subtitle: "Локальное фото",
          kind: "image",
          imageUrl: String(ev.target.result || "")
        };
        state.wallpapers.push(customWp);
        state.wallpaperSelectedIdx = state.wallpapers.length - 1;
        state.previewWallpaperId = customWp.id;
        renderWallpaperPicker();
        drawWallpaper();
      };
      reader.readAsDataURL(file);
      e.target.value = "";
    });

    // Lockscreen
    el("lock-input").addEventListener("input", e => {
      state.lockPass = e.target.value;
      el("lock-pass-capsule").classList.remove("error");
      el("lock-status").textContent = "";
      el("lock-status").classList.remove("error");
      renderLockDots();
    });
    el("lock-form").addEventListener("submit", e => {
      e.preventDefault();
      state.lockOpen = false;
      state.lockPass = "";
      el("lock-input").value = "";
      renderAll();
    });
    el("lock-fail-btn").addEventListener("click", () => {
      state.lockPass = "";
      el("lock-input").value = "";
      el("lock-pass-capsule").classList.add("error");
      el("lock-status").textContent = "AUTH FAILED · TRY AGAIN";
      el("lock-status").classList.add("error");
      renderLockDots();
      el("lock-input").focus();
    });

    // Dry-run dock actions
    document.querySelectorAll(".dock-btn").forEach(btn => {
      btn.addEventListener("click", () => {
        const act = btn.getAttribute("data-act");
        if (act === "cc") {
          state.ccOpen = !state.ccOpen;
          state.launcherOpen = false;
          state.sheetOpen = false;
          renderAll();
        } else if (act === "launcher") {
          openLauncher(false);
        } else if (act === "wallpaper") {
          openWallpaperPicker();
        } else if (act === "toast-ru") {
          state.ccOpen = false;
          pushToast(
            "AyuGram",
            "Кириллический стресс-тест",
            "Шрифт Inter и JetBrains Mono рендерят «ёжик, щука, съёмка» без tofu-квадратов.",
            false
          );
        } else if (act === "toast-crit") {
          state.ccOpen = false;
          pushToast(
            "System Monitor",
            "Низкий заряд батареи (14%)",
            "Подключите зарядное устройство USB-C или включите Power Saver.",
            true
          );
        } else if (act === "osd-mic") {
          state.micMuted = !state.micMuted;
          showOsd("mic", "MIC", state.micMuted ? 0 : 100, state.micMuted, state.micMuted ? "MIC OFF" : "MIC LIVE");
          renderAll();
        } else if (act === "layout") {
          switchLayout();
        } else if (act === "lock") {
          openLock();
        } else if (act === "sheet") {
          state.sheetOpen = !state.sheetOpen;
          state.ccOpen = false;
          state.launcherOpen = false;
          renderAll();
        } else if (act === "theme") {
          state.isDark = !state.isDark;
          renderAll();
        } else if (act === "hw") {
          state.isLaptop = !state.isLaptop;
          renderAll();
        }
      });
    });

    // Global preview keyboard shortcuts
    window.addEventListener("keydown", e => {
      if (state.wallpaperOpen) {
        if (e.key === "Escape") {
          e.preventDefault();
          closeWallpaperPicker(true);
          return;
        }
        if (e.key === "Enter") {
          e.preventDefault();
          applySelectedWallpaper();
          return;
        }
        if (e.key === "ArrowRight" || e.key === "l" || e.key === "L") {
          e.preventDefault();
          previewWallpaperAt(state.wallpaperSelectedIdx + 1);
          return;
        }
        if (e.key === "ArrowLeft" || e.key === "h" || e.key === "H") {
          e.preventDefault();
          previewWallpaperAt(state.wallpaperSelectedIdx - 1);
          return;
        }
        if (e.key === "ArrowDown" || e.key === "j" || e.key === "J") {
          e.preventDefault();
          previewWallpaperAt(state.wallpaperSelectedIdx + 3);
          return;
        }
        if (e.key === "ArrowUp" || e.key === "k" || e.key === "K") {
          e.preventDefault();
          previewWallpaperAt(state.wallpaperSelectedIdx - 3);
          return;
        }
        if (e.key >= "1" && e.key <= "9") {
          const num = parseInt(e.key, 10) - 1;
          if (num < state.wallpapers.length) {
            e.preventDefault();
            previewWallpaperAt(num);
            return;
          }
        }
      }

      if (e.key === "Escape") {
        if (state.launcherOpen || state.ccOpen || state.sheetOpen) {
          state.launcherOpen = false;
          state.ccOpen = false;
          state.sheetOpen = false;
          renderAll();
        }
      } else if (e.altKey && e.shiftKey && e.code === "KeyW") {
        e.preventDefault();
        cycleWallpaperNext();
      } else if (e.altKey && e.code === "KeyW") {
        e.preventDefault();
        openWallpaperPicker();
      } else if (e.altKey && e.code === "Space") {
        e.preventDefault();
        openLauncher(false);
      } else if (e.altKey && e.code === "KeyC") {
        e.preventDefault();
        state.ccOpen = !state.ccOpen;
        state.launcherOpen = false;
        state.sheetOpen = false;
        state.wallpaperOpen = false;
        renderAll();
      } else if (e.altKey && e.code === "KeyL") {
        e.preventDefault();
        openLock();
      } else if (e.altKey && e.code === "Slash") {
        e.preventDefault();
        state.sheetOpen = !state.sheetOpen;
        state.ccOpen = false;
        state.launcherOpen = false;
        state.wallpaperOpen = false;
        renderAll();
      }
    });

    window.addEventListener("resize", drawWallpaper);
  }

  function pushToast(app, title, body, critical) {
    const now = new Date();
    const time = `${String(now.getHours()).padStart(2, "0")}:${String(now.getMinutes()).padStart(2, "0")}`;
    state.toasts.unshift({
      id: state.nextToastId++,
      app,
      title,
      body,
      critical,
      time,
      actions: critical ? ["Power Saver"] : ["Открыть", "Скрыть"],
      progress: 0.85
    });
    state.toasts = state.toasts.slice(0, 3);
    renderAll();
  }

  function openLauncher(clipMode) {
    state.launcherOpen = !state.launcherOpen || state.launcherClipMode !== clipMode;
    state.launcherClipMode = clipMode;
    state.ccOpen = false;
    state.sheetOpen = false;
    state.wallpaperOpen = false;
    state.previewWallpaperId = "";
    state.launcherIndex = 0;
    renderAll();
    if (state.launcherOpen) {
      el("launcher-input").value = "";
      renderLauncherResults();
      setTimeout(() => el("launcher-input").focus(), 20);
    }
  }

  function openLock() {
    state.ccOpen = false;
    state.launcherOpen = false;
    state.sheetOpen = false;
    state.wallpaperOpen = false;
    state.previewWallpaperId = "";
    state.lockOpen = true;
    state.lockPass = "";
    el("lock-input").value = "";
    el("lock-pass-capsule").classList.remove("error");
    el("lock-status").textContent = "";
    renderAll();
    setTimeout(() => el("lock-input").focus(), 20);
  }

  function applyInitialSceneFromUrl() {
    const params = new URLSearchParams(window.location.search);
    const scene = (params.get("scene") || "").toLowerCase();
    const clean = params.get("clean") === "1";
    if (clean) {
      const dock = document.querySelector(".dryrun-dock");
      if (dock) dock.classList.add("hidden");
    }
    if (scene === "dark-cc" || scene === "control") {
      state.isDark = true;
      state.ccOpen = true;
    } else if (scene === "wallpaper") {
      state.isDark = true;
      state.activeWallpaperId = "dot-horizon";
      state.previewWallpaperId = "dot-horizon";
      state.wallpaperSelectedIdx = 1;
      state.wallpaperOpen = true;
    } else if (scene === "light-launcher" || scene === "light") {
      state.isDark = false;
      state.launcherOpen = true;
      state.launcherIndex = 3;
    } else if (scene === "lock") {
      state.isDark = true;
      state.lockOpen = true;
      state.lockPass = "nothing";
    }
  }

  initIcons();
  renderCheatSheet();
  updateClock();
  setInterval(updateClock, 15000);
  wireEvents();
  applyInitialSceneFromUrl();
  renderAll();
})();
