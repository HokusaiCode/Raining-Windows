import QtQuick
import org.kde.plasma.plasmoid
import "windows.js" as Windows

// The Plasma side only: settings in, pause when hidden. The rain itself is in
// RainGlass.qml, which knows nothing about Plasma.
WallpaperItem {
    id: root

    readonly property var builtin: Windows.setup(configuration.Window)
    readonly property var outline: {
        try {
            return JSON.parse(configuration.SceneryOutline)
        } catch (e) {
            return builtin?.outline ?? []
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "black"
    }

    RainGlass {
        anchors.fill: parent
        source: root.configuration.Image || Qt.resolvedUrl("../images/default.jpg")
        frame: root.builtin
        scenery: root.configuration.Scenery
        outline: root.outline
        running: !coverage.covered

        frost: root.configuration.frost
        mist: root.configuration.mist
        dropAmount: root.configuration.dropAmount
        clustering: root.configuration.clustering
        dropSize: root.configuration.dropSize
        rainAmount: root.configuration.rainAmount
        flowSpeed: root.configuration.flowSpeed
        streaks: root.configuration.streaks
        wind: root.configuration.wind
        tone: root.configuration.tone
    }

    Coverage {
        id: coverage
        screenGeometry: root.parent?.screenGeometry ?? Qt.rect(0, 0, root.width, root.height)
    }
}
