import QtQuick
import "../package/contents/ui"
import "../package/contents/ui/windows.js" as Windows

// Opens the "replace the view outside" window by itself, or saves a picture of it.
// Usage: qml6 editor.qml -- <built-in window> [scenery] [output.png]
SceneryEditor {
    id: editor
    readonly property var args: Qt.application.arguments.slice(Qt.application.arguments.indexOf("--") + 1)
    Component.onCompleted: edit(Windows.setup(args[0]), args[1] ? "file://" + args[1] : "", [])
    property Timer shot: Timer {
        interval: 3000; running: editor.args.length > 2
        onTriggered: editor.contentItem.grabToImage(r => { console.log("saved", r.saveToFile(editor.args[2])); Qt.quit() })
    }
}
