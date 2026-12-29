import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// A titled frame around related settings.
ColumnLayout {
    id: group

    property string title: ""
    property string description: ""
    default property alias content: body.data

    Layout.fillWidth: true
    spacing: Kirigami.Units.smallSpacing

    Kirigami.Heading {
        Layout.fillWidth: true
        visible: group.title.length > 0
        level: 3
        text: group.title
        wrapMode: Text.WordWrap
    }

    QQC2.Label {
        Layout.fillWidth: true
        visible: group.description.length > 0
        text: group.description
        wrapMode: Text.WordWrap
        opacity: 0.8
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.topMargin: Kirigami.Units.smallSpacing
        implicitHeight: body.implicitHeight + Kirigami.Units.largeSpacing * 2
        radius: 5
        color: Qt.alpha(Kirigami.Theme.textColor, 0.03)
        border.width: 1
        border.color: Qt.alpha(Kirigami.Theme.textColor, 0.15)

        ColumnLayout {
            id: body
            anchors.fill: parent
            anchors.margins: Kirigami.Units.largeSpacing
            spacing: Kirigami.Units.largeSpacing
        }
    }
}
