import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import "../../theme"
import "../../services"
import "../../components"

PanelWindow {
  id: launcherWin

  visible: Config.launcherOpen

  anchors {
    top: true
  }
  margins {
    top: 108
  }

  implicitWidth: Theme.launcherWidth
  implicitHeight: launcherCard.implicitHeight
  color: "transparent"

  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "nothing-launcher"
  WlrLayershell.keyboardFocus: Config.launcherOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
  exclusionMode: ExclusionMode.Ignore

  property string query: ""
  property int selectedIndex: 0
  property var clipboardEntries: Config.mockMode ? MockState.sampleClipboard.slice() : []

  HyprlandFocusGrab {
    active: Config.launcherOpen
    windows: [launcherWin]
    onCleared: Config.launcherOpen = false
  }

  onVisibleChanged: {
    if (visible) {
      searchInput.text = "";
      query = "";
      selectedIndex = 0;
      searchInput.forceActiveFocus();
      if (Config.launcherClipboardMode && !Config.mockMode) {
        clipListProc.running = true;
      }
    }
  }

  Process {
    id: clipListProc
    command: ["cliphist", "list"]
    running: false
    stdout: StdioCollector {
      onStreamFinished: {
        const lines = (this.text || "").split("\n").filter(l => l.trim().length > 0);
        launcherWin.clipboardEntries = lines.slice(0, 20);
      }
    }
  }

  // Pure safe arithmetic evaluator for "= 1440 / 16" quick calculations (no eval())
  function evaluateMath(expr: string): string {
    const clean = (expr || "").replace(/\s+/g, "");
    if (!/^[0-9+\-*/().]+$/.test(clean) || clean.length === 0) {
      return "";
    }
    try {
      const tokens = clean.match(/\d+(?:\.\d+)?|[+\-*/()]/g);
      if (!tokens || tokens.length === 0) {
        return "";
      }
      let pos = 0;
      function parseExpr() {
        let left = parseTerm();
        while (pos < tokens.length && (tokens[pos] === "+" || tokens[pos] === "-")) {
          const op = tokens[pos++];
          const right = parseTerm();
          left = op === "+" ? left + right : left - right;
        }
        return left;
      }
      function parseTerm() {
        let left = parseFactor();
        while (pos < tokens.length && (tokens[pos] === "*" || tokens[pos] === "/")) {
          const op = tokens[pos++];
          const right = parseFactor();
          left = op === "*" ? left * right : (right !== 0 ? left / right : NaN);
        }
        return left;
      }
      function parseFactor() {
        if (tokens[pos] === "(") {
          pos++;
          const val = parseExpr();
          if (tokens[pos] === ")") {
            pos++;
          }
          return val;
        }
        if (tokens[pos] === "-") {
          pos++;
          return -parseFactor();
        }
        return parseFloat(tokens[pos++]);
      }
      const res = parseExpr();
      if (pos !== tokens.length || !isFinite(res)) {
        return "";
      }
      return String(Math.round(res * 100000) / 100000);
    } catch (err) {
      return "";
    }
  }

  readonly property var filteredResults: {
    const q = query.trim();
    const qLower = q.toLowerCase();

    if (Config.launcherClipboardMode) {
      return clipboardEntries
        .filter(line => qLower.length === 0 || line.toLowerCase().indexOf(qLower) !== -1)
        .slice(0, 8)
        .map(line => ({
          kind: "clip",
          title: line.replace(/^\d+\t/, ""),
          subtitle: "Clipboard entry · Enter to copy",
          rawLine: line,
          entry: null
        }));
    }

    const out = [];

    if (q.indexOf("=") === 0 && q.length > 1) {
      const ans = evaluateMath(q.slice(1));
      if (ans.length > 0) {
        out.push({
          kind: "math",
          title: ans,
          subtitle: "Calculator · " + q.slice(1).trim(),
          rawLine: ans,
          entry: null
        });
      }
    }

    if (q.indexOf(">") === 0 && q.length > 1) {
      const cmd = q.slice(1).trim();
      out.push({
        kind: "cmd",
        title: cmd,
        subtitle: "Run command in background",
        rawLine: cmd,
        entry: null
      });
    }

    if (Config.mockMode) {
      for (let i = 0; i < MockState.sampleApps.length; i++) {
        const app = MockState.sampleApps[i];
        const hay = (app.name + " " + app.genericName + " " + app.comment).toLowerCase();
        if (qLower.length === 0 || hay.indexOf(qLower) !== -1) {
          out.push({
            kind: "mockApp",
            title: app.name,
            subtitle: app.genericName + " · " + app.comment,
            rawLine: app.name,
            entry: app
          });
        }
      }
      return out.slice(0, 7);
    }

    const apps = DesktopEntries.applications?.values ?? [];
    for (let i = 0; i < apps.length; i++) {
      const app = apps[i];
      if (!app || app.noDisplay) {
        continue;
      }
      const name = app.name || "";
      const generic = app.genericName || "";
      const comment = app.comment || "";
      const hay = (name + " " + generic + " " + comment).toLowerCase();
      if (qLower.length === 0 || hay.indexOf(qLower) !== -1) {
        out.push({
          kind: "app",
          title: name,
          subtitle: generic.length > 0 ? generic : comment,
          rawLine: name,
          entry: app
        });
      }
      if (out.length >= 8) {
        break;
      }
    }
    return out;
  }

  function activateSelected(): void {
    if (filteredResults.length === 0) {
      return;
    }
    const idx = Math.max(0, Math.min(filteredResults.length - 1, selectedIndex));
    const item = filteredResults[idx];
    if (!item) {
      return;
    }
    if (item.kind === "app" && item.entry && item.entry.execute) {
      item.entry.execute();
    } else if (item.kind === "cmd") {
      const parts = item.rawLine.split(/\s+/).filter(p => p.length > 0);
      if (parts.length > 0) {
        Quickshell.execDetached(parts);
      }
    } else if (item.kind === "math") {
      Quickshell.execDetached(["wl-copy", item.rawLine]);
    } else if (item.kind === "clip" && !Config.mockMode) {
      Quickshell.execDetached(["sh", "-c", "printf '%s' \"$1\" | cliphist decode | wl-copy", "_", item.rawLine]);
    }
    Config.launcherOpen = false;
  }

  NothingCard {
    id: launcherCard
    anchors.left: parent.left
    anchors.right: parent.right
    radius: Theme.radiusXl
    cardPadding: Theme.spaceLg
    showDotGrid: false
    implicitHeight: launcherCol.implicitHeight + Theme.spaceLg * 2

    ColumnLayout {
      id: launcherCol
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: Theme.spaceLg
      spacing: Theme.spaceMd

      // Search Input Header
      Rectangle {
        Layout.fillWidth: true
        implicitHeight: 46
        radius: Theme.radiusMd
        color: Theme.bgElevated
        border.width: Theme.borderWidth
        border.color: searchInput.activeFocus ? Theme.borderStrong : Theme.borderHairline

        RowLayout {
          anchors.fill: parent
          anchors.leftMargin: Theme.spaceMd
          anchors.rightMargin: Theme.spaceMd
          spacing: Theme.spaceSm

          Text {
            text: Config.launcherClipboardMode ? "CLIP >" : ">"
            font.family: Theme.fontMono
            font.pixelSize: Theme.sizeBody
            font.weight: Font.Bold
            color: Theme.textPrimary
            Layout.alignment: Qt.AlignVCenter
          }

          TextInput {
            id: searchInput
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            font.family: Theme.fontSans
            font.pixelSize: Theme.sizeTitle - 1
            color: Theme.textPrimary
            selectionColor: Theme.textPrimary
            selectedTextColor: Theme.textInverted
            clip: true

            onTextChanged: {
              launcherWin.query = text;
              launcherWin.selectedIndex = 0;
            }

            Keys.onEscapePressed: Config.launcherOpen = false
            Keys.onReturnPressed: launcherWin.activateSelected()
            Keys.onEnterPressed: launcherWin.activateSelected()
            Keys.onDownPressed: {
              if (launcherWin.filteredResults.length > 0) {
                launcherWin.selectedIndex = (launcherWin.selectedIndex + 1) % launcherWin.filteredResults.length;
              }
            }
            Keys.onUpPressed: {
              if (launcherWin.filteredResults.length > 0) {
                launcherWin.selectedIndex = (launcherWin.selectedIndex - 1 + launcherWin.filteredResults.length) % launcherWin.filteredResults.length;
              }
            }
            Keys.onTabPressed: {
              Config.launcherClipboardMode = !Config.launcherClipboardMode;
              launcherWin.selectedIndex = 0;
              if (Config.launcherClipboardMode && !Config.mockMode) {
                clipListProc.running = true;
              }
            }

            Text {
              anchors.fill: parent
              verticalAlignment: Text.AlignVCenter
              visible: searchInput.text.length === 0
              text: Config.launcherClipboardMode
                ? "Поиск в буфере обмена..."
                : "Поиск приложений, =калькулятор, >команда..."
              font.family: Theme.fontSans
              font.pixelSize: Theme.sizeBody
              color: Theme.textMuted
            }
          }

          Text {
            text: HyprService.keyboardLayout
            font.family: Theme.fontMono
            font.pixelSize: Theme.sizeMicro
            font.letterSpacing: Theme.trackingMicro
            color: Theme.textMuted
            Layout.alignment: Qt.AlignVCenter
          }
        }
      }

      // Results List
      ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceXs

        Repeater {
          model: launcherWin.filteredResults

          delegate: Rectangle {
            required property var modelData
            required property int index

            readonly property bool isSelected: index === launcherWin.selectedIndex

            Layout.fillWidth: true
            implicitHeight: 48
            radius: Theme.radiusMd
            color: isSelected ? Theme.textPrimary : (rowArea.containsMouse ? Theme.bgElevated : "transparent")

            RowLayout {
              anchors.fill: parent
              anchors.leftMargin: Theme.spaceMd
              anchors.rightMargin: Theme.spaceMd
              spacing: Theme.spaceMd

              DotMatrixText {
                text: (index + 1) < 10 ? ("0" + (index + 1)) : String(index + 1)
                font.pixelSize: Theme.sizeLabel
                color: isSelected ? Theme.textInverted : Theme.textMuted
                Layout.alignment: Qt.AlignVCenter
              }

              ColumnLayout {
                Layout.fillWidth: true
                spacing: 1

                Text {
                  text: modelData.title
                  font.family: Theme.fontSans
                  font.pixelSize: Theme.sizeBody
                  font.weight: Font.Medium
                  color: isSelected ? Theme.textInverted : Theme.textPrimary
                  elide: Text.ElideRight
                  Layout.fillWidth: true
                }

                Text {
                  visible: modelData.subtitle && modelData.subtitle.length > 0
                  text: modelData.subtitle
                  font.family: Theme.fontSans
                  font.pixelSize: Theme.sizeLabel
                  color: isSelected ? Theme.textInverted : Theme.textSecondary
                  opacity: isSelected ? 0.72 : 1.0
                  elide: Text.ElideRight
                  Layout.fillWidth: true
                }
              }

              Text {
                text: modelData.kind.toUpperCase()
                font.family: Theme.fontMono
                font.pixelSize: Theme.sizeMicro
                font.letterSpacing: Theme.trackingMicro
                color: isSelected ? Theme.textInverted : Theme.textMuted
                Layout.alignment: Qt.AlignVCenter
              }
            }

            MouseArea {
              id: rowArea
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onEntered: launcherWin.selectedIndex = index
              onClicked: {
                launcherWin.selectedIndex = index;
                launcherWin.activateSelected();
              }
            }
          }
        }

        Text {
          visible: launcherWin.filteredResults.length === 0
          text: "Ничего не найдено · No matching entries"
          font.family: Theme.fontSans
          font.pixelSize: Theme.sizeBody
          color: Theme.textMuted
          Layout.alignment: Qt.AlignHCenter
          Layout.topMargin: Theme.spaceMd
          Layout.bottomMargin: Theme.spaceMd
        }
      }

      // Keyboard Hints Footer
      Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Theme.borderHairline
      }

      RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceMd

        Text {
          text: "ESC CLOSE  ·  TAB APPS/CLIP  ·  ENTER RUN"
          font.family: Theme.fontMono
          font.pixelSize: Theme.sizeMicro
          font.letterSpacing: Theme.trackingMicro
          color: Theme.textMuted
          Layout.fillWidth: true
        }

        Text {
          text: launcherWin.filteredResults.length + " ITEMS"
          font.family: Theme.fontMono
          font.pixelSize: Theme.sizeMicro
          font.letterSpacing: Theme.trackingMicro
          color: Theme.textSecondary
        }
      }
    }
  }
}
