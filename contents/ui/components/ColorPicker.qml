import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQuickControls
import "../lib/looks.js" as Looks

// Small picker beside the color it changes: strength and brightness in the field, the hue
// below it, a hex code, and the color dialog of the system for everything else.
QQC2.Popup {
    id: picker

    property string title: ""
    // The color as it is saved now.
    property string code: "#000000"

    signal edited(string code)

    // Kept apart from the color, because greys and black do not remember their hue.
    property real hue: 0
    property real strength: 0
    property real brightness: 0

    function read(from) {
        const c = Qt.color(from);
        if (c.hsvHue >= 0) {
            hue = c.hsvHue;
        }
        strength = c.hsvSaturation;
        brightness = c.hsvValue;
    }

    function openWith(from) {
        hue = 0;
        read(from);
        open();
        codeField.forceActiveFocus();
        codeField.selectAll();
    }

    function pick() {
        edited(Looks.hexCode(Qt.hsva(hue, strength, brightness, 1)));
    }

    function take(typed) {
        read(typed);
        edited(typed);
    }

    y: parent ? parent.height + Kirigami.Units.smallSpacing : 0
    // Stays inside the window, wherever the color is.
    margins: Kirigami.Units.smallSpacing
    padding: Kirigami.Units.largeSpacing
    focus: true

    contentItem: ColumnLayout {
        spacing: Kirigami.Units.smallSpacing

        QQC2.Label {
            Layout.fillWidth: true
            text: picker.title
            elide: Text.ElideRight
            font.bold: true
        }

        Rectangle {
            id: field
            Layout.preferredWidth: Kirigami.Units.gridUnit * 11
            Layout.preferredHeight: Kirigami.Units.gridUnit * 5
            // The picture runs from grey on the left to the full color, in every language.
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "white" }
                GradientStop { position: 1; color: Qt.hsva(picker.hue, 1, 1, 1) }
            }

            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0; color: "transparent" }
                    GradientStop { position: 1; color: "black" }
                }
            }

            Rectangle {
                x: picker.strength * field.width - width / 2
                y: (1 - picker.brightness) * field.height - height / 2
                width: Math.round(Kirigami.Units.gridUnit * 0.7)
                height: width
                radius: width / 2
                color: picker.code
                border.width: 2
                border.color: picker.brightness > 0.6 && picker.strength < 0.6 ? "black" : "white"
            }

            MouseArea {
                anchors.fill: parent
                preventStealing: true
                function choose(mouse) {
                    picker.strength = Math.max(0, Math.min(1, mouse.x / width));
                    picker.brightness = 1 - Math.max(0, Math.min(1, mouse.y / height));
                    picker.pick();
                }
                onPressed: mouse => choose(mouse)
                onPositionChanged: mouse => choose(mouse)
            }
        }

        Rectangle {
            id: hues
            Layout.fillWidth: true
            Layout.preferredHeight: Math.round(Kirigami.Units.gridUnit * 0.8)
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "#FF0000" }
                GradientStop { position: 1 / 6; color: "#FFFF00" }
                GradientStop { position: 2 / 6; color: "#00FF00" }
                GradientStop { position: 3 / 6; color: "#00FFFF" }
                GradientStop { position: 4 / 6; color: "#0000FF" }
                GradientStop { position: 5 / 6; color: "#FF00FF" }
                GradientStop { position: 1; color: "#FF0000" }
            }

            Rectangle {
                x: picker.hue * hues.width - width / 2
                y: -2
                width: 6
                height: hues.height + 4
                radius: 3
                color: Qt.hsva(picker.hue, 1, 1, 1)
                border.width: 2
                border.color: "white"
            }

            MouseArea {
                anchors.fill: parent
                preventStealing: true
                function choose(mouse) {
                    // The right end is red again, but must not jump back to the left.
                    picker.hue = Math.max(0, Math.min(0.9999, mouse.x / width));
                    picker.pick();
                }
                onPressed: mouse => choose(mouse)
                onPositionChanged: mouse => choose(mouse)
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            QQC2.TextField {
                id: codeField
                Layout.fillWidth: true
                Layout.preferredWidth: Kirigami.Units.gridUnit * 5
                text: picker.code
                font.family: "monospace"
                maximumLength: 7
                inputMethodHints: Qt.ImhNoPredictiveText | Qt.ImhPreferUppercase
                validator: RegularExpressionValidator { regularExpression: /#?[0-9A-Fa-f]{0,6}/ }
                Accessible.name: picker.title
                // Three digits are a color too, but may still become six.
                onTextEdited: {
                    if (text.replace("#", "").length === 6) {
                        picker.take(Looks.hexCode(text));
                    }
                }
                onEditingFinished: {
                    const typed = Looks.hexCode(text);
                    if (typed.length > 0 && typed !== picker.code) {
                        picker.take(typed);
                    }
                    text = Qt.binding(() => picker.code);
                }
            }

            KQuickControls.ColorButton {
                dialogTitle: picker.title
                showAlphaChannel: false
                color: picker.code
                Accessible.name: picker.title
                onAccepted: {
                    picker.take(Looks.hexCode(color));
                    // The dialog replaced the binding.
                    color = Qt.binding(() => picker.code);
                }
            }
        }
    }
}
