import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQuickControls
import "../lib/looks.js" as Looks

// Colors to choose, side by side: each opens the color dialog or takes a hex code.
Flow {
    id: wells

    property var names: []
    property var colors: []

    signal edited(int index, string code)

    Layout.fillWidth: true
    spacing: Kirigami.Units.largeSpacing

    Repeater {
        // A number, so that a new color does not replace the field someone is typing in.
        model: wells.names.length
        delegate: ColumnLayout {
            id: well
            required property int index
            readonly property string name: wells.names[index] || ""
            readonly property string code: Looks.hexCode(wells.colors[index] || "#000000")

            width: Kirigami.Units.gridUnit * 5.5
            spacing: Kirigami.Units.smallSpacing

            QQC2.Label {
                Layout.fillWidth: true
                text: well.name
                elide: Text.ElideRight
                font: Kirigami.Theme.smallFont
            }

            KQuickControls.ColorButton {
                Layout.fillWidth: true
                dialogTitle: well.name
                showAlphaChannel: false
                color: well.code
                Accessible.name: well.name
                onAccepted: {
                    wells.edited(well.index, Looks.hexCode(color));
                    // The dialog replaced the binding; restore it so palettes show up here.
                    color = Qt.binding(() => well.code);
                }
            }

            QQC2.TextField {
                Layout.fillWidth: true
                text: well.code
                font.family: "monospace"
                maximumLength: 7
                inputMethodHints: Qt.ImhNoPredictiveText | Qt.ImhPreferUppercase
                validator: RegularExpressionValidator { regularExpression: /#?[0-9A-Fa-f]{0,6}/ }
                Accessible.name: well.name
                // Three digits are a color too, but may still become six.
                onTextEdited: {
                    if (text.replace("#", "").length === 6) {
                        wells.edited(well.index, Looks.hexCode(text));
                    }
                }
                onEditingFinished: {
                    const typed = Looks.hexCode(text);
                    if (typed.length > 0 && typed !== well.code) {
                        wells.edited(well.index, typed);
                    }
                    text = Qt.binding(() => well.code);
                }
            }
        }
    }
}
