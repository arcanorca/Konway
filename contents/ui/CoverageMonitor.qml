import QtQuick
import QtQml.Models
import org.kde.taskmanager as TaskManager
import "lib/coverage.js" as Coverage

// Reports how much of one screen is covered by windows on the current desktop and activity.
// Lives in its own file so the wallpaper still loads if the task manager module is missing.
Item {
    id: monitor

    // Screen area in the same coordinates as the window geometry.
    property rect screenRect: Qt.rect(0, 0, 0, 0)
    property real coveredFraction: 0.0

    function recompute() {
        const windows = [];
        for (let i = 0; i < tracker.count; ++i) {
            const win = tracker.objectAt(i);
            if (!win || !win.counts) {
                continue;
            }
            // Panels keep a maximized window from reaching every edge, but the user sees
            // no more of the wallpaper than that, so it counts as the whole screen.
            const cx = win.area.x + win.area.width / 2;
            const cy = win.area.y + win.area.height / 2;
            const onThisScreen = cx >= screenRect.x && cx < screenRect.x + screenRect.width
                && cy >= screenRect.y && cy < screenRect.y + screenRect.height;
            windows.push(win.fills && onThisScreen ? screenRect : win.area);
        }
        coveredFraction = Coverage.coveredFraction(windows, screenRect);
    }

    onScreenRectChanged: settle.restart()

    TaskManager.VirtualDesktopInfo {
        id: desktopInfo
    }

    TaskManager.ActivityInfo {
        id: activityInfo
    }

    TaskManager.TasksModel {
        id: tasks
        groupMode: TaskManager.TasksModel.GroupDisabled
        filterByVirtualDesktop: true
        virtualDesktop: desktopInfo.currentDesktop
        filterByActivity: true
        activity: activityInfo.currentActivity
    }

    Instantiator {
        id: tracker
        model: tasks
        delegate: QtObject {
            required property var model
            readonly property bool counts: model.IsWindow === true
                && model.IsMinimized !== true && model.IsHidden !== true
            readonly property bool fills: model.IsMaximized === true || model.IsFullScreen === true
            readonly property rect area: model.Geometry || Qt.rect(0, 0, 0, 0)

            onCountsChanged: settle.restart()
            onFillsChanged: settle.restart()
            onAreaChanged: settle.restart()
        }
        onObjectAdded: settle.restart()
        onObjectRemoved: settle.restart()
    }

    // Windows report many changes while being moved or resized.
    Timer {
        id: settle
        interval: 200
        running: true
        onTriggered: monitor.recompute()
    }
}
