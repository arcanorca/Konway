import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Slider with its current value in words. `valueEdited` fires only on user input, so
// bindings to the config value are never broken.
SettingRow {
    id: row

    property real from: 0
    property real to: 1
    property real stepSize: 0.05
    property real value: 0
    // function(value) -> string
    property var formatter: v => i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "percentage", "%1%", Math.round(v * 100))
    property string fromLabel: ""
    property string toLabel: ""

    signal valueEdited(real newValue)

    stacked: true

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.largeSpacing

            QQC2.Slider {
                id: slider
                Layout.fillWidth: true
                from: row.from
                to: row.to
                stepSize: row.stepSize
                snapMode: QQC2.Slider.SnapAlways
                // Scrolling the page must not change settings on the way. KDE's style adds
                // wheel handling of its own in a MouseArea, which has to go too.
                wheelEnabled: false
                Component.onCompleted: {
                    const parts = background ? background.children : [];
                    for (let i = 0; i < parts.length; ++i) {
                        if (parts[i].wheelDelta !== undefined) {
                            parts[i].enabled = false;
                        }
                    }
                }
                value: row.value
                Accessible.name: row.title
                Accessible.description: valueLabel.text
                onMoved: {
                    row.valueEdited(value);
                    value = Qt.binding(() => row.value);
                }
            }

            QQC2.Label {
                id: valueLabel
                Layout.preferredWidth: Kirigami.Units.gridUnit * 7
                text: row.formatter(row.value)
                elide: Text.ElideRight
                font.bold: true
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.rightMargin: Kirigami.Units.gridUnit * 7 + Kirigami.Units.largeSpacing
            visible: row.fromLabel.length > 0

            QQC2.Label {
                text: row.fromLabel
                font: Kirigami.Theme.smallFont
                opacity: 0.75
            }
            Item { Layout.fillWidth: true }
            QQC2.Label {
                text: row.toLabel
                font: Kirigami.Theme.smallFont
                opacity: 0.75
            }
        }
    }
}
