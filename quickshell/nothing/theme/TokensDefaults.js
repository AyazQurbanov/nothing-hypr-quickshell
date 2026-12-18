// Auto-generated from theme/tokens.json by scripts/sync_tokens.py — do not edit manually.
// Synchronous frame-0 token defaults for Theme.qml before FileView finishes loading.
.pragma library

var TOKENS = {
  "$comment": "Canonical single source of truth for Nothing OS 3/4 Hyprland + Quickshell + Kitty + Preview",
  "meta": {
    "name": "Nothing OS Desktop",
    "version": "1.0.0",
    "inspiration": "Nothing OS 3.x / 4.x (monochrome dot-matrix hardware UI)"
  },
  "color": {
    "dark": {
      "bgVoid": "#000000",
      "bgBase": "#0A0A0A",
      "bgSurface": "#141414",
      "bgElevated": "#1C1C1E",
      "bgPressed": "#262629",
      "borderHairline": "#2A2A2D",
      "borderStrong": "#3F3F44",
      "borderActive": "#E5E5EA",
      "borderInactive": "#2A2A2D",
      "textPrimary": "#FFFFFF",
      "textSecondary": "#B3B3B8",
      "textMuted": "#76767C",
      "textInverted": "#000000",
      "accentRed": "#D71921",
      "accentRedHover": "#E62A32",
      "accentRedDim": "#3A1012",
      "glyphActive": "#FFFFFF",
      "glyphInactive": "#262629",
      "dotGrid": "#1F1F22",
      "statusOk": "#E5E5EA",
      "statusWarn": "#D9A441",
      "statusError": "#D71921",
      "scrim": "#000000C8"
    },
    "light": {
      "bgVoid": "#FFFFFF",
      "bgBase": "#F4F4F4",
      "bgSurface": "#EAEAEB",
      "bgElevated": "#FFFFFF",
      "bgPressed": "#DCDCE0",
      "borderHairline": "#D0D0D5",
      "borderStrong": "#A1A1A8",
      "borderActive": "#0A0A0A",
      "borderInactive": "#D0D0D5",
      "textPrimary": "#0A0A0A",
      "textSecondary": "#48484D",
      "textMuted": "#71717A",
      "textInverted": "#FFFFFF",
      "accentRed": "#D71921",
      "accentRedHover": "#B9151C",
      "accentRedDim": "#F8DADB",
      "glyphActive": "#0A0A0A",
      "glyphInactive": "#D6D6DB",
      "dotGrid": "#DCDCDE",
      "statusOk": "#141414",
      "statusWarn": "#A16E16",
      "statusError": "#D71921",
      "scrim": "#F4F4F4CC"
    }
  },
  "terminal": {
    "dark": {
      "background": "#0A0A0A",
      "foreground": "#F2F2F4",
      "cursor": "#FFFFFF",
      "cursorText": "#000000",
      "selectionBackground": "#FFFFFF",
      "selectionForeground": "#000000",
      "urlColor": "#D71921",
      "activeBorderColor": "#E5E5EA",
      "inactiveBorderColor": "#2A2A2D",
      "bellBorderColor": "#D71921",
      "tabBarBackground": "#000000",
      "activeTabBackground": "#FFFFFF",
      "activeTabForeground": "#000000",
      "inactiveTabBackground": "#141414",
      "inactiveTabForeground": "#B3B3B8",
      "ansi": {
        "color0": "#141414",
        "color8": "#52525B",
        "color1": "#D71921",
        "color9": "#F04850",
        "color2": "#9CC69B",
        "color10": "#BCE0BB",
        "color3": "#D9A441",
        "color11": "#EBC06D",
        "color4": "#8FA6C9",
        "color12": "#B2C5E2",
        "color5": "#B69BC7",
        "color13": "#D0BBE0",
        "color6": "#8AB8B5",
        "color14": "#ADD4D1",
        "color7": "#D4D4D8",
        "color15": "#FFFFFF"
      }
    }
  },
  "typography": {
    "displayDot": {
      "family": "Doto",
      "fallback": [
        "JetBrains Mono",
        "monospace"
      ],
      "usage": "Latin/numeric display only: clocks, workspace indices, KPI digits, uppercase English labels. Do NOT use for Cyrillic prose."
    },
    "sans": {
      "family": "Inter",
      "fallback": [
        "Noto Sans",
        "sans-serif"
      ],
      "usage": "Primary UI text, Russian & English body, notifications, launcher results, menus."
    },
    "mono": {
      "family": "JetBrains Mono",
      "fallback": [
        "Symbols Nerd Font Mono",
        "monospace"
      ],
      "usage": "Micro-labels, keybind hints, terminal, technical readouts (full Cyrillic support)."
    },
    "sizes": {
      "micro": 10,
      "label": 11,
      "body": 13,
      "title": 16,
      "heading": 22,
      "clockBar": 13,
      "clockLock": 120
    },
    "tracking": {
      "micro": 1.2,
      "label": 0.6,
      "display": 1.5,
      "body": 0
    }
  },
  "radii": {
    "none": 0,
    "xs": 6,
    "sm": 10,
    "md": 16,
    "lg": 22,
    "xl": 28,
    "pill": 9999
  },
  "spacing": {
    "xxs": 2,
    "xs": 4,
    "sm": 8,
    "md": 12,
    "lg": 16,
    "xl": 24,
    "xxl": 32
  },
  "shell": {
    "barHeight": 38,
    "barOuterMargin": 8,
    "barGap": 8,
    "panelWidth": 360,
    "launcherWidth": 620,
    "notificationWidth": 360,
    "osdWidth": 264,
    "borderWidth": 1,
    "windowGapIn": 5,
    "windowGapOut": 10,
    "windowRadius": 16
  },
  "motion": {
    "durationInstant": 90,
    "durationFast": 160,
    "durationNormal": 240,
    "durationSlow": 360,
    "bezierMechanical": [
      0.22,
      1.0,
      0.36,
      1.0
    ],
    "bezierSnappy": [
      0.3,
      0.0,
      0.2,
      1.0
    ],
    "bezierExit": [
      0.4,
      0.0,
      1.0,
      1.0
    ]
  },
  "rules": {
    "maxRedElementsPerViewport": 3,
    "preferSolidOledOverBlur": true,
    "dotMatrixOpacity": 0.22,
    "concentricPaddingRule": "outerRadius = innerRadius + padding"
  }
};
