import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Name and explanation of one setting, with its control on the right, or below when
// `stacked` is set.
GridLayout {
    id: row

    property string title: ""
    property string description: ""
    property bool warning: false
    property bool stacked: false
    // Rows with the same width here start their controls in one column.
    property real controlWidth: 0
    readonly property real contentWidth: slot.implicitWidth
    default property alias control: slot.data

    Layout.fillWidth: true
    columns: stacked ? 1 : 2
    columnSpacing: Kirigami.Units.largeSpacing * 2
    rowSpacing: Kirigami.Units.smallSpacing

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 0
        opacity: row.enabled ? 1 : 0.5

        QQC2.Label {
            Layout.fillWidth: true
            visible: row.title.length > 0
            text: row.title
            wrapMode: Text.WordWrap
        }

        QQC2.Label {
            Layout.fillWidth: true
            visible: row.description.length > 0
            text: row.description
            wrapMode: Text.WordWrap
            font: Kirigami.Theme.smallFont
            color: row.warning ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
            opacity: row.warning ? 1 : 0.75
        }
    }

    RowLayout {
        Layout.fillWidth: row.stacked
        Layout.minimumWidth: row.controlWidth
        Layout.alignment: (row.stacked ? Qt.AlignLeft : Qt.AlignRight) | Qt.AlignVCenter

        RowLayout {
            id: slot
            Layout.fillWidth: row.stacked
            Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
            spacing: Kirigami.Units.smallSpacing
        }
    }
}
