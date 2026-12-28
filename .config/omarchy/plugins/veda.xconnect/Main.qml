import QtQuick
import qs.Commons
import qs.Ui

BarWidget {
    id: root
    moduleName: "veda.xconnect"
    implicitWidth: button.implicitWidth
    implicitHeight: button.implicitHeight
    Translations { id: strings; directory: Qt.resolvedUrl("i18n") }
    WidgetButton {
        id: button
        anchors.fill: parent
        bar: root.bar
        text: ""
        tooltipText: strings.t("tooltip")
        onPressed: function(mouseButton) {
            if (mouseButton === Qt.RightButton)
                root.bar.run("notify-send XConnect \"Wi-Fi · $(systemctl --user is-active omarchy-phone.service)  Bluetooth · $(systemctl --user is-active xconnect-bluetooth.service)\"")
            else
                root.bar.run("$HOME/.local/bin/xconnect")
        }
    }
}
