import QtQuick
import org.kde.taskmanager as TaskManager

// Tells whether windows hide (nearly) the whole desktop of one screen.
// Works for maximized, full-screen and tiled windows alike.
Item {
    id: root

    property alias screenGeometry: tasks.screenGeometry
    property real threshold: 0.9
    property bool covered: false

    TaskManager.VirtualDesktopInfo { id: desktops }
    TaskManager.ActivityInfo { id: activities }

    TaskManager.TasksModel {
        id: tasks
        groupMode: TaskManager.TasksModel.GroupDisabled
        sortMode: TaskManager.TasksModel.SortDisabled
        filterByScreen: true
        filterByVirtualDesktop: true
        filterByActivity: true
        filterMinimized: true
        virtualDesktop: desktops.currentDesktop
        activity: activities.currentActivity

        onDataChanged: delay.restart()
        onCountChanged: delay.restart()
        onScreenGeometryChanged: delay.restart()
        onVirtualDesktopChanged: delay.restart()
        onActivityChanged: delay.restart()
    }

    // Moving a window sends many changes; look once they settle.
    Timer {
        id: delay
        interval: 250
        running: true
        onTriggered: root.covered = root.coverage() >= root.threshold
    }

    // Share of a 32x20 grid of points that lies under a window.
    function coverage() {
        const s = tasks.screenGeometry
        const windows = []
        for (let i = 0; i < tasks.count; ++i) {
            const index = tasks.index(i, 0)
            if (tasks.data(index, TaskManager.AbstractTasksModel.IsWindow))
                windows.push(tasks.data(index, TaskManager.AbstractTasksModel.Geometry))
        }
        let hit = 0
        for (let y = 0; y < 20; ++y) {
            for (let x = 0; x < 32; ++x) {
                const px = s.x + (x + 0.5) / 32 * s.width
                const py = s.y + (y + 0.5) / 20 * s.height
                if (windows.some(w => px >= w.x && px < w.x + w.width && py >= w.y && py < w.y + w.height))
                    ++hit
            }
        }
        return hit / 640
    }
}
