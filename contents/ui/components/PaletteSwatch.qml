import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Palette chip: a glider in the palette's own colors, or simply `colors` in a row.
QQC2.AbstractButton {
    id: swatch

    property color bgColor: "#1A1A1A"
    property color deadColor: "#1A1A1A"
    property color aliveColor: "#50C878"
    property var colors: []
    // Dots as in Flow, or square as the knots of Kilim.
    property bool dots: true
    property bool selected: false

    readonly property var glider: [0, 1, 0, 0, 0, 0, 1, 0, 1, 1, 1, 0]

    Layout.fillWidth: true
    Layout.preferredWidth: 1
    padding: Kirigami.Units.smallSpacing
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus

    Accessible.role: Accessible.RadioButton
    Accessible.name: text
    Accessible.checkable: true
    Accessible.checked: selected
    QQC2.ToolTip.visible: hovered && label.truncated
    QQC2.ToolTip.text: text

    background: Rectangle {
        radius: 5
        color: swatch.selected ? Qt.alpha(Kirigami.Theme.highlightColor, 0.14)
                               : (swatch.hovered ? Qt.alpha(Kirigami.Theme.textColor, 0.07) : "transparent")
        border.width: swatch.selected || swatch.visualFocus ? 2 : 1
        border.color: swatch.selected || swatch.visualFocus ? Kirigami.Theme.highlightColor : Qt.alpha(Kirigami.Theme.textColor, 0.2)
    }

    contentItem: ColumnLayout {
        spacing: Kirigami.Units.smallSpacing

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: Kirigami.Units.gridUnit * 1.9
            radius: 5
            color: swatch.bgColor

            Row {
                anchors.centerIn: parent
                spacing: swatch.dots ? 2 : 0
                Repeater {
                    model: swatch.colors
                    delegate: Rectangle {
                        required property var modelData
                        width: Math.round(Kirigami.Units.gridUnit * 0.75)
                        height: swatch.dots ? width : Math.round(Kirigami.Units.gridUnit * 0.9)
                        radius: swatch.dots ? width / 2 : 0
                        color: modelData
                    }
                }
            }

            Grid {
                anchors.centerIn: parent
                visible: swatch.colors.length === 0
                columns: 4
                spacing: 2
                Repeater {
                    model: swatch.glider
                    delegate: Rectangle {
                        required property int modelData
                        width: Math.round(Kirigami.Units.gridUnit * 0.45)
                        height: width
                        radius: width / 2
                        color: modelData ? swatch.aliveColor : swatch.deadColor
                    }
                }
            }
        }

        QQC2.Label {
            id: label
            Layout.fillWidth: true
            text: swatch.text
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
            font.pointSize: Kirigami.Theme.smallFont.pointSize
            font.bold: swatch.selected
        }
    }
}
