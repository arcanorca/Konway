import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Single-choice button strip. Selection is a pure function of `current`, so it
// stays correct when the value is changed from elsewhere (profiles, reset).
RowLayout {
    id: seg

    // [{ "id": "a", "label": "A" }]
    property var options: []
    property string current: ""

    signal picked(string id)

    spacing: Kirigami.Units.smallSpacing

    Repeater {
        model: seg.options
        delegate: QQC2.AbstractButton {
            id: option
            required property var modelData
            readonly property bool selected: seg.current === modelData.id

            text: modelData.label
            leftPadding: Kirigami.Units.largeSpacing
            rightPadding: Kirigami.Units.largeSpacing
            topPadding: Kirigami.Units.smallSpacing
            bottomPadding: Kirigami.Units.smallSpacing
            hoverEnabled: true
            focusPolicy: Qt.StrongFocus
            Accessible.role: Accessible.RadioButton
            Accessible.checkable: true
            Accessible.checked: selected
            onClicked: seg.picked(modelData.id)

            background: Rectangle {
                radius: 5
                color: option.selected
                    ? Qt.alpha(Kirigami.Theme.highlightColor, 0.18)
                    : (option.hovered ? Qt.alpha(Kirigami.Theme.textColor, 0.07) : "transparent")
                border.width: option.selected || option.visualFocus ? 2 : 1
                border.color: option.selected || option.visualFocus
                    ? Kirigami.Theme.highlightColor : Qt.alpha(Kirigami.Theme.textColor, 0.25)
            }

            contentItem: QQC2.Label {
                text: option.text
                font.bold: option.selected
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }
}
