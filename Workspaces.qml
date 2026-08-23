import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "multi.monitor.workspaces"

  // Always show 1..baseWorkspaces; opportunistically append any workspace in
  // (baseWorkspaces, maxWorkspaces] that currently exists in Hyprland, so the
  // high slots only take bar space when the user is actually using them.
  readonly property int baseWorkspaces: 11
  readonly property int maxWorkspaces: 20
  readonly property var workspaceIds: {
    var ids = []
    for (var i = 1; i <= root.baseWorkspaces; i++) ids.push(i)

    // Hyprland.workspaces.values is reactive: this re-evaluates as high
    // workspaces are created/destroyed.
    var values = Hyprland.workspaces.values
    var extra = []
    for (var j = 0; j < values.length; j++) {
      var id = values[j].id
      if (id > root.baseWorkspaces && id <= root.maxWorkspaces) extra.push(id)
    }
    extra.sort(function (a, b) { return a - b })
    return ids.concat(extra)
  }

  // The bar host injected into `bar` is SHARED across every monitor (see
  // Bar.qml: `target.bar = root`), so it can't tell us which screen we're on.
  // Each bar surface is its own PanelWindow though, so we read the screen off
  // the window we actually live in and map it to a Hyprland monitor.
  readonly property var thisScreen: QsWindow.window ? QsWindow.window.screen : null
  readonly property var thisMonitor: root.thisScreen ? Hyprland.monitorFor(root.thisScreen) : null

  // Primary (foreground) and its inverse (bar background) so the filled/active
  // box reads as "secondary on primary" and follows bar theming.
  readonly property color primaryColor: root.bar ? root.bar.barForeground : Color.foreground
  readonly property color invertedColor: root.bar ? root.bar.background : Color.background

  function workspaceById(id) {
    var values = Hyprland.workspaces.values
    for (var i = 0; i < values.length; i++) {
      if (values[i].id === id) return values[i]
    }

    return null
  }

  function focusWorkspace(id) {
    if (!root.bar) return
    root.bar.run("hyprctl dispatch " + Util.shellQuote("hl.dsp.focus({ workspace = \"" + id + "\" })"))
  }

  implicitWidth: row.implicitWidth
  implicitHeight: barSize

  Row {
    id: row
    anchors.centerIn: parent
    //spacing: Style.space(1)
    spacing: 5

    Repeater {
      model: root.workspaceIds

      Item {
        id: cell
        required property int modelData

        readonly property var workspace: root.workspaceById(modelData)
        readonly property var wsMonitor: workspace !== null ? workspace.monitor : null

        // Does this workspace live on the same monitor as this bar instance?
        readonly property bool onThisMonitor: wsMonitor !== null && root.thisMonitor !== null
                                              && wsMonitor.name === root.thisMonitor.name

        // Active == the visible workspace on THIS bar's monitor. Fill is scoped
        // to this monitor, so an active-elsewhere workspace stays a plain number.
        readonly property bool active: root.thisMonitor !== null && root.thisMonitor.activeWorkspace !== null
                                       && root.thisMonitor.activeWorkspace.id === modelData

        readonly property bool occupied: workspace !== null && workspace.toplevels.values.length > 0

        // Box drawn for workspaces on this monitor; filled when active.
        readonly property bool boxed: onThisMonitor
        readonly property bool filled: onThisMonitor && active

        // Number is inverted when sitting on the filled box, primary otherwise.
        // Empty workspaces are dimmed (50%) to signal "no windows" — this also
        // dims the inverted number of an active-but-empty workspace.
        readonly property color numberBase: filled ? root.invertedColor : root.primaryColor
        readonly property color numberColor: Qt.rgba(numberBase.r, numberBase.g, numberBase.b, occupied ? 1.0 : 0.5)

        readonly property real boxSide: Math.round(root.barSize * 0.7)

        width: cell.boxSide
        height: root.barSize

        Rectangle {
          id: box
          anchors.centerIn: parent
          width: cell.boxSide
          height: cell.boxSide
          // radius: Math.round(cell.boxSide * 0.22)
          visible: cell.boxed
          // Same outer perimeter whether outlined or filled: the border sits
          // inside the rect bounds, so toggling the fill never shifts the edge.
          color: cell.filled ? root.primaryColor : "transparent"
          border.width: Math.max(1, Math.round(root.barSize * 0.05))
          border.color: root.primaryColor

          Behavior on color {
            ColorAnimation { duration: 200 }
          }
        }

        Text {
          anchors.fill: parent
          horizontalAlignment: Text.AlignHCenter
          verticalAlignment: Text.AlignVCenter
          text: String(cell.modelData)
          color: cell.numberColor
          // Bold unless the workspace is both empty and not the current one
          // (i.e. bold whenever it's occupied or active).
          font.bold: cell.occupied || cell.active
          font.pixelSize: Math.round(cell.boxSide * 0.6)
          font.family: root.bar ? root.bar.fontFamily : Style.font.family
          renderType: Text.NativeRendering

          Behavior on color {
            ColorAnimation { duration: 200 }
          }
        }

        MouseArea {
          anchors.fill: parent
          cursorShape: Qt.PointingHandCursor
          onClicked: root.focusWorkspace(cell.modelData)
        }
      }
    }
  }
}
