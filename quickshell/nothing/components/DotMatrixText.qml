import QtQuick
import "../theme"

Text {
  id: root

  property bool fallbackMono: false
  property bool forceDotWhenSafe: true
  readonly property bool hasCyrillic: Theme.containsCyrillic(text)

  font.family: {
    if (!forceDotWhenSafe || hasCyrillic) {
      return fallbackMono ? Theme.fontMono : Theme.fontSans;
    }
    return Theme.fontDot;
  }
  font.pixelSize: Theme.sizeBody
  font.weight: hasCyrillic ? Font.Medium : Font.Normal
  font.letterSpacing: hasCyrillic ? Theme.trackingBody : Theme.trackingDisplay
  color: Theme.textPrimary
  renderType: Text.NativeRendering
  elide: Text.ElideRight
}
