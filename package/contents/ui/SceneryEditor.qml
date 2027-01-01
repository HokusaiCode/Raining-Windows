import QtCore
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Dialogs
import QtQuick.Layouts
import QtQuick.Window
import Qt.labs.folderlistmodel
import org.kde.kirigami as Kirigami
import "i18n.js" as I18n

// Put another view outside a built-in window: choose a picture on the right,
// pull the nodes to the edges of the glass, then replace.
Window {
    id: root

    property var frame: null       // from windows.js setup()
    property string scenery
    property var points: []        // [x, y] as fractions of the picture
    property string language: I18n.resolve("", Qt.locale().name)
    readonly property var texts: I18n.texts[language]
    readonly property int pad: 14  // room for nodes on the very edge

    signal replaced(string scenery, string outline)

    title: texts.editorTitle
    width: 1240
    height: 720
    minimumWidth: 800
    minimumHeight: 480
    color: Kirigami.Theme.backgroundColor

    function edit(frame, scenery, outline) {
        root.frame = frame
        root.scenery = scenery
        root.points = outline.length > 2 ? outline : frame.outline
        list.currentIndex = -1
        if (scenery)
            files.folder = scenery.replace(/\/[^\/]*$/, "")
        show()
        raise()
        requestActivate()
    }
    function setPoint(index, x, y) {
        const next = points.slice()
        next[index] = [Math.round(Math.max(0, Math.min(1, x)) * 10000) / 10000,
                       Math.round(Math.max(0, Math.min(1, y)) * 10000) / 10000]
        points = next
    }
    function removePoint(index) {
        if (points.length > 3)
            points = points.filter((p, i) => i !== index)
    }
    // A new node goes into the nearest side.
    function addPoint(x, y) {
        let best = 0, least = Infinity
        for (let i = 0; i < points.length; ++i) {
            const a = points[i], b = points[(i + 1) % points.length]
            const dx = b[0] - a[0], dy = b[1] - a[1]
            const t = Math.max(0, Math.min(1, ((x - a[0]) * dx + (y - a[1]) * dy) / (dx * dx + dy * dy || 1)))
            const d = Math.hypot(x - a[0] - t * dx, y - a[1] - t * dy)
            if (d < least) {
                least = d
                best = i
            }
        }
        const next = points.slice()
        next.splice(best + 1, 0, [x, y])
        points = next
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.largeSpacing

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true

            Item {
                id: area
                Layout.fillWidth: true
                Layout.fillHeight: true

                Item {
                    id: canvas
                    objectName: "canvas"
                    anchors.centerIn: parent
                    width: Math.min(area.width - 2 * root.pad, (area.height - 2 * root.pad) * 1.6)
                    height: width / 1.6

                    RainGlass {
                        id: view
                        objectName: "view"
                        anchors.fill: parent
                        running: false
                        clean: true
                        frame: root.frame
                        scenery: root.scenery
                        outline: root.points
                        sceneryOpacity: 0.7
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: root.scenery !== ""
                        onDoubleClicked: mouse => root.addPoint(mouse.x / width, mouse.y / height)
                    }

                    Repeater {
                        model: root.scenery ? root.points.length : 0
                        // One side of the outline, dark below light so it shows on any picture.
                        delegate: Rectangle {
                            required property int index
                            readonly property var a: root.points[index] ?? [0, 0]
                            readonly property var b: root.points[(index + 1) % root.points.length] ?? [0, 0]
                            readonly property real dx: (b[0] - a[0]) * canvas.width
                            readonly property real dy: (b[1] - a[1]) * canvas.height
                            x: a[0] * canvas.width
                            y: a[1] * canvas.height - height / 2
                            width: Math.hypot(dx, dy)
                            height: 4
                            color: "#a0000000"
                            transformOrigin: Item.Left
                            rotation: Math.atan2(dy, dx) * 180 / Math.PI
                            Rectangle {
                                anchors.centerIn: parent
                                width: parent.width
                                height: 2
                                color: "white"
                            }
                        }
                    }
                    Repeater {
                        model: root.scenery ? root.points.length : 0
                        delegate: Rectangle {
                            id: node
                            required property int index
                            readonly property var point: root.points[index] ?? [0, 0]
                            objectName: "node_" + index
                            x: point[0] * canvas.width - width / 2
                            y: point[1] * canvas.height - height / 2
                            width: 18
                            height: 18
                            radius: 9
                            color: grip.pressed || grip.containsMouse ? Kirigami.Theme.highlightColor : "white"
                            border { width: 2; color: "#202020" }
                            MouseArea {
                                id: grip
                                anchors.fill: parent
                                anchors.margins: -5
                                hoverEnabled: true
                                cursorShape: Qt.SizeAllCursor
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onPositionChanged: mouse => {
                                    if (!(mouse.buttons & Qt.LeftButton))
                                        return
                                    const p = mapToItem(canvas, mouse.x, mouse.y)
                                    root.setPoint(node.index, p.x / canvas.width, p.y / canvas.height)
                                }
                                onClicked: mouse => {
                                    if (mouse.button === Qt.RightButton)
                                        root.removePoint(node.index)
                                }
                            }
                        }
                    }
                }
            }

            QQC2.Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                opacity: 0.8
                text: !root.scenery
                    ? root.texts.pickHint
                    : root.texts.nodesHint
            }
        }

        ColumnLayout {
            Layout.fillWidth: false
            Layout.preferredWidth: 270
            Layout.fillHeight: true

            QQC2.Button {
                Layout.fillWidth: true
                icon.name: "folder-open"
                text: root.texts.chooseFolder
                onClicked: folderDialog.open()
            }
            QQC2.Label {
                Layout.fillWidth: true
                elide: Text.ElideLeft
                opacity: 0.8
                text: decodeURIComponent(files.folder.toString().replace("file://", ""))
            }
            QQC2.ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                ListView {
                    id: list
                    objectName: "pictures"
                    clip: true
                    spacing: 6
                    currentIndex: -1
                    model: FolderListModel {
                        id: files
                        folder: StandardPaths.standardLocations(StandardPaths.PicturesLocation)[0]
                        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.avif"]
                        caseSensitive: false
                        showDirs: false
                    }
                    readonly property string selected: currentIndex >= 0 && currentIndex < count
                        ? files.get(currentIndex, "fileUrl").toString() : ""
                    delegate: QQC2.ItemDelegate {
                        id: entry
                        required property int index
                        required property url fileUrl
                        required property string fileName
                        width: ListView.view.width - 14
                        highlighted: ListView.isCurrentItem
                        onClicked: list.currentIndex = index
                        onDoubleClicked: confirm.clicked()
                        contentItem: ColumnLayout {
                            Image {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 130
                                source: entry.fileUrl
                                sourceSize.width: 400
                                fillMode: Image.PreserveAspectCrop
                                autoTransform: true
                                asynchronous: true
                            }
                            QQC2.Label {
                                Layout.fillWidth: true
                                elide: Text.ElideMiddle
                                text: entry.fileName
                            }
                        }
                    }
                    QQC2.Label {
                        anchors.centerIn: parent
                        visible: list.count === 0
                        opacity: 0.7
                        text: root.texts.noPictures
                    }
                }
            }
            QQC2.Button {
                id: confirm
                objectName: "confirm"
                Layout.fillWidth: true
                icon.name: "dialog-ok"
                text: root.texts.confirm
                enabled: list.selected !== ""
                onClicked: root.scenery = list.selected
            }
            Kirigami.Separator { Layout.fillWidth: true }
            QQC2.Button {
                Layout.fillWidth: true
                icon.name: "edit-undo"
                text: root.texts.nodesBack
                enabled: root.scenery !== ""
                onClicked: root.points = root.frame.outline
            }
            QQC2.Button {
                objectName: "original"
                Layout.fillWidth: true
                icon.name: "edit-clear"
                text: root.texts.original
                enabled: root.scenery !== ""
                onClicked: {
                    root.scenery = ""
                    root.replaced("", "")
                    root.close()
                }
            }
            RowLayout {
                QQC2.Button {
                    Layout.fillWidth: true
                    text: root.texts.cancel
                    onClicked: root.close()
                }
                QQC2.Button {
                    objectName: "replace"
                    Layout.fillWidth: true
                    highlighted: true
                    text: root.texts.replace
                    enabled: root.scenery !== ""
                    onClicked: {
                        root.replaced(root.scenery, JSON.stringify(root.points))
                        root.close()
                    }
                }
            }
        }
    }

    FolderDialog {
        id: folderDialog
        currentFolder: files.folder
        onAccepted: {
            list.currentIndex = -1
            files.folder = selectedFolder
        }
    }
}
