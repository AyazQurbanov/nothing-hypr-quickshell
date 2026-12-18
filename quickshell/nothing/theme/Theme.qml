pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "TokensDefaults.js" as Defaults

Singleton {
  id: theme

  property bool isDark: true
  property bool reduceMotion: false
  property var rawTokens: Defaults.TOKENS

  readonly property var palette: {
    const colors = rawTokens && rawTokens.color ? rawTokens.color : Defaults.TOKENS.color;
    return isDark ? colors.dark : colors.light;
  }

  readonly property var typo: rawTokens && rawTokens.typography ? rawTokens.typography : Defaults.TOKENS.typography
  readonly property var radiiMap: rawTokens && rawTokens.radii ? rawTokens.radii : Defaults.TOKENS.radii
  readonly property var spacingMap: rawTokens && rawTokens.spacing ? rawTokens.spacing : Defaults.TOKENS.spacing
  readonly property var shellMap: rawTokens && rawTokens.shell ? rawTokens.shell : Defaults.TOKENS.shell
  readonly property var motionMap: rawTokens && rawTokens.motion ? rawTokens.motion : Defaults.TOKENS.motion
  readonly property var rulesMap: rawTokens && rawTokens.rules ? rawTokens.rules : Defaults.TOKENS.rules

  // Color tokens
  readonly property color bgVoid: palette.bgVoid
  readonly property color bgBase: palette.bgBase
  readonly property color bgSurface: palette.bgSurface
  readonly property color bgElevated: palette.bgElevated
  readonly property color bgPressed: palette.bgPressed
  readonly property color borderHairline: palette.borderHairline
  readonly property color borderStrong: palette.borderStrong
  readonly property color borderActive: palette.borderActive
  readonly property color borderInactive: palette.borderInactive
  readonly property color textPrimary: palette.textPrimary
  readonly property color textSecondary: palette.textSecondary
  readonly property color textMuted: palette.textMuted
  readonly property color textInverted: palette.textInverted
  readonly property color accentRed: palette.accentRed
  readonly property color accentRedHover: palette.accentRedHover
  readonly property color accentRedDim: palette.accentRedDim
  readonly property color glyphActive: palette.glyphActive
  readonly property color glyphInactive: palette.glyphInactive
  readonly property color dotGrid: palette.dotGrid
  readonly property color statusOk: palette.statusOk
  readonly property color statusWarn: palette.statusWarn
  readonly property color statusError: palette.statusError
  readonly property color scrim: palette.scrim

  // Typography tokens (Doto is strictly Latin/digits only; Inter & JetBrains Mono have full Cyrillic)
  readonly property string fontDot: typo.displayDot.family
  readonly property string fontSans: typo.sans.family
  readonly property string fontMono: typo.mono.family

  readonly property int sizeMicro: typo.sizes.micro
  readonly property int sizeLabel: typo.sizes.label
  readonly property int sizeBody: typo.sizes.body
  readonly property int sizeTitle: typo.sizes.title
  readonly property int sizeHeading: typo.sizes.heading
  readonly property int sizeClockBar: typo.sizes.clockBar
  readonly property int sizeClockLock: typo.sizes.clockLock

  readonly property real trackingMicro: typo.tracking.micro
  readonly property real trackingLabel: typo.tracking.label
  readonly property real trackingDisplay: typo.tracking.display
  readonly property real trackingBody: typo.tracking.body

  // Radii tokens (enforce outerRadius = innerRadius + padding)
  readonly property int radiusNone: radiiMap.none
  readonly property int radiusXs: radiiMap.xs
  readonly property int radiusSm: radiiMap.sm
  readonly property int radiusMd: radiiMap.md
  readonly property int radiusLg: radiiMap.lg
  readonly property int radiusXl: radiiMap.xl
  readonly property int radiusPill: radiiMap.pill

  // Spacing tokens
  readonly property int spaceXxs: spacingMap.xxs
  readonly property int spaceXs: spacingMap.xs
  readonly property int spaceSm: spacingMap.sm
  readonly property int spaceMd: spacingMap.md
  readonly property int spaceLg: spacingMap.lg
  readonly property int spaceXl: spacingMap.xl
  readonly property int spaceXxl: spacingMap.xxl

  // Shell metrics
  readonly property int barHeight: shellMap.barHeight
  readonly property int barOuterMargin: shellMap.barOuterMargin
  readonly property int barGap: shellMap.barGap
  readonly property int panelWidth: shellMap.panelWidth
  readonly property int launcherWidth: shellMap.launcherWidth
  readonly property int notificationWidth: shellMap.notificationWidth
  readonly property int osdWidth: shellMap.osdWidth
  readonly property int borderWidth: shellMap.borderWidth

  // Motion durations (honor reduceMotion)
  readonly property int durInstant: reduceMotion ? 1 : motionMap.durationInstant
  readonly property int durFast: reduceMotion ? 1 : motionMap.durationFast
  readonly property int durNormal: reduceMotion ? 1 : motionMap.durationNormal
  readonly property int durSlow: reduceMotion ? 1 : motionMap.durationSlow
  readonly property real dotMatrixOpacity: rulesMap.dotMatrixOpacity

  function toggleDark(): void {
    isDark = !isDark;
  }

  function setDark(darkMode: bool): void {
    isDark = darkMode;
  }

  function innerRadius(outerRadius: int, padding: int): int {
    return Math.max(radiusXs, outerRadius - padding);
  }

  function containsCyrillic(value: string): bool {
    return /[\u0400-\u04FF]/.test(value || "");
  }

  function applyLoadedTokens(jsonText: string): void {
    if (!jsonText || jsonText.trim().length === 0) {
      return;
    }
    try {
      const parsed = JSON.parse(jsonText);
      if (parsed && parsed.color && parsed.color.dark && parsed.color.light) {
        rawTokens = parsed;
      }
    } catch (err) {
      console.warn("[Nothing Theme] Failed to parse tokens.json, retaining defaults:", err);
    }
  }

  FileView {
    id: tokenFile
    path: Qt.resolvedUrl("tokens.json")
    watchChanges: true
    onLoaded: theme.applyLoadedTokens(text())
    onFileChanged: reload()
  }
}
