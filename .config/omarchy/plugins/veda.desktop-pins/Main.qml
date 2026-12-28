import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "veda.desktop-pins"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }
  property bool expanded: false
  property bool hidden: false
  property var pins: []
  readonly property var output: root.QsWindow.window?.screen ?? null
  readonly property string helper: decodeURIComponent(Qt.resolvedUrl("pins.py").toString().slice(7))
  readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay && a.name)
      .sort((a,b) => a.name.localeCompare(b.name))
  readonly property var pinned: apps.filter(a => pins.includes(a.id))

  function close() { expanded = false }
  function run(action, appId) {
    if (operation.running) return
    operation.command = ["python3", helper, action].concat(appId ? [appId] : [])
    operation.running = true
  }
  function icon(entry) {
    if (entry.icon.startsWith("/")) return Util.fileUrl(entry.icon)
    return Quickshell.iconPath(entry.icon || "application-x-executable", "application-x-executable")
  }

  Process {
    command: ["python3", root.helper, "watch"]
    running: true
    stdout: SplitParser {
      onRead: data => {
        const state = JSON.parse(data)
        root.hidden = state.hidden
        root.pins = state.ids
      }
    }
  }
  Process {
    id: operation
    onExited: code => {
      if (code) Quickshell.execDetached(["notify-send", strings.t("error")])
    }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.hidden ? "󰈉" : "󰍹"
    tooltipText: strings.t("tip")
    onPressed: mouseButton => {
      if (mouseButton === Qt.RightButton) root.run(root.hidden ? "show" : "hide")
      else root.expanded = !root.expanded
    }
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.expanded
    contentWidth: fittedContentWidth(Style.space(300))
    contentHeight: fittedContentHeight(Style.space(380))

    Column {
      anchors.fill: parent
      spacing: Style.space(6)
      Row {
        id: controls
        width: parent.width
        spacing: Style.space(6)
        Repeater {
          model: [root.hidden ? "show" : "hide", "folder"]
          Rectangle {
            required property string modelData
            width: (controls.width - controls.spacing) / 2
            height: Style.space(34)
            radius: Style.space(4)
            color: Qt.alpha(Commons.Color.popups.text, hover.hovered ? 0.17 : 0.08)
            HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
            TapHandler {
              onTapped: {
                if (modelData === "folder") { root.close(); root.run("open") }
                else root.run(modelData)
              }
            }
            Text {
              anchors.centerIn: parent
              textFormat: Text.PlainText
              text: strings.t(modelData)
              font.family: Style.font.family
              font.pixelSize: Style.font.body
              color: Commons.Color.popups.text
            }
          }
        }
      }
      Text {
        id: heading
        textFormat: Text.PlainText
        text: strings.t("apps")
        font.family: Style.font.family
        font.pixelSize: Style.font.body
        font.bold: true
        color: Commons.Color.popups.text
      }
      ListView {
        width: parent.width
        height: parent.height - controls.height - heading.height - parent.spacing * 2
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: root.expanded ? root.apps : []
        delegate: Rectangle {
          required property var modelData
          readonly property bool selected: root.pins.includes(modelData.id)
          width: ListView.view.width
          height: Style.space(32)
          radius: Style.space(4)
          color: Qt.alpha(Commons.Color.popups.text, over.hovered ? 0.14 : selected ? 0.07 : 0)
          HoverHandler { id: over; cursorShape: Qt.PointingHandCursor }
          TapHandler { onTapped: root.run(selected ? "unpin" : "pin", modelData.id) }
          Image {
            anchors { left: parent.left; leftMargin: Style.space(6); verticalCenter: parent.verticalCenter }
            source: root.icon(modelData)
            sourceSize: Qt.size(18,18)
            width: Style.space(18)
            height: width
          }
          Text {
            anchors { fill: parent; leftMargin: Style.space(32); rightMargin: Style.space(28) }
            verticalAlignment: Text.AlignVCenter
            textFormat: Text.PlainText
            text: modelData.name
            elide: Text.ElideRight
            color: Commons.Color.popups.text
            font.family: Style.font.family
            font.pixelSize: Style.font.body
          }
          Text {
            anchors { right: parent.right; rightMargin: Style.space(8); verticalCenter: parent.verticalCenter }
            textFormat: Text.PlainText
            text: selected ? "✓" : "+"
            color: Commons.Color.popups.text
            font.family: Style.font.family
          }
        }
      }
    }
  }

  // Only the icon cells take pointer input. Leave the rest of the wallpaper
  // available for Omarchy's desktop gestures.
  Instantiator {
    model: root.hidden || !root.output ? [] : root.pinned
    delegate: PanelWindow {
      id: cell
      required property var modelData
      required property int index
      readonly property int rows: Math.max(1, Math.floor((screen.height - 120) / implicitHeight))
      screen: root.output
      WlrLayershell.layer: WlrLayer.Bottom
      WlrLayershell.namespace: "desktop-pins"
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
      exclusionMode: ExclusionMode.Normal
      anchors { top: true; left: !Commons.I18n.rightToLeft; right: Commons.I18n.rightToLeft }
      margins {
        top: Style.space(18) + (cell.index % cell.rows) * cell.implicitHeight
        left: Style.space(14) + Math.floor(cell.index / cell.rows) * cell.implicitWidth
        right: Style.space(14) + Math.floor(cell.index / cell.rows) * cell.implicitWidth
      }
      implicitWidth: Style.space(84)
      implicitHeight: Style.space(68)
      color: "transparent"
      Rectangle {
        anchors { fill: parent; margins: Style.space(3) }
        radius: Style.space(5)
        color: Qt.alpha(Commons.Color.background, pointer.containsMouse ? 0.65 : 0)
        Image {
          anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: Style.space(6) }
          width: Style.space(28)
          height: width
          sourceSize: Qt.size(48,48)
          source: root.icon(cell.modelData)
          fillMode: Image.PreserveAspectFit
        }
        Text {
          anchors { bottom: parent.bottom; bottomMargin: Style.space(7); horizontalCenter: parent.horizontalCenter }
          width: parent.width - 4
          textFormat: Text.PlainText
          text: cell.modelData.name
          horizontalAlignment: Text.AlignHCenter
          elide: Text.ElideRight
          font.family: Style.font.family
          font.pixelSize: Style.space(11)
          color: "white"
          style: Text.Outline
          styleColor: "#a0000000"
        }
        MouseArea {
          id: pointer
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: Quickshell.execDetached(["uwsm-app", "--", "gtk-launch", "--", cell.modelData.id + ".desktop"])
        }
      }
    }
  }
}
