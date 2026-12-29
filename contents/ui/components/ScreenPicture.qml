import QtQuick
import org.kde.kirigami as Kirigami

// A little monitor. Children are placed on its screen.
Item {
    id: monitor

    property color screenColor: "#1A1A1A"
    default property alias content: screen.data
    readonly property alias screenWidth: screen.width
    readonly property alias screenHeight: screen.height

    implicitWidth: Kirigami.Units.gridUnit * 12
    implicitHeight: implicitWidth * 9 / 16 + Kirigami.Units.gridUnit * 0.8

    Rectangle {
        id: bezel
        width: parent.width
        height: parent.height - Kirigami.Units.gridUnit * 0.8
        radius: 5
        color: Qt.alpha(Kirigami.Theme.textColor, 0.55)

        Rectangle {
            id: screen
            anchors.fill: parent
            anchors.margins: 3
            color: monitor.screenColor
            clip: true
        }
    }

    Rectangle {
        anchors { top: bezel.bottom; horizontalCenter: parent.horizontalCenter }
        width: parent.width * 0.12
        height: parent.height - bezel.height - 3
        color: Qt.alpha(Kirigami.Theme.textColor, 0.4)
    }

    Rectangle {
        anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
        width: parent.width * 0.36
        height: 3
        radius: 1
        color: Qt.alpha(Kirigami.Theme.textColor, 0.55)
    }
}
