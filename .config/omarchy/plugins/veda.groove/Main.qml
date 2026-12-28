import QtQuick
import QtMultimedia
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "veda.groove"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight
  property bool expanded: false
  property bool queued: false
  property bool shuffle: false
  property bool loopSong: false
  property bool failed: false
  property string folder: ""
  property string menuUrl: ""
  property var songs: []
  property var queue: []
  property var track: null

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }
  function close() { expanded = false; menuUrl = "" }
  function unqueue(s) { queue = queue.filter(x => x.url !== s.url) }
  function play(s) {
    if (!s) return
    menuUrl = ""
    unqueue(s)
    track = s
    player.stop()
    player.source = s.url
    player.play()
  }
  function toggle() {
    if (player.playing) player.pause()
    else if (track) player.play()
    else if (songs.length) advance(1)
    else expanded = true
  }
  function advance(step) {
    if (step > 0 && queue.length) return play(queue[0])
    const n = songs.length
    if (!n) return
    const i = songs.findIndex(s => s.url === track?.url)
    if (shuffle && step > 0 && n > 1)
      step += Math.floor(Math.random() * (n - 1))
    play(songs[(i + step + n) % n])
  }
  onExpandedChanged: if (expanded) scan.running = true
  Process {
    id: scan
    command: ["python3", decodeURIComponent(Qt.resolvedUrl("scan.py").toString().slice(7))]
    stdout: StdioCollector {
      onStreamFinished: {
        if (!text.trim()) return
        const data = JSON.parse(text)
        root.folder = data.folder
        root.songs = data.songs
        const paths = new Set(data.songs.map(s => s.url))
        root.queue = root.queue.filter(s => paths.has(s.url))
      }
    }
    onExited: code => root.failed = code !== 0
  }
  MediaPlayer {
    id: player
    audioOutput: AudioOutput {}
    loops: root.loopSong ? MediaPlayer.Infinite : 1
    onMediaStatusChanged: if (mediaStatus === MediaPlayer.EndOfMedia) Qt.callLater(() => root.advance(1))
  }
  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: player.playing ? "󰎆" : "󰝚"
    tooltipText: strings.t("tip")
    onPressed: mouseButton => {
      if (mouseButton === Qt.RightButton) root.toggle()
      else if (root.expanded) root.close()
      else root.expanded = true
    }
  }
  component LabelLine: Text {
    width: parent.width
    textFormat: Text.PlainText
    color: Commons.Color.popups.text
    font.family: Style.font.family
    font.pixelSize: Style.font.body
    elide: Text.ElideRight
    horizontalAlignment: Text.AlignHCenter
  }
  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.expanded
    contentWidth: popup.fittedContentWidth(Style.space(370))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)
    Column {
      id: column
      width: parent.width
      spacing: Style.space(8)
      LabelLine {
        font.bold: true
        text: player.error !== MediaPlayer.NoError ? strings.t("error") : root.track?.name ?? "Groove"
      }
      Rectangle {
        width: parent.width
        height: Style.space(6)
        color: Commons.Color.foreground
        Rectangle {
          height: parent.height
          width: parent.width * player.position / Math.max(1, player.duration)
          color: Commons.Color.accent
        }
        MouseArea {
          anchors.fill: parent
          onClicked: mouse => { if (player.seekable) player.position = player.duration * mouse.x / width }
        }
      }
      Row {
        anchors.horizontalCenter: parent.horizontalCenter
        Button { iconText: "󰒝"; selected: root.shuffle; onClicked: root.shuffle = !root.shuffle }
        Button { iconText: "󰒮"; onClicked: root.advance(-1) }
        Button { iconText: player.playing ? "󰏤" : "󰐊"; onClicked: root.toggle() }
        Button { iconText: "󰒭"; onClicked: root.advance(1) }
        Button { iconText: "󰑘"; selected: root.loopSong; onClicked: root.loopSong = !root.loopSong }
      }
      Row {
        anchors.horizontalCenter: parent.horizontalCenter
        Button { text: strings.t("all"); selected: !root.queued; onClicked: root.queued = false }
        Button { text: strings.t("queue"); selected: root.queued; onClicked: root.queued = true }
        Button {
          text: strings.t("open")
          enabled: !!root.folder
          onClicked: { root.close(); Quickshell.execDetached(["xdg-open", root.folder]) }
        }
      }
      LabelLine {
        visible: !list.count
        text: root.failed ? strings.t("failed") : root.queued ? strings.t("clear") : strings.t("empty")
      }
      ListView {
        id: list
        width: parent.width
        height: Math.min(contentHeight, Style.space(280))
        clip: true
        model: root.queued ? root.queue : root.songs
        delegate: Row {
          id: row
          required property var modelData
          width: list.width
          readonly property bool editing: root.menuUrl === modelData.url
          Button {
            width: row.width - more.width - (action.visible ? action.width : 0)
            leftAlign: true
            text: row.editing ? strings.t("play") : row.modelData.name
            selected: root.track?.url === row.modelData.url
            onClicked: root.play(row.modelData)
          }
          Button {
            id: action
            visible: row.editing
            text: strings.t(root.queued ? "remove" : "next")
            onClicked: {
              const song = row.modelData
              root.menuUrl = ""
              root.unqueue(song)
              if (!root.queued) root.queue = [song].concat(root.queue)
            }
          }
          Button {
            id: more
            text: row.editing ? "×" : "•••"
            onClicked: root.menuUrl = row.editing ? "" : row.modelData.url
          }
        }
      }
    }
  }
}
