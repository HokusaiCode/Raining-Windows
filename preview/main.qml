import QtCore
import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts
import QtQuick.Window
import "../package/contents/ui"

// Try the rain in an ordinary window. Usage: preview.sh [picture]
// H hides the panel, F11 toggles full screen, Esc quits.
Window {
    id: win
    width: 1280
    height: 800
    visible: true
    title: "Raining Windows (preview)"
    color: "black"
    readonly property var args: Qt.application.arguments.slice(Qt.application.arguments.indexOf("--") + 1)

    RainGlass {
        id: glass
        anchors.fill: parent
        source: win.args.length ? "file://" + win.args[0] : ""
    }

    Shortcut { sequence: "H"; onActivated: panel.visible = !panel.visible }
    Shortcut { sequence: "F11"; onActivated: win.visibility = win.visibility === Window.FullScreen ? Window.Windowed : Window.FullScreen }
    Shortcut { sequence: "Esc"; onActivated: Qt.quit() }

    FileDialog {
        id: dialog
        currentFolder: StandardPaths.standardLocations(StandardPaths.PicturesLocation)[0]
        nameFilters: ["圖片 (*.png *.jpg *.jpeg *.webp *.avif)"]
        onAccepted: glass.source = selectedFile
    }

    Pane {
        id: panel
        anchors { right: parent.right; top: parent.top; margins: 16 }
        opacity: 0.92
        ColumnLayout {
            Repeater {
                model: [
                    { key: "frost", label: "毛玻璃", from: 0, to: 1 },
                    { key: "mist", label: "霧氣", from: 0, to: 1 },
                    { key: "dropAmount", label: "水滴多寡", from: 0, to: 1 },
                    { key: "clustering", label: "水滴密度（均勻 ↔ 成群）", from: 0, to: 1 },
                    { key: "dropSize", label: "水滴大小", from: 0.6, to: 2 },
                    { key: "rainAmount", label: "雨勢", from: 0, to: 1 },
                    { key: "flowSpeed", label: "滴流速度", from: 0.2, to: 3 },
                    { key: "streaks", label: "窗外雨絲", from: 0, to: 1 },
                    { key: "wind", label: "風向（左 ↔ 右）", from: -1, to: 1 },
                    { key: "tone", label: "色調（冷 ↔ 暖）", from: -1, to: 1 }
                ]
                delegate: ColumnLayout {
                    id: row
                    required property var modelData
                    spacing: 0
                    Label { text: row.modelData.label + "  " + slider.value.toFixed(2) }
                    Slider {
                        id: slider
                        Layout.preferredWidth: 260
                        from: row.modelData.from
                        to: row.modelData.to
                        Component.onCompleted: value = glass[row.modelData.key]
                        onMoved: glass[row.modelData.key] = value
                    }
                }
            }
            Button { text: "換一張圖…"; onClicked: dialog.open() }
            Label { text: "H 隱藏面板 · F11 全螢幕 · Esc 離開"; opacity: 0.7 }
        }
    }
}
