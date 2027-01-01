import QtQuick
import QtQuick.Shapes

// A pane of frosted glass with rain on it, laid over a picture. The pane covers
// the whole picture or, with a built-in window, only the glass of that window.
//
// From back to front: scenery, iron bars, frost and falling rain, the relief of
// pressed glass, drops.
Item {
    id: root

    property url source
    property bool running: true
    property int fps: 30

    property var frame: null        // a window from windows.js setup(), or null
    property url scenery            // another view behind that window
    property var outline: []        // where it goes, [x, y] as fractions of the picture
    property real sceneryOpacity: 1
    property bool clean: false      // dry, clear glass, for previews

    readonly property bool framed: frame !== null
    readonly property bool replaced: framed && scenery.toString() !== "" && outline.length > 2
    readonly property var view: replaced ? composed : scene
    // Where there is bare glass. A wooden lattice is too fine for outlines.
    readonly property var bare: !framed ? scene : frame.pane ? paneLayer : paneMask

    property real frost: 0.35       // how blurred the view is
    property real mist: 0.5         // milky veil on the glass
    property real dropAmount: 0.6   // how many resting drops
    property real clustering: 0.6   // even spread .. crowded patches
    property real dropSize: 1.0
    property real rainAmount: 0.5   // how many drops run down
    property real flowSpeed: 1.0
    property real streaks: 0.5      // rain falling outside
    property real wind: 0.35        // its slant, -1 .. 1
    property real tone: 0.0         // -1 cool .. 1 warm

    // Heavier rain has bigger drops, and bigger drops fall faster.
    // Rain rate in mm/h, 1 (drizzle) to 100 (downpour); median drop diameter
    // from Marshall and Palmer 1948; fall speed from Atlas et al. 1973.
    readonly property real rainRate: Math.pow(100, streaks)
    function medianDrop(rate) { return 3.67 / (4.1 * Math.pow(rate, -0.21)) }
    function terminalVelocity(d) { return 9.65 - 10.3 * Math.exp(-0.6 * d) }
    readonly property real fallSize: medianDrop(rainRate) / medianDrop(100)
    readonly property real fallSpeed: terminalVelocity(medianDrop(rainRate)) / terminalVelocity(medianDrop(1))

    readonly property bool ready: scene.status === Image.Ready
    property alias time: rain.time
    property alias fallTime: rain.fallTime
    property int frames: 0

    // Everything that belongs to the picture is cropped in the same way.
    component Fitted: Image {
        width: root.width
        height: root.height
        fillMode: Image.PreserveAspectCrop
        horizontalAlignment: [Image.AlignLeft, Image.AlignHCenter, Image.AlignRight][2 * (root.frame?.alignX ?? 0.5)]
        verticalAlignment: [Image.AlignTop, Image.AlignVCenter, Image.AlignBottom][2 * (root.frame?.alignY ?? 0.5)]
        asynchronous: true
        mipmap: root.framed
        visible: false
        layer.enabled: source.toString() !== ""
    }

    Fitted {
        id: scene
        // A frame is seen sharp: scale it once, when it is read, to the exact
        // pixels of the screen. Scaling on the graphics card would soften it.
        readonly property size wanted: Qt.size(Math.ceil(root.width * Screen.devicePixelRatio), Math.ceil(root.height * Screen.devicePixelRatio))
        property size pixels: Qt.size(0, 0)
        onWantedChanged: {
            if (pixels.width > 0 && pixels.height > 0)
                settle.restart()
            else
                pixels = wanted
        }
        Component.onCompleted: pixels = wanted
        mipmap: false
        source: pixels.width <= 0 || pixels.height <= 0 ? "" : root.frame ? Qt.resolvedUrl(root.frame.plain) : root.source
        sourceSize: root.framed ? pixels : Qt.size(0, root.height)
    }
    // Do not read the file again for every step while a window is being resized.
    Timer {
        id: settle
        interval: 250
        onTriggered: scene.pixels = scene.wanted
    }
    Fitted {
        id: reliefLayer
        source: root.frame?.relief ? Qt.resolvedUrl(root.frame.relief) : ""
    }
    Fitted {
        id: grilleLayer
        source: root.frame?.grille && root.replaced ? Qt.resolvedUrl(root.frame.grille) : ""
    }

    Fitted {
        id: paneLayer
        source: root.frame?.pane ? Qt.resolvedUrl(root.frame.pane) : ""
    }

    // Where the whole picture lies, including what the screen cuts off.
    QtObject {
        id: fit
        readonly property real aspect: scene.implicitHeight > 0 ? scene.implicitWidth / scene.implicitHeight : 1.6
        readonly property real width: Math.max(root.width, root.height * aspect)
        readonly property real height: width / aspect
        readonly property real x: (root.width - width) * (root.frame?.alignX ?? 0.5)
        readonly property real y: (root.height - height) * (root.frame?.alignY ?? 0.5)
        function path(points) {
            return points.concat([points[0]]).map(p => Qt.point(x + p[0] * width, y + p[1] * height))
        }
    }

    // White inside the outlines.
    component Mask: Shape {
        id: mask
        property var outlines: []
        width: root.width
        height: root.height
        visible: false
        layer.enabled: outlines.length > 0
        layer.samples: 4
        ShapePath {
            fillColor: "white"
            strokeWidth: -1
            PathMultiline { paths: mask.outlines.map(fit.path) }
        }
    }
    Mask { id: paneMask; outlines: root.frame && !root.frame.pane ? root.frame.glass : [] }
    Mask { id: sceneryMask; outlines: root.replaced ? [root.outline] : [] }

    // The other view, just large enough to fill its outline.
    Item {
        id: sceneryLayer
        width: root.width
        height: root.height
        visible: false
        layer.enabled: root.replaced
        readonly property var xs: root.outline.map(p => p[0])
        readonly property var ys: root.outline.map(p => p[1])
        Image {
            id: sceneryImage
            x: fit.x + Math.min(...sceneryLayer.xs) * fit.width
            y: fit.y + Math.min(...sceneryLayer.ys) * fit.height
            width: (Math.max(...sceneryLayer.xs) - Math.min(...sceneryLayer.xs)) * fit.width
            height: (Math.max(...sceneryLayer.ys) - Math.min(...sceneryLayer.ys)) * fit.height
            source: root.replaced ? root.scenery : ""
            sourceSize.width: 2560
            fillMode: Image.PreserveAspectCrop
            clip: true
            autoTransform: true
            asynchronous: true
            mipmap: true
        }
    }
    ShaderEffect {
        id: composed
        width: root.width
        height: root.height
        property variant picture: scene
        property variant scenery: sceneryLayer
        property variant hole: root.replaced ? sceneryMask : scene
        property variant pane: root.bare
        property variant grille: grilleLayer.source.toString() ? grilleLayer : scene
        property real barred: grilleLayer.status === Image.Ready ? 1 : 0
        // A missing file leaves the window as it was.
        property real strength: sceneryImage.status === Image.Ready ? root.sceneryOpacity : 0
        fragmentShader: Qt.resolvedUrl("../shaders/compose.frag.qsb")
        visible: false
        layer.enabled: root.replaced
        layer.smooth: true
    }

    // Cached layers: redrawn only when one of their own properties changes.
    ShaderEffect {
        id: frostedLayer
        width: root.width
        height: root.height
        property variant source: root.view
        property variant pane: root.bare
        property real framed: root.framed ? 1 : 0
        property real radius: (4 + 56 * root.frost) * root.height / 1200
        property size area: Qt.size(width, height)
        fragmentShader: Qt.resolvedUrl("../shaders/bokeh.frag.qsb")
        visible: false
        layer.enabled: true
        layer.smooth: true
        layer.textureSize: Qt.size(Math.ceil(width / 2), Math.ceil(height / 2))
    }

    ShaderEffect {
        id: clearLayer
        width: root.width
        height: root.height
        property variant source: root.view
        property variant pane: root.bare
        property real framed: root.framed ? 1 : 0
        property real radius: (1.5 + 9 * root.frost) * root.height / 1200
        property size area: Qt.size(width, height)
        fragmentShader: Qt.resolvedUrl("../shaders/bokeh.frag.qsb")
        visible: false
        layer.enabled: true
        layer.smooth: true
        layer.textureSize: Qt.size(Math.ceil(width / 2), Math.ceil(height / 2))
    }

    ShaderEffect {
        id: beadLayer
        width: root.width
        height: root.height
        property real dropAmount: root.clean ? 0 : root.dropAmount
        property real clustering: root.clustering
        property real dropSize: root.dropSize
        property size area: Qt.size(width, height)
        fragmentShader: Qt.resolvedUrl("../shaders/beads.frag.qsb")
        blending: false
        visible: false
        layer.enabled: true
        layer.smooth: true
    }

    ShaderEffect {
        id: rain
        anchors.fill: parent
        visible: root.ready
        blending: false
        property variant frosted: root.clean ? root.view : frostedLayer
        property variant clearView: root.clean ? root.view : clearLayer
        property variant beads: beadLayer
        property variant picture: scene
        property variant pane: root.bare
        property variant relief: patterned ? reliefLayer : scene
        property real patterned: reliefLayer.status !== Image.Ready ? 0 : root.replaced ? 2 : 1
        property real framed: root.framed ? 1 : 0
        property real time: 600
        property real rainAmount: root.clean ? 0 : root.rainAmount
        property real mist: root.clean ? 0 : root.mist
        property real dropAmount: root.clean ? 0 : root.dropAmount
        property real dropSize: root.dropSize
        property real tone: root.tone
        property real fallTime: 600
        property real streaks: root.clean ? 0 : root.streaks
        property real fallSpeed: root.fallSpeed
        property real fallSize: root.fallSize
        property real wind: root.wind
        property real frost: root.frost
        property size area: Qt.size(width, height)
        fragmentShader: Qt.resolvedUrl("../shaders/rain.frag.qsb")
    }

    Timer {
        interval: 1000 / root.fps
        repeat: true
        running: root.running && root.ready && root.visible
        onTriggered: {
            rain.time = (rain.time + interval / 1000 * root.flowSpeed) % 3600
            rain.fallTime = (rain.fallTime + interval / 1000 * root.fallSpeed) % 3600
            root.frames++
        }
    }
}
