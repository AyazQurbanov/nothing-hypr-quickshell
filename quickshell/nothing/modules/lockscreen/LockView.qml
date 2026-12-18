import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import "../../theme"
import "../../services"
import "../../components"

Scope {
  id: lockScope

  property string passwordBuffer: ""
  property string statusMessage: ""
  property bool hasError: false
  property bool authenticating: false

  signal passwordCleared()

  function clearPassword(): void {
    passwordBuffer = "";
    passwordCleared();
  }

  function startAuthSession(): void {
    clearPassword();
    statusMessage = "";
    hasError = false;
    authenticating = false;
    if (!Config.mockMode && !pam.active) {
      pam.start();
    }
  }

  function submitPassword(): void {
    if (Config.mockMode) {
      Config.lockActive = false;
      clearPassword();
      return;
    }
    if (authenticating || passwordBuffer.length === 0) {
      return;
    }
    if (pam.responseRequired) {
      authenticating = true;
      statusMessage = "VERIFYING";
      hasError = false;
      const secret = passwordBuffer;
      clearPassword();
      pam.respond(secret);
    } else if (!pam.active) {
      pam.start();
    }
  }

  Connections {
    target: Config
    function onLockActiveChanged() {
      if (Config.lockActive) {
        lockScope.startAuthSession();
      } else {
        lockScope.clearPassword();
        lockScope.statusMessage = "";
        lockScope.hasError = false;
        lockScope.authenticating = false;
      }
    }
  }

  PamContext {
    id: pam
    config: "login"

    onCompleted: result => {
      lockScope.authenticating = false;
      if (result === PamResult.Success) {
        lockScope.hasError = false;
        lockScope.statusMessage = "";
        lockScope.clearPassword();
        Config.lockActive = false;
      } else {
        lockScope.hasError = true;
        lockScope.statusMessage = "AUTH FAILED · TRY AGAIN";
        lockScope.clearPassword();
        if (Config.lockActive) {
          pam.start();
        }
      }
    }
  }

  WlSessionLock {
    id: sessionLock
    locked: Config.lockActive

    surface: WlSessionLockSurface {
      id: lockSurface

      Rectangle {
        anchors.fill: parent
        color: Theme.bgVoid

        DotGridBg {
          anchors.fill: parent
          gridStep: 18
          dotRadius: 1.0
          dotOpacity: Theme.dotMatrixOpacity * 0.85
        }

        // Hidden keyboard input capture
        TextInput {
          id: hiddenInput
          width: 1
          height: 1
          opacity: 0
          focus: true
          echoMode: TextInput.Password

          onTextChanged: lockScope.passwordBuffer = text
          onAccepted: lockScope.submitPassword()

          Keys.onEscapePressed: lockScope.clearPassword()
        }

        Connections {
          target: lockScope
          function onPasswordCleared() {
            hiddenInput.text = "";
          }
        }

        MouseArea {
          anchors.fill: parent
          onClicked: hiddenInput.forceActiveFocus()
        }

        // Top editorial status stamp
        RowLayout {
          anchors.top: parent.top
          anchors.horizontalCenter: parent.horizontalCenter
          anchors.topMargin: Theme.spaceXl
          spacing: Theme.spaceMd

          Text {
            text: "( NOTHING OS · LOCKED )"
            font.family: Theme.fontMono
            font.pixelSize: Theme.sizeMicro
            font.letterSpacing: Theme.trackingMicro
            color: Theme.textMuted
          }

          Rectangle {
            implicitWidth: 1
            implicitHeight: 10
            color: Theme.borderHairline
          }

          Text {
            text: HyprService.keyboardLayout
            font.family: Theme.fontMono
            font.pixelSize: Theme.sizeMicro
            font.letterSpacing: Theme.trackingMicro
            color: Theme.textSecondary
          }
        }

        // Main Center Stack: Stacked Doto Clock (23 / 46) + Date + Glyph Battery Ring + Password Dots
        ColumnLayout {
          anchors.centerIn: parent
          spacing: Theme.spaceLg

          ColumnLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: -18

            DotMatrixText {
              text: SystemState.hoursText
              font.pixelSize: Theme.sizeClockLock
              font.weight: Font.Bold
              color: Theme.textPrimary
              Layout.alignment: Qt.AlignHCenter
            }

            DotMatrixText {
              text: SystemState.minutesText
              font.pixelSize: Theme.sizeClockLock
              font.weight: Font.Bold
              color: Theme.textPrimary
              Layout.alignment: Qt.AlignHCenter
            }
          }

          // Date Pill
          Rectangle {
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: lockDateText.implicitWidth + Theme.spaceLg * 2
            implicitHeight: 30
            radius: Theme.radiusPill
            color: Theme.bgSurface
            border.width: Theme.borderWidth
            border.color: Theme.borderHairline

            Text {
              id: lockDateText
              anchors.centerIn: parent
              text: SystemState.dateLongText
              font.family: Theme.fontSans
              font.pixelSize: Theme.sizeBody
              color: Theme.textSecondary
            }
          }

          // Segmented Circular Glyph Battery Ring (hidden on desktops without battery)
          Item {
            visible: SystemState.hasBattery
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: 68
            implicitHeight: 68

            Canvas {
              id: batteryRing
              anchors.fill: parent
              antialiasing: true

              property int pct: SystemState.batteryPercent
              property color litCol: Theme.glyphActive
              property color dimCol: Theme.glyphInactive
              onPctChanged: requestPaint()
              onLitColChanged: requestPaint()
              onDimColChanged: requestPaint()

              onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                const cx = width / 2;
                const cy = height / 2;
                const r = 27;
                const totalSegs = 20;
                const litSegs = Math.round((pct / 100) * totalSegs);

                for (let i = 0; i < totalSegs; i++) {
                  const angle = -Math.PI / 2 + (i / totalSegs) * Math.PI * 2;
                  const x = cx + Math.cos(angle) * r;
                  const y = cy + Math.sin(angle) * r;
                  ctx.beginPath();
                  ctx.arc(x, y, 2.0, 0, Math.PI * 2);
                  ctx.fillStyle = i < litSegs ? litCol : dimCol;
                  ctx.fill();
                }
              }
            }

            DotMatrixText {
              anchors.centerIn: parent
              text: SystemState.batteryPercent + "%"
              font.pixelSize: Theme.sizeLabel
              font.weight: Font.Bold
              color: Theme.textPrimary
            }
          }

          // Minimal Passcode Dots Capsule
          Rectangle {
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: 248
            implicitHeight: 46
            radius: Theme.radiusPill
            color: Theme.bgSurface
            border.width: Theme.borderWidth
            border.color: lockScope.hasError ? Theme.accentRed : Theme.borderHairline

            Row {
              anchors.centerIn: parent
              spacing: 8
              visible: lockScope.passwordBuffer.length > 0

              Repeater {
                model: Math.min(14, lockScope.passwordBuffer.length)
                delegate: Rectangle {
                  width: 8
                  height: 8
                  radius: Theme.radiusPill
                  color: Theme.textPrimary
                }
              }
            }

            Text {
              anchors.centerIn: parent
              visible: lockScope.passwordBuffer.length === 0
              text: lockScope.authenticating ? "VERIFYING..." : "ENTER PASSCODE"
              font.family: Theme.fontMono
              font.pixelSize: Theme.sizeMicro
              font.letterSpacing: Theme.trackingMicro
              color: Theme.textMuted
            }
          }

          Text {
            visible: lockScope.statusMessage.length > 0 || (pam.message && pam.message.length > 0)
            text: lockScope.statusMessage.length > 0 ? lockScope.statusMessage : (pam.message || "")
            font.family: Theme.fontMono
            font.pixelSize: Theme.sizeMicro
            font.letterSpacing: Theme.trackingMicro
            color: (lockScope.hasError || pam.messageIsError) ? Theme.accentRed : Theme.textSecondary
            Layout.alignment: Qt.AlignHCenter
          }
        }
      }
    }
  }
}
