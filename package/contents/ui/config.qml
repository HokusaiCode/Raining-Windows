import QtCore
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Dialogs
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "i18n.js" as I18n
import "windows.js" as Windows

// Preview on the left, settings on the right; one above the other when narrow.
ColumnLayout {
    id: root
    spacing: 0
    property alias editor: editor
    property string cfg_Language
    property string cfg_Image
    property string cfg_Window
    property string cfg_LastWindow
    property string cfg_Scenery
    property string cfg_SceneryOutline
    property real cfg_frost
    property real cfg_mist
    property real cfg_dropAmount
    property real cfg_clustering
    property real cfg_dropSize
    property real cfg_rainAmount
    property real cfg_flowSpeed
    property real cfg_streaks
    property real cfg_wind
    property real cfg_tone

    readonly property string language: I18n.resolve(cfg_Language, Qt.locale().name)
    readonly property var texts: I18n.texts[language]
    readonly property bool wide: width > Kirigami.Units.gridUnit * 42
    readonly property bool framed: cfg_Window !== ""
    // The window in use, or the one to return to from full screen.
    readonly property string chosen: cfg_Window || cfg_LastWindow || Windows.all[0].id

    // Both modes keep their own pictures, so switching loses nothing.
    function useFrame(on) {
        if (on === framed)
            return
        const id = chosen
        cfg_LastWindow = id
        cfg_Window = on ? id : ""
    }
    // The outline belongs to one window, so another window starts afresh.
    function useWindow(id) {
        if (id !== chosen) {
            cfg_Scenery = ""
            cfg_SceneryOutline = ""
        }
        cfg_LastWindow = id
        cfg_Window = id
    }
    function outline() {
        try {
            return JSON.parse(cfg_SceneryOutline)
        } catch (e) {
            return Windows.setup(chosen)?.outline ?? []
        }
    }

    readonly property var sliders: [
        { key: "frost", from: 0, to: 1, initial: 0.35 },
        { key: "mist", from: 0, to: 1, initial: 0.5 },
        { key: "dropAmount", from: 0, to: 1, initial: 0.6 },
        { key: "clustering", from: 0, to: 1, initial: 0.6 },
        { key: "dropSize", from: 0.6, to: 2, initial: 1.0 },
        { key: "rainAmount", from: 0, to: 1, initial: 0.5 },
        { key: "flowSpeed", from: 0.2, to: 3, initial: 1.0 },
        { key: "streaks", from: 0, to: 1, initial: 0.5 },
        { key: "wind", from: -1, to: 1, initial: 0.35 },
        { key: "tone", from: -1, to: 1, initial: 0.0 }
    ]

    Kirigami.Separator {
        Layout.fillWidth: true
        Layout.margins: Kirigami.Units.largeSpacing * 2
        Layout.topMargin: Kirigami.Units.largeSpacing
    }

    GridLayout {
        Layout.fillWidth: true
        Layout.leftMargin: Kirigami.Units.largeSpacing * 2
        Layout.rightMargin: Kirigami.Units.largeSpacing * 2
        Layout.bottomMargin: Kirigami.Units.largeSpacing * 2
        columns: root.wide ? 3 : 1
        columnSpacing: Kirigami.Units.largeSpacing * 3
        rowSpacing: Kirigami.Units.largeSpacing * 2

        ColumnLayout {
            Layout.alignment: Qt.AlignTop | Qt.AlignHCenter
            Layout.fillWidth: true
            Layout.preferredWidth: 1    // two equal columns
            Layout.maximumWidth: root.wide ? Infinity : Kirigami.Units.gridUnit * 22
            spacing: Kirigami.Units.largeSpacing

            QQC2.Label {
                text: root.texts.preview
            }
            // The shape of the screen, so the preview is cropped like the desktop.
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: width * (Screen.width > 0 ? Screen.height / Screen.width : 0.625)
                color: "transparent"
                radius: Kirigami.Units.cornerRadius
                border.color: Kirigami.ColorUtils.linearInterpolation(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.3)

                // A still picture: it is drawn again only when a setting changes.
                RainGlass {
                    objectName: "preview"
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.smallSpacing
                    running: false
                    source: root.cfg_Image || Qt.resolvedUrl("../images/default.jpg")
                    frame: Windows.setup(root.cfg_Window)
                    scenery: root.cfg_Scenery
                    outline: root.outline()
                    frost: root.cfg_frost
                    mist: root.cfg_mist
                    dropAmount: root.cfg_dropAmount
                    clustering: root.cfg_clustering
                    dropSize: root.cfg_dropSize
                    rainAmount: root.cfg_rainAmount
                    streaks: root.cfg_streaks
                    wind: root.cfg_wind
                    tone: root.cfg_tone
                }
            }
        }

        Kirigami.Separator {
            visible: root.wide
            Layout.fillHeight: true
        }

        GridLayout {
            Layout.alignment: Qt.AlignTop
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            columns: 2
            columnSpacing: Kirigami.Units.largeSpacing
            rowSpacing: Kirigami.Units.largeSpacing

            component Name: QQC2.Label {
                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            }

            component Language: RowLayout {
                id: line
                property string code
                property alias name: label.text
                property alias color: label.color
                spacing: Kirigami.Units.largeSpacing
                // A thin edge, or white flags would melt into a light theme.
                Rectangle {
                    visible: line.code !== ""
                    Layout.preferredWidth: 24
                    Layout.preferredHeight: 16
                    color: "#80808080"
                    Image {
                        objectName: "flag"
                        anchors.fill: parent
                        anchors.margins: 1
                        sourceSize: Qt.size(width, height)
                        source: I18n.flag(line.code)
                    }
                }
                Kirigami.Icon {
                    visible: line.code === ""
                    Layout.preferredWidth: 24
                    Layout.preferredHeight: 16
                    source: "globe"
                }
                QQC2.Label {
                    id: label
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }
            }
            // Always in English, so that it can be found in any language.
            Name {
                text: "Language:"
            }
            QQC2.ComboBox {
                id: languages
                objectName: "language"
                Layout.fillWidth: true
                Layout.maximumWidth: Kirigami.Units.gridUnit * 18
                model: [{ code: "", name: root.texts.automatic }].concat(I18n.languages)
                textRole: "name"
                valueRole: "code"
                displayText: ""    // the line below has the flag as well
                Accessible.name: currentText
                contentItem: Language {
                    objectName: "chosenLanguage"
                    code: root.cfg_Language
                    name: languages.currentText
                }
                delegate: QQC2.ItemDelegate {
                    id: choice
                    required property var modelData
                    required property int index
                    width: ListView.view ? ListView.view.width : implicitWidth
                    highlighted: languages.highlightedIndex === index
                    Accessible.name: modelData.name
                    contentItem: Language {
                        code: choice.modelData.code
                        name: choice.modelData.name
                        color: choice.highlighted ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
                    }
                }
                // Other names make another model, which would jump to the first line.
                function place() {
                    currentIndex = Qt.binding(() => I18n.languages.findIndex(l => l.code === root.cfg_Language) + 1)
                }
                Component.onCompleted: place()
                onModelChanged: place()
                onActivated: root.cfg_Language = currentValue
            }

            Name {
                text: root.texts.mode
            }
            RowLayout {
                spacing: Kirigami.Units.largeSpacing
                QQC2.RadioButton {
                    objectName: "framed"
                    text: root.texts.framed
                    checked: root.framed
                    onClicked: root.useFrame(true)
                }
                QQC2.RadioButton {
                    objectName: "fullscreen"
                    text: root.texts.fullscreen
                    checked: !root.framed
                    onClicked: root.useFrame(false)
                }
                QQC2.ToolButton {
                    id: info
                    objectName: "info"
                    icon.name: "documentinfo"
                    display: QQC2.AbstractButton.IconOnly
                    text: root.texts.fullscreenHint
                    hoverEnabled: true
                    QQC2.ToolTip.text: text
                    QQC2.ToolTip.visible: hovered || visualFocus || down
                }
            }

            Name {
                text: root.texts.window
                enabled: root.framed
            }
            QQC2.ComboBox {
                objectName: "windows"
                Layout.fillWidth: true
                Layout.maximumWidth: Kirigami.Units.gridUnit * 18
                enabled: root.framed
                model: Windows.all.map(w => ({ id: w.id, name: w[root.language] }))
                textRole: "name"
                valueRole: "id"
                function place() {
                    currentIndex = Qt.binding(() => Windows.all.findIndex(w => w.id === root.chosen))
                }
                Component.onCompleted: place()
                onModelChanged: place()
                onActivated: root.useWindow(currentValue)
            }

            Name {
                text: root.texts.scenery
                enabled: root.framed
            }
            QQC2.Button {
                objectName: "scenery"
                icon.name: "insert-image"
                text: root.texts.choose
                enabled: root.framed
                onClicked: editor.edit(Windows.setup(root.cfg_Window), root.cfg_Scenery, root.outline())
            }

            Name {
                text: root.texts.background
                enabled: !root.framed
            }
            QQC2.Button {
                objectName: "background"
                icon.name: "insert-image"
                text: root.texts.choose
                enabled: !root.framed
                onClicked: dialog.open()
            }

            Kirigami.Separator {
                Layout.columnSpan: 2
                Layout.fillWidth: true
                Layout.topMargin: Kirigami.Units.largeSpacing
                Layout.bottomMargin: Kirigami.Units.largeSpacing
            }
            QQC2.Label {
                Layout.columnSpan: 2
                text: root.texts.effects
            }

            // Names first, then sliders: the flow is set by row and column.
            Repeater {
                model: root.sliders
                delegate: Name {
                    required property var modelData
                    required property int index
                    Layout.row: 7 + index
                    Layout.column: 0
                    text: root.texts[modelData.key]
                }
            }
            Repeater {
                model: root.sliders
                delegate: RowLayout {
                    id: row
                    objectName: "row_" + modelData.key
                    required property var modelData
                    required property int index
                    Layout.row: 7 + index
                    Layout.column: 1
                    Layout.fillWidth: true
                    spacing: Kirigami.Units.largeSpacing
                    QQC2.Slider {
                        Layout.fillWidth: true
                        from: row.modelData.from
                        to: row.modelData.to
                        value: root["cfg_" + row.modelData.key]
                        onMoved: root["cfg_" + row.modelData.key] = Math.round(value * 100) / 100
                        Accessible.name: root.texts[row.modelData.key]
                    }
                    QQC2.Label {
                        Layout.preferredWidth: widest.width
                        horizontalAlignment: Text.AlignRight
                        text: root["cfg_" + row.modelData.key].toFixed(2)
                    }
                }
            }
            TextMetrics {
                id: widest
                text: "-0.00"
            }

            QQC2.Button {
                objectName: "restore"
                Layout.row: 7 + root.sliders.length
                Layout.column: 1
                Layout.topMargin: Kirigami.Units.smallSpacing
                icon.name: "edit-undo"
                text: root.texts.restore
                enabled: root.sliders.some(s => Math.abs(root["cfg_" + s.key] - s.initial) > 0.001)
                onClicked: root.sliders.forEach(s => root["cfg_" + s.key] = s.initial)
            }
        }
    }

    Item {
        Layout.fillHeight: true
    }

    SceneryEditor {
        id: editor
        objectName: "editor"
        language: root.language
        onReplaced: (scenery, outline) => {
            root.cfg_Scenery = scenery
            root.cfg_SceneryOutline = outline
        }
    }

    FileDialog {
        id: dialog
        currentFolder: StandardPaths.standardLocations(StandardPaths.PicturesLocation)[0]
        nameFilters: [root.texts.pictures + " (*.png *.jpg *.jpeg *.webp *.avif)"]
        onAccepted: root.cfg_Image = selectedFile.toString()
    }
}
