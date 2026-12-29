import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Before and after picture of the middle cell, with a caption.
ColumnLayout {
    id: scene

    property var before: [0, 0, 0, 0, 0, 0, 0, 0, 0]
    property int after: 0
    property string title: ""
    property string text: ""

    Layout.fillWidth: true
    Layout.preferredWidth: 1
    spacing: Kirigami.Units.smallSpacing

    component Block: Grid {
        id: block
        property var cells: []
        columns: 3
        spacing: 2
        Repeater {
            model: block.cells
            delegate: Rectangle {
                required property int modelData
                required property int index
                width: Math.round(Kirigami.Units.gridUnit * 0.75)
                height: width
                radius: 2
                color: modelData
                    ? (index === 4 ? Kirigami.Theme.highlightColor : Kirigami.Theme.textColor)
                    : Qt.alpha(Kirigami.Theme.textColor, 0.1)
                border.width: index === 4 ? 2 : 0
                border.color: Kirigami.Theme.highlightColor
            }
        }
    }

    RowLayout {
        spacing: Kirigami.Units.smallSpacing

        Block {
            cells: scene.before
        }
        Kirigami.Icon {
            Layout.preferredWidth: Kirigami.Units.iconSizes.small
            Layout.preferredHeight: Kirigami.Units.iconSizes.small
            source: L10n.rightToLeft ? "arrow-left" : "arrow-right"
        }
        Rectangle {
            Layout.preferredWidth: Math.round(Kirigami.Units.gridUnit * 0.75)
            Layout.preferredHeight: Layout.preferredWidth
            radius: 2
            color: scene.after ? Kirigami.Theme.highlightColor : "transparent"
            border.width: 2
            border.color: Kirigami.Theme.highlightColor
        }
    }

    QQC2.Label {
        Layout.fillWidth: true
        text: scene.title
        font.bold: true
        wrapMode: Text.WordWrap
    }

    QQC2.Label {
        Layout.fillWidth: true
        text: scene.text
        wrapMode: Text.WordWrap
        font: Kirigami.Theme.smallFont
        opacity: 0.85
    }
}
