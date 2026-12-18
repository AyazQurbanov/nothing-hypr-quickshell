import QtQuick
import "../theme"

Rectangle {
  id: card

  property bool elevated: false
  property bool showDotGrid: false
  property int cardPadding: Theme.spaceMd
  readonly property int innerRadius: Theme.innerRadius(radius, cardPadding)

  color: elevated ? Theme.bgElevated : Theme.bgSurface
  border.width: Theme.borderWidth
  border.color: Theme.borderHairline
  radius: Theme.radiusLg
  clip: true

  implicitWidth: 200
  implicitHeight: 80

  Behavior on color {
    ColorAnimation {
      duration: Theme.durFast
      easing.type: Easing.OutCubic
    }
  }

  Behavior on border.color {
    ColorAnimation {
      duration: Theme.durFast
      easing.type: Easing.OutCubic
    }
  }

  DotGridBg {
    anchors.fill: parent
    visible: card.showDotGrid
    gridStep: 12
    dotRadius: 1.0
    z: 0
  }
}
