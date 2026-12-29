import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// Bar under the live preview: drag it to resize the preview, or press its button to
// close and reopen it.
Item {
    id: bar

    property bool open: true
    readonly property alias dragging: dragArea.pressed

    // Distance to the place where the bar was grabbed.
    signal dragged(real distance)
    signal dropped()
    signal toggled()

    implicitHeight: toggle.implicitHeight

    MouseArea {
        id: dragArea
        anchors.fill: parent
        hoverEnabled: true
        preventStealing: true
        cursorShape: Qt.SplitVCursor

        property real grabbedAt: 0

        onPressed: mouse => grabbedAt = mouse.y
        // The bar moves along with the preview, so this is always what is left to go.
        onPositionChanged: mouse => {
            if (pressed && mouse.y !== grabbedAt) {
                bar.dragged(mouse.y - grabbedAt);
            }
        }
        onReleased: bar.dropped()
        onCanceled: bar.dropped()
    }

    Rectangle {
        anchors.centerIn: parent
        visible: bar.open
        width: Kirigami.Units.gridUnit * 3
        height: 4
        radius: 2
        color: dragArea.pressed || dragArea.containsMouse ? Kirigami.Theme.highlightColor : Kirigami.Theme.textColor
        opacity: dragArea.pressed || dragArea.containsMouse ? 1 : 0.35
    }

    QQC2.ToolButton {
        id: toggle
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        text: bar.open ? L10n.tr("Hide Live Preview") : L10n.tr("Show Live Preview")
        icon.name: bar.open ? "arrow-up" : "arrow-down"
        icon.width: Kirigami.Units.iconSizes.small
        icon.height: Kirigami.Units.iconSizes.small
        font: Kirigami.Theme.smallFont
        onClicked: bar.toggled()
    }
}
