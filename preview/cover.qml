import QtQuick
import QtQuick.Window

// Plain windows that cover every screen, for measure-desktop.sh.
// Usage: qml cover.qml -- covered|tiled
Item {
    readonly property bool tiled: Qt.application.arguments.includes("tiled")
    Instantiator {
        model: Qt.application.screens.length * (tiled ? 2 : 1)
        delegate: Window {
            required property int index
            title: "cover"
            width: 600; height: 400
            color: "#445566"
            visible: true
        }
    }
}
