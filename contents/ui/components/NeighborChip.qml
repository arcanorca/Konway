import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Toggle for one neighbor count, drawn as the cell in the middle of its eight
// neighbors, `count` of them alive.
QQC2.AbstractButton {
    id: chip

    property int count: 0
    // Whether the middle cell is alive before the step.
    property bool centerAlive: false
    property bool on: false
    property string spokenName: ""

    // Order in which the eight neighbors fill up.
    readonly property var order: [0, 1, 2, 5, 8, 7, 6, 3]

    Layout.fillWidth: true
    Layout.preferredWidth: 1
    Layout.maximumWidth: Kirigami.Units.gridUnit * 4
    padding: Kirigami.Units.smallSpacing
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus

    Accessible.role: Accessible.CheckBox
    Accessible.name: spokenName
    Accessible.checkable: true
    Accessible.checked: on

    background: Rectangle {
        radius: 5
        color: chip.on ? Qt.alpha(Kirigami.Theme.highlightColor, 0.18)
                       : (chip.hovered ? Qt.alpha(Kirigami.Theme.textColor, 0.07) : "transparent")
        border.width: chip.on || chip.visualFocus ? 2 : 1
        border.color: chip.on || chip.visualFocus ? Kirigami.Theme.highlightColor : Qt.alpha(Kirigami.Theme.textColor, 0.2)
    }

    contentItem: ColumnLayout {
        spacing: Kirigami.Units.smallSpacing

        Grid {
            id: grid
            Layout.alignment: Qt.AlignHCenter
            readonly property real side: Math.floor(Math.min(chip.availableWidth, Kirigami.Units.gridUnit * 2.2) / 3) - 2
            columns: 3
            spacing: 2

            Repeater {
                model: 9
                delegate: Rectangle {
                    required property int index
                    readonly property bool center: index === 4
                    readonly property int place: chip.order.indexOf(index)
                    readonly property bool lit: center ? chip.centerAlive : place < chip.count

                    width: Math.max(3, grid.side)
                    height: width
                    radius: center ? 1 : width / 2
                    color: lit ? (center ? Kirigami.Theme.highlightColor : Kirigami.Theme.textColor)
                               : Qt.alpha(Kirigami.Theme.textColor, center ? 0 : 0.13)
                    border.width: center ? 1 : 0
                    border.color: Kirigami.Theme.highlightColor
                }
            }
        }

        QQC2.Label {
            Layout.alignment: Qt.AlignHCenter
            text: chip.count
            font.bold: chip.on
        }
    }
}
