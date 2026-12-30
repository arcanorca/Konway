import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "../lib/looks.js" as Looks

// A row of small colors. A click opens the picker for one of them, so that the row itself
// needs no more room than a switch.
RowLayout {
    id: wells

    property var names: []
    property var colors: []

    signal edited(int index, string code)

    spacing: Kirigami.Units.smallSpacing

    Repeater {
        // A number, so that a new color does not replace the button the picker belongs to.
        model: wells.names.length
        delegate: QQC2.AbstractButton {
            id: well
            required property int index
            readonly property string code: Looks.hexCode(wells.colors[index] || "#000000")
            readonly property bool open: picker.visible && picker.index === index

            implicitWidth: Math.round(Kirigami.Units.gridUnit * 1.7)
            implicitHeight: implicitWidth
            text: wells.names[index] || ""
            hoverEnabled: true
            focusPolicy: Qt.StrongFocus
            Accessible.name: text
            Accessible.description: code
            QQC2.ToolTip.visible: hovered && !picker.visible
            QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
            QQC2.ToolTip.text: text + "  " + code
            onClicked: picker.openFor(well)

            background: Rectangle {
                radius: 5
                color: "transparent"
                border.width: well.open || well.visualFocus ? 2 : 1
                border.color: well.open || well.visualFocus || well.hovered
                    ? Kirigami.Theme.highlightColor : Qt.alpha(Kirigami.Theme.textColor, 0.25)
            }
            contentItem: Item {
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 3
                    radius: 3
                    color: well.code
                }
            }
        }
    }

    ColorPicker {
        id: picker
        property int index: 0

        function openFor(well) {
            index = well.index;
            parent = well;
            openWith(well.code);
        }

        title: wells.names[index] || ""
        code: Looks.hexCode(wells.colors[index] || "#000000")
        onEdited: code => wells.edited(index, code)
    }
}
