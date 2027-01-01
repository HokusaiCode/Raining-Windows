import QtQuick
import QtQuick.Window
import "../package/contents/ui"
import "../package/contents/ui/windows.js" as Windows

// Saves still frames. Usage: qml6 shot.qml -- <picture or built-in window> <output prefix> [key=value ...]
Window {
    id: win
    width: 1920; height: 1200; visible: true
    readonly property var args: Qt.application.arguments.slice(Qt.application.arguments.indexOf("--") + 1)
    readonly property var builtin: Windows.setup(args[0])
    RainGlass {
        id: glass
        anchors.fill: parent
        source: win.builtin ? "" : "file://" + win.args[0]
        frame: win.builtin
        outline: win.builtin?.outline ?? []
        Component.onCompleted: {
            for (const a of win.args.slice(2)) {
                const pair = a.split("=")
                if (pair[0] === "scenery") {
                    glass.scenery = "file://" + pair[1]
                    continue
                }
                const target = pair[0] === "width" || pair[0] === "height" ? win : glass
                target[pair[0]] = Number(pair[1])
            }
        }
    }
    Timer {
        interval: 2500; running: glass.ready
        onTriggered: glass.grabToImage(r => { console.log("saved", r.saveToFile(win.args[1] + ".png")); Qt.quit() })
    }
}
