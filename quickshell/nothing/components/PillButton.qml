import QtQuick
import QtQuick.Layouts
import "../theme"

Rectangle {
  id: btn

  property string label: ""
  property string subtitle: ""
  property string iconName: ""
  property bool active: false
  property bool danger: false
  property bool ghost: false
  property bool redDot: false
  property bool disabled: false
  property bool useDotLabel: false
  property int paddingH: Theme.spaceMd
  property int paddingV: Theme.spaceSm

  signal clicked()
  signal rightClicked()

  readonly property bool hovered: area.containsMouse && !disabled
  readonly property bool pressed: area.pressed && !disabled

  implicitWidth: Math.max(32, contentRow.implicitWidth + paddingH * 2)
  implicitHeight: Math.max(32, contentRow.implicitHeight + paddingV * 2)
  radius: Theme.radiusPill
  opacity: disabled ? 0.42 : 1.0

  color: {
    if (pressed) {
      return active ? Theme.borderStrong : Theme.bgPressed;
    }
    if (active) {
      return Theme.textPrimary;
    }
    if (ghost) {
      return hovered ? Theme.bgElevated : "transparent";
    }
    return hovered ? Theme.bgElevated : Theme.bgSurface;
  }

  border.width: ghost && !hovered && !active ? 0 : Theme.borderWidth
  border.color: {
    if (active) {
      return Theme.textPrimary;
    }
    if (danger && hovered) {
      return Theme.accentRed;
    }
    return hovered ? Theme.borderStrong : Theme.borderHairline;
  }

  Behavior on color {
    ColorAnimation {
      duration: Theme.durInstant
      easing.type: Easing.OutCubic
    }
  }

  Behavior on border.color {
    ColorAnimation {
      duration: Theme.durInstant
      easing.type: Easing.OutCubic
    }
  }

  RowLayout {
    id: contentRow
    anchors.centerIn: parent
    spacing: Theme.spaceXs + 2

    IconGlyph {
      visible: btn.iconName.length > 0
      name: btn.iconName
      size: 14
      glyphColor: btn.active ? Theme.textInverted : (btn.danger && btn.hovered ? Theme.accentRed : Theme.textPrimary)
      Layout.alignment: Qt.AlignVCenter
    }

    ColumnLayout {
      visible: btn.label.length > 0 || btn.subtitle.length > 0
      spacing: 1
      Layout.alignment: Qt.AlignVCenter

      DotMatrixText {
        visible: btn.label.length > 0
        text: btn.label
        forceDotWhenSafe: btn.useDotLabel
        font.pixelSize: Theme.sizeLabel + 1
        font.weight: btn.active ? Font.DemiBold : Font.Medium
        color: btn.active ? Theme.textInverted : Theme.textPrimary
        Layout.alignment: Qt.AlignVCenter
      }

      Text {
        visible: btn.subtitle.length > 0
        text: btn.subtitle
        font.family: Theme.fontSans
        font.pixelSize: Theme.sizeMicro
        color: btn.active ? Theme.textInverted : Theme.textSecondary
        opacity: btn.active ? 0.78 : 1.0
        elide: Text.ElideRight
        Layout.maximumWidth: 112
      }
    }

    Rectangle {
      visible: btn.redDot
      implicitWidth: 6
      implicitHeight: 6
      radius: Theme.radiusPill
      color: Theme.accentRed
      Layout.alignment: Qt.AlignVCenter
    }
  }

  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    enabled: !btn.disabled
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    cursorShape: btn.disabled ? Qt.ArrowCursor : Qt.PointingHandCursor

    onClicked: mouse => {
      if (mouse.button === Qt.RightButton) {
        btn.rightClicked();
      } else {
        btn.clicked();
      }
    }
  }
}
