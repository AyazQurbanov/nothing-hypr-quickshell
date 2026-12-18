pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: wall

  readonly property string homeDir: Quickshell.env("HOME") || ""
  readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (homeDir + "/.local/state")) + "/nothing"
  readonly property string stateFilePath: stateDir + "/wallpaper.json"
  readonly property string userWallpaperDir: (Quickshell.env("XDG_PICTURES_DIR") || (homeDir + "/Pictures")) + "/Wallpapers"

  readonly property var builtinPresets: [
    {
      id: "glyph-rings",
      indexLabel: "01",
      title: "Glyph Rings",
      subtitle: "Концентрические кольца",
      kind: "procedural",
      imagePath: ""
    },
    {
      id: "dot-horizon",
      indexLabel: "02",
      title: "Dot Horizon",
      subtitle: "Точечная волна",
      kind: "procedural",
      imagePath: ""
    },
    {
      id: "matrix-grid",
      indexLabel: "03",
      title: "Matrix Grid",
      subtitle: "Инженерная сетка",
      kind: "procedural",
      imagePath: ""
    },
    {
      id: "radial-pulse",
      indexLabel: "04",
      title: "Radial Pulse",
      subtitle: "Акустический импульс",
      kind: "procedural",
      imagePath: ""
    },
    {
      id: "diagonal-scan",
      indexLabel: "05",
      title: "Diagonal Scan",
      subtitle: "Диагональный растр",
      kind: "procedural",
      imagePath: ""
    },
    {
      id: "pure-oled",
      indexLabel: "06",
      title: "Pure OLED",
      subtitle: "Чистый минимализм",
      kind: "procedural",
      imagePath: ""
    }
  ]

  property var customWallpapers: []

  readonly property var allItems: builtinPresets.concat(customWallpapers)

  property string activeId: "glyph-rings"
  property string activeKind: "procedural"
  property string activeImagePath: ""

  // Live hover/keyboard preview inside WallpaperPicker (reverted on Esc)
  property string previewId: ""
  property string previewKind: ""
  property string previewImagePath: ""

  readonly property bool isPreviewing: previewId.length > 0
  readonly property string effectiveId: isPreviewing ? previewId : activeId
  readonly property string effectiveKind: isPreviewing ? previewKind : activeKind
  readonly property string effectiveImagePath: isPreviewing ? previewImagePath : activeImagePath

  readonly property var activeItem: {
    for (let i = 0; i < allItems.length; i++) {
      if (allItems[i].id === activeId) {
        return allItems[i];
      }
    }
    return builtinPresets[0];
  }

  function startPreview(item): void {
    if (!item) {
      return;
    }
    previewId = item.id || "";
    previewKind = item.kind || "procedural";
    previewImagePath = item.imagePath || "";
  }

  function clearPreview(): void {
    previewId = "";
    previewKind = "";
    previewImagePath = "";
  }

  function applyItem(item): void {
    if (!item) {
      return;
    }
    activeId = item.id || "glyph-rings";
    activeKind = item.kind || "procedural";
    activeImagePath = item.imagePath || "";
    clearPreview();
    saveState();
    SystemState.showWallpaperOsd(item.indexLabel || "01", item.title || "Wallpaper");
  }

  function applyById(targetId: string): void {
    for (let i = 0; i < allItems.length; i++) {
      if (allItems[i].id === targetId) {
        applyItem(allItems[i]);
        return;
      }
    }
  }

  function cycleNext(): void {
    if (allItems.length === 0) {
      return;
    }
    let idx = 0;
    for (let i = 0; i < allItems.length; i++) {
      if (allItems[i].id === activeId) {
        idx = i;
        break;
      }
    }
    const nextItem = allItems[(idx + 1) % allItems.length];
    applyItem(nextItem);
  }

  function scanCustomWallpapers(): void {
    if (Config.mockMode || homeDir.length === 0) {
      return;
    }
    if (!scanProc.running) {
      scanProc.running = true;
    }
  }

  function saveState(): void {
    if (Config.mockMode || homeDir.length === 0) {
      return;
    }
    const payload = JSON.stringify({
      id: activeId,
      kind: activeKind,
      imagePath: activeImagePath
    });
    saveProc.command = [
      "python3",
      "-c",
      "import pathlib, sys; p = pathlib.Path(sys.argv[1]); p.parent.mkdir(parents=True, exist_ok=True); p.write_text(sys.argv[2] + '\\n', encoding='utf-8')",
      stateFilePath,
      payload
    ];
    saveProc.running = true;
  }

  function applySavedJson(rawText: string): void {
    if (!rawText || rawText.trim().length === 0) {
      return;
    }
    try {
      const parsed = JSON.parse(rawText);
      if (parsed && parsed.id) {
        activeId = String(parsed.id);
        activeKind = parsed.kind === "image" ? "image" : "procedural";
        activeImagePath = parsed.imagePath ? String(parsed.imagePath) : "";
      }
    } catch (err) {
      // Keep default procedural wallpaper if state file is missing or malformed
    }
  }

  FileView {
    id: stateFile
    path: wall.stateFilePath
    onLoaded: wall.applySavedJson(text())
  }

  Process {
    id: scanProc
    command: [
      "find",
      wall.userWallpaperDir,
      "-maxdepth",
      "2",
      "-type",
      "f",
      "(",
      "-iname",
      "*.png",
      "-o",
      "-iname",
      "*.jpg",
      "-o",
      "-iname",
      "*.jpeg",
      "-o",
      "-iname",
      "*.webp",
      ")"
    ]
    running: !Config.mockMode && wall.homeDir.length > 0
    stdout: StdioCollector {
      onStreamFinished: {
        const lines = (this.text || "")
          .split("\n")
          .map(l => l.trim())
          .filter(l => l.length > 0)
          .sort();
        const found = [];
        const baseIdx = wall.builtinPresets.length;
        for (let i = 0; i < lines.length && i < 24; i++) {
          const full = lines[i];
          const base = full.split("/").pop() || ("Image " + (i + 1));
          const title = base.replace(/\.[^.]+$/, "");
          const num = baseIdx + i + 1;
          found.push({
            id: "img:" + full,
            indexLabel: num < 10 ? ("0" + num) : String(num),
            title: title,
            subtitle: "Локальный файл",
            kind: "image",
            imagePath: "file://" + full
          });
        }
        wall.customWallpapers = found;
      }
    }
  }

  Process {
    id: saveProc
    command: ["true"]
    running: false
  }
}
