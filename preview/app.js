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
    power: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"><path d="M5 3.8a5 5 0 1 0 6 0M8 2.2v5"/></svg>'
  };

  const APPS = [
    { name: "Kitty Terminal", sub: "Терминал · JetBrains Mono (RU/EN)", kind: "APP" },
    { name: "Firefox", sub: "Браузер · Wayland native", kind: "APP" },
    { name: "Thunar", sub: "Файловый менеджер · GTK3", kind: "APP" },
    { name: "Настройки системы", sub: "Qt6 / GTK · Конфигурация темы и шрифтов", kind: "APP" },
    { name: "Telegram", sub: "Мессенджер · Сообщения и каналы", kind: "APP" },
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
    2: "Firefox — wiki.hypr.land",
    3: "Telegram — Новое сообщение",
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
        ["SUPER + SPACE", "App Launcher / Калькулятор"],
        ["SUPER + N", "Control Center"],
        ["SUPER + V", "История буфера (cliphist)"],
        ["SUPER + /", "Эта справка клавиш"],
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
    lockOpen: false,
    lockPass: "",
    toasts: [
      {
        id: 1,
        app: "Telegram",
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

  function drawWallpaper() {
    const canvas = el("wallpaper-canvas");
    if (!canvas) return;
    const dpr = window.devicePixelRatio || 1;
    const w = window.innerWidth;
    const h = window.innerHeight;
    canvas.width = Math.floor(w * dpr);
    canvas.height = Math.floor(h * dpr);
    const ctx = canvas.getContext("2d");
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);

    const cs = getComputedStyle(document.documentElement);
    const bg = cs.getPropertyValue("--color-bg-void").trim();
    const dot = cs.getPropertyValue("--color-dot-grid").trim();
    const hairline = cs.getPropertyValue("--color-border-hairline").trim();
    const strong = cs.getPropertyValue("--color-border-strong").trim();
    const marker = cs.getPropertyValue("--color-text-secondary").trim();

    ctx.fillStyle = bg;
    ctx.fillRect(0, 0, w, h);

    ctx.fillStyle = dot;
    ctx.globalAlpha = state.isDark ? 0.58 : 0.68;
    for (let y = 11; y < h; y += 22) {
      for (let x = 11; x < w; x += 22) {
        ctx.beginPath();
        ctx.arc(x, y, 1.0, 0, Math.PI * 2);
        ctx.fill();
      }
    }

    const cx = w * 0.5;
    const cy = h * 0.52;
    const unit = Math.min(w, h);
    const radii = [unit * 0.14, unit * 0.24, unit * 0.34, unit * 0.44];
    ctx.globalAlpha = state.isDark ? 0.72 : 0.85;
    radii.forEach((r, idx) => {
      ctx.beginPath();
      ctx.strokeStyle = idx === 1 ? strong : hairline;
      ctx.lineWidth = idx === 1 ? 1.25 : 1.0;
      ctx.setLineDash(idx === 2 ? [4, 8] : []);
      ctx.arc(cx, cy, r, 0, Math.PI * 2);
      ctx.stroke();
    });
    ctx.setLineDash([]);

    ctx.globalAlpha = state.isDark ? 0.44 : 0.56;
    const arcR = unit * 0.29;
    for (let s = 0; s < 16; s++) {
      const ang = -Math.PI * 0.42 + s * 0.055;
      ctx.beginPath();
      ctx.arc(cx + Math.cos(ang) * arcR, cy + Math.sin(ang) * arcR, 1.8, 0, Math.PI * 2);
      ctx.fillStyle = strong;
      ctx.fill();
    }

    // Pure monochrome calibration dot (reserves Nothing Red strictly for live alerts)
    ctx.globalAlpha = 0.7;
    ctx.beginPath();
    ctx.arc(cx + radii[1], cy, 2.5, 0, Math.PI * 2);
    ctx.fillStyle = marker;
    ctx.fill();
    ctx.globalAlpha = 1;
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
        } else if (act === "toast-ru") {
          state.ccOpen = false;
          pushToast(
            "Telegram",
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
      if (e.key === "Escape") {
        if (state.launcherOpen || state.ccOpen || state.sheetOpen) {
          state.launcherOpen = false;
          state.ccOpen = false;
          state.sheetOpen = false;
          renderAll();
        }
      } else if (e.altKey && e.code === "Space") {
        e.preventDefault();
        openLauncher(false);
      } else if (e.altKey && e.code === "KeyC") {
        e.preventDefault();
        state.ccOpen = !state.ccOpen;
        state.launcherOpen = false;
        state.sheetOpen = false;
        renderAll();
      } else if (e.altKey && e.code === "KeyL") {
        e.preventDefault();
        openLock();
      } else if (e.altKey && e.code === "Slash") {
        e.preventDefault();
        state.sheetOpen = !state.sheetOpen;
        state.ccOpen = false;
        state.launcherOpen = false;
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
    state.lockOpen = true;
    state.lockPass = "";
    el("lock-input").value = "";
    el("lock-pass-capsule").classList.remove("error");
    el("lock-status").textContent = "";
    renderAll();
    setTimeout(() => el("lock-input").focus(), 20);
  }

  initIcons();
  renderCheatSheet();
  updateClock();
  setInterval(updateClock, 15000);
  wireEvents();
  renderAll();
})();
