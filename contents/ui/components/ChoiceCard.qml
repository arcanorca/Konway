import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Selectable card: picture on top, name, one plain sentence, optional small note.
QQC2.AbstractButton {
    id: card

    property string title: ""
    property string description: ""
    property string note: ""
    property bool noteIsWarning: false
    property bool selected: false
    // Whether several cards of the group can be on at once.
    property bool multiple: false
    property real pictureHeight: Kirigami.Units.gridUnit * 4
    default property alias picture: pictureSlot.data

    Layout.fillWidth: true
    Layout.fillHeight: true
    Layout.preferredWidth: 1
    padding: Kirigami.Units.smallSpacing * 1.5
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus

    Accessible.role: multiple ? Accessible.CheckBox : Accessible.RadioButton
    Accessible.name: title
    Accessible.description: description + " " + note
    Accessible.checkable: true
    Accessible.checked: selected

    background: Rectangle {
        radius: 5
        color: card.selected
            ? Qt.alpha(Kirigami.Theme.highlightColor, 0.14)
            : (card.hovered ? Qt.alpha(Kirigami.Theme.textColor, 0.06) : "transparent")
        border.width: card.selected || card.visualFocus ? 2 : 1
        border.color: card.selected || card.visualFocus
            ? Kirigami.Theme.highlightColor : Qt.alpha(Kirigami.Theme.textColor, 0.2)
    }

    contentItem: ColumnLayout {
        spacing: Kirigami.Units.smallSpacing

        Item {
            id: pictureSlot
            Layout.fillWidth: true
            Layout.preferredHeight: card.pictureHeight
            visible: children.length > 0
            clip: true

            Kirigami.Icon {
                anchors { top: parent.top; right: parent.right; margins: Kirigami.Units.smallSpacing }
                z: 1
                width: Kirigami.Units.iconSizes.smallMedium
                height: width
                visible: card.selected
                source: "emblem-checked"
            }
        }

        QQC2.Label {
            Layout.fillWidth: true
            text: card.title
            font.bold: true
            wrapMode: Text.WordWrap
        }

        QQC2.Label {
            Layout.fillWidth: true
            visible: card.description.length > 0
            text: card.description
            wrapMode: Text.WordWrap
            font: Kirigami.Theme.smallFont
            opacity: 0.85
        }

        QQC2.Label {
            Layout.fillWidth: true
            visible: card.note.length > 0
            text: card.note
            wrapMode: Text.WordWrap
            font: Kirigami.Theme.smallFont
            color: card.noteIsWarning ? Kirigami.Theme.neutralTextColor : Kirigami.Theme.textColor
            opacity: card.noteIsWarning ? 1 : 0.6
        }

        Item { Layout.fillHeight: true }
    }
}
