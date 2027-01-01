import QtQuick
import QtQuick.Controls
import QtTest
import "../package/contents/ui/i18n.js" as I18n
import "../package/contents/ui/windows.js" as Windows

// The settings page: the two modes, the layout, the editor; dragging a slider changes its value, "restore" resets all.
// Run: QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests
Item {
    width: 1100; height: 900
    Loader {
        id: page
        anchors.fill: parent
        source: "../package/contents/ui/config.qml"
    }
    TestCase {
        name: "Config"
        when: windowShown && page.status === Loader.Ready
        function init() {
            const p = page.item
            p.cfg_Language = p.cfg_Image = p.cfg_Window = p.cfg_LastWindow = p.cfg_Scenery = p.cfg_SceneryOutline = ""
        }
        function test_modes() {
            const p = page.item
            const framed = findChild(p, "framed"), full = findChild(p, "fullscreen")
            const combo = findChild(p, "windows"), scenery = findChild(p, "scenery")
            const background = findChild(p, "background"), preview = findChild(p, "preview")
            p.cfg_Image = "file:///tmp/mine.jpg"
            verify(full.checked && background.enabled && !combo.enabled && !scenery.enabled)
            compare(preview.source.toString(), "file:///tmp/mine.jpg")
            verify(!preview.framed)
            mouseClick(framed)
            compare(p.cfg_Window, "european")
            verify(framed.checked && !full.checked)
            verify(!background.enabled && combo.enabled && scenery.enabled && preview.framed)

            // Going to full screen and back keeps the window, its view and the picture.
            p.useWindow("taiwan-rings")
            p.cfg_Scenery = "file:///tmp/view.jpg"
            p.cfg_SceneryOutline = "[[0,0],[1,0],[1,1]]"
            mouseClick(full)
            compare(p.cfg_Window, "")
            verify(full.checked && !framed.checked)
            compare(combo.currentValue, "taiwan-rings")
            mouseClick(framed)
            compare(p.cfg_Window, "taiwan-rings")
            compare(p.cfg_Scenery, "file:///tmp/view.jpg")
            compare(p.outline().length, 3)
            compare(p.cfg_Image, "file:///tmp/mine.jpg")
        }
        function test_languages() {
            const p = page.item, combo = findChild(p, "language")
            compare(combo.count, 6)
            compare(I18n.resolve("", "zh_TW"), "zh")
            compare(I18n.resolve("", "fr_CA"), "fr")
            compare(I18n.resolve("", "C"), "en")
            compare(I18n.resolve("ja", "de_DE"), "ja")
            p.useWindow("taiwan-rings")
            const keys = Object.keys(I18n.texts.en).sort().join()
            for (const l of I18n.languages) {
                compare(Object.keys(I18n.texts[l.code]).sort().join(), keys)
                verify(Windows.all.every(w => w[l.code]), l.code + " names every window")
                compare(new Set(Windows.all.map(w => w[l.code])).size, Windows.all.length)
                combo.currentIndex = combo.indexOfValue(l.code)
                combo.activated(combo.currentIndex)
                compare(p.cfg_Language, l.code)
                compare(combo.currentText, l.name)
                const shown = findChild(p, "chosenLanguage")
                compare(shown.name, l.name)
                tryCompare(findChild(shown, "flag"), "status", Image.Ready)
                compare(findChild(p, "framed").text, I18n.texts[l.code].framed)
                compare(findChild(p, "windows").currentText, Windows.find("taiwan-rings")[l.code])
                compare(p.cfg_Window, "taiwan-rings")
                compare(p.editor.title, I18n.texts[l.code].editorTitle)
                for (const w of [1100, 620]) {
                    page.parent.width = w
                    waitForRendering(p)
                    verify(p.implicitWidth <= w, l.code + " fits in " + w)
                }
            }
            page.parent.width = 1100
        }
        function test_language_by_mouse() {
            const p = page.item, combo = findChild(p, "language")
            mouseClick(combo)
            tryVerify(() => combo.popup.opened)
            const line = combo.popup.contentItem.itemAtIndex(3)
            mouseClick(line)
            compare(p.cfg_Language, "fr")
            tryVerify(() => !combo.popup.visible)
        }
        function test_hint() {
            const info = findChild(page.item, "info")
            verify(!info.ToolTip.visible)
            mouseMove(info, info.width / 2, info.height / 2)
            tryVerify(() => info.ToolTip.visible)
            mouseMove(page.item, 1, 1)
            tryVerify(() => !info.ToolTip.visible)
        }
        function test_layout() {
            const p = page.item
            const left = findChild(p, "preview"), right = findChild(p, "restore")
            for (const w of [1100, 620]) {
                page.parent.width = w
                waitForRendering(p)
                const a = left.mapToItem(p, 0, 0), b = right.mapToItem(p, 0, 0)
                compare(p.wide, w === 1100)
                verify(w === 1100 ? b.x > a.x + left.width : b.y > a.y + left.height)
                verify(p.implicitWidth <= w, "fits in " + w)
            }
            page.parent.width = 1100
        }
        function test_replace_scenery() {
            const p = page.item
            const picture = Qt.resolvedUrl("../package/contents/images/default.jpg").toString()
            verify(!findChild(p, "scenery").enabled)
            mouseClick(findChild(p, "framed"))
            verify(findChild(p, "scenery").enabled)
            const editor = p.editor
            mouseClick(findChild(p, "scenery"))
            verify(editor.visible)
            tryVerify(() => findChild(editor.contentItem, "view").ready)
            verify(!findChild(editor.contentItem, "replace").enabled)
            editor.scenery = picture
            compare(editor.points.length, 6)

            const canvas = findChild(editor.contentItem, "canvas")
            const before = editor.points[4]
            // In canvas coordinates: the node itself moves along with the mouse.
            const x = before[0] * canvas.width, y = before[1] * canvas.height
            mousePress(canvas, x, y)
            mouseMove(canvas, x + 30, y - 20, -1, Qt.LeftButton)
            mouseMove(canvas, x + 60, y - 40, -1, Qt.LeftButton)
            mouseRelease(canvas, x + 60, y - 40)
            fuzzyCompare(editor.points[4][0], before[0] + 60 / canvas.width, 0.01)
            fuzzyCompare(editor.points[4][1], before[1] - 40 / canvas.height, 0.01)
            mouseDoubleClickSequence(canvas, canvas.width * 0.75, canvas.height * 0.93)
            compare(editor.points.length, 7)
            fuzzyCompare(editor.points[3][0], 0.75, 0.01)
            mouseClick(findChild(editor.contentItem, "node_3"), 9, 9, Qt.RightButton)
            compare(editor.points.length, 6)

            mouseClick(findChild(editor.contentItem, "replace"))
            verify(!editor.visible)
            compare(p.cfg_Scenery, picture)
            compare(JSON.parse(p.cfg_SceneryOutline).length, 6)
            p.useWindow("taiwan-rings")
            compare(p.cfg_Scenery, "")
            compare(p.outline().length > 3, true)
        }
        function test_sliders() {
            const p = page.item
            for (const s of p.sliders) p["cfg_" + s.key] = s.initial
            const restore = findChild(p, "restore")
            verify(!restore.enabled)
            wait(200)
            for (const s of p.sliders) {
                const slider = findChild(p, "row_" + s.key).children[0]
                compare(slider.value.toFixed(2), s.initial.toFixed(2))
                mouseClick(slider, slider.width - 12, slider.height / 2)
                verify(p["cfg_" + s.key] > s.initial, s.key + " follows the mouse")
            }
            verify(restore.enabled)
            mouseClick(restore)
            for (const s of p.sliders) {
                compare(p["cfg_" + s.key], s.initial)
                compare(findChild(p, "row_" + s.key).children[0].value.toFixed(2), s.initial.toFixed(2))
            }
        }
    }
}
