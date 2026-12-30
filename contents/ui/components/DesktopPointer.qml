import QtQuick

// Reports clicks and drags on the empty desktop.
//
// Plasma puts the wallpaper below the desktop itself and its widgets, and which presses the
// desktop passes down changes between releases: since 6.8.3 it keeps every left press. So this
// does not wait to be offered one. It lies invisibly on top of everything instead, where Qt
// shows it each press first, and only watches: a PointHandler accepts nothing, so the desktop,
// its widgets and its icons work as if it were not there. In return it also sees presses meant
// for them, which have to be recognised and left alone. Anything unknown counts as empty
// desktop, so a change in Plasma cannot switch drawing off.
Item {
    id: layer

    required property Item wallpaper
    // How far the pointer moves before a click becomes a drag.
    property real dragDistance: 4

    // Positions are in the wallpaper's coordinates.
    signal clicked(real x, real y)
    signal dragged(real fromX, real fromY, real toX, real toY)

    property bool dragging: false
    property bool following: false
    property point last

    parent: wallpaper.parent || wallpaper
    anchors.fill: parent
    z: 1000000

    PointHandler {
        id: pointer
        acceptedButtons: Qt.LeftButton

        onActiveChanged: {
            if (active) {
                layer.last = layer.mapToItem(layer.wallpaper, point.position);
                layer.dragging = false;
                layer.following = !layer.isTaken(layer.parent, point.position.x, point.position.y);
            } else if (layer.following) {
                // A cancelled press ends the same way and only then says so.
                Qt.callLater(layer.finish);
            }
        }

        onCanceled: layer.following = false

        onPointChanged: {
            if (!active || !layer.following) {
                return;
            }
            const now = layer.mapToItem(layer.wallpaper, point.position);
            const dx = now.x - layer.last.x;
            const dy = now.y - layer.last.y;
            if (dx * dx + dy * dy < (layer.dragging ? 1 : layer.dragDistance * layer.dragDistance)) {
                return;
            }
            layer.dragging = true;
            layer.dragged(layer.last.x, layer.last.y, now.x, now.y);
            layer.last = now;
        }
    }

    function finish() {
        if (following && !pointer.active && !dragging && enabled) {
            clicked(last.x, last.y);
        }
        following = following && pointer.active;
    }

    // Whether something above the wallpaper wants a press at this point of `area`: a widget,
    // desktop icons, or a desktop that is being edited.
    function isTaken(area, x, y) {
        for (let i = 0; i < area.children.length; ++i) {
            const item = area.children[i];
            if (item === wallpaper || item === layer || !item.visible || !item.enabled) {
                continue;
            }
            const at = area.mapToItem(item, x, y);
            const inside = item.contains(at);
            // Desktop icons take their clicks through a type of Plasma's own, which has
            // acceptedButtons like a MouseArea.
            if (inside && (item.applet || item.editMode === true || (item.acceptedButtons & Qt.LeftButton))) {
                return true;
            }
            if ((inside || !item.clip) && isTaken(item, at.x, at.y)) {
                return true;
            }
        }
        return false;
    }
}
