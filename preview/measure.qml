import QtQuick
import QtQuick.Window
import "../package/contents/ui"

// Runs the rain and prints the frame count. Used by measure.sh.
Window {
    id: win
    width: 1920
    height: 1200
    visible: true
    readonly property var args: Qt.application.arguments.slice(Qt.application.arguments.indexOf("--") + 1)
    RainGlass {
        id: glass
        anchors.fill: parent
        source: "file://" + win.args[0]
        fps: Number(win.args[1])
        running: win.args[2] !== "still"
    }
}
