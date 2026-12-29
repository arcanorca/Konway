import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "../lib/looks.js" as Looks

// Chip for one ground pattern of Kilim, drawn in the colors of the dye in use.
QQC2.AbstractButton {
    id: swatch

    property string pattern: "Diamond"
    property string dye: "Madder"
    property bool selected: false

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
            Layout.preferredHeight: Kirigami.Units.gridUnit * 4
            color: Looks.dyeSet(swatch.dye).ground

            ShaderEffect {
                // Whole stitches of 2 pixels, so that none is wider than its neighbor.
                anchors.centerIn: parent
                width: Math.floor(parent.width / 2) * 2
                height: Math.floor(parent.height / 2) * 2

                property var motifTexture: Image {
                    visible: false
                    smooth: false
                    source: {
                        const file = Looks.patternFile(swatch.pattern);
                        return file ? Qt.resolvedUrl("../../textures/" + file) : "";
                    }
                }
                property vector2d motifSize: motifTexture.status === Image.Ready
                    ? Qt.vector2d(motifTexture.sourceSize.width, motifTexture.sourceSize.height)
                    : Qt.vector2d(0, 0)
                property vector2d stitches: Qt.vector2d(width / 2, height / 2)
                property color groundColor: Looks.dyeSet(swatch.dye).ground
                property color inkColor: Looks.dyeSet(swatch.dye).yarns[0]
                fragmentShader: Qt.resolvedUrl("../../shaders/motif.frag.qsb")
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
