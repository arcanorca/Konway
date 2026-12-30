import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "../lib/looks.js" as Looks

// The palettes of Flow or Kilim: that of the system, two rows of ready-made ones with a
// button for the rest, and the user's own at the end.
ColumnLayout {
    id: grid

    property string look: "Flow"
    property string current: ""
    // Translated names, for the few palettes that have one.
    property var names: ({})
    property string systemColors: ""
    // Ground and colors.
    property var ownColors: []
    property bool narrow: false
    property bool showAll: false

    signal picked(string name)
    signal ownPicked()

    readonly property bool kilim: look === "Kilim"
    readonly property var order: kilim ? Looks.kilimDyes : Looks.flowPalettes
    // Two rows, less the places of the system and of the user's own colors.
    readonly property int places: cells.columns * 2 - 2
    // The first rows, always including the palette in use.
    readonly property var shown: {
        if (showAll) {
            return order;
        }
        const first = order.slice(0, places);
        if (order.indexOf(current) >= first.length) {
            first[first.length - 1] = current;
        }
        return first;
    }

    function colorsOf(palette) {
        if (kilim) {
            const set = Looks.dyeSet(palette);
            return [set.ground].concat(set.yarns);
        }
        const set = Looks.flowSet(palette) || Looks.aurora;
        return [set.ground].concat(set.lights);
    }

    Layout.fillWidth: true
    spacing: Kirigami.Units.smallSpacing

    GridLayout {
        id: cells
        Layout.fillWidth: true
        columns: grid.narrow ? 3 : (grid.width < Kirigami.Units.gridUnit * 40 ? 6 : 8)
        columnSpacing: Kirigami.Units.smallSpacing
        rowSpacing: Kirigami.Units.smallSpacing

        PaletteSwatch {
            readonly property var set: grid.colorsOf(grid.systemColors)
            text: L10n.trc("palette that follows the colors of the desktop", "System")
            bgColor: set[0]
            colors: set.slice(1)
            dots: !grid.kilim
            selected: grid.current === Looks.SYSTEM
            onClicked: grid.picked(Looks.SYSTEM)
        }

        Repeater {
            model: grid.shown
            delegate: PaletteSwatch {
                required property string modelData
                readonly property var set: grid.colorsOf(modelData)
                text: grid.names[modelData] || modelData
                bgColor: set[0]
                colors: set.slice(1)
                dots: !grid.kilim
                selected: grid.current === modelData
                onClicked: grid.picked(modelData)
            }
        }

        PaletteSwatch {
            text: L10n.tr("Custom")
            bgColor: grid.ownColors[0]
            colors: grid.ownColors.slice(1)
            dots: !grid.kilim
            selected: grid.current === Looks.CUSTOM
            onClicked: grid.ownPicked()
        }
    }

    QQC2.Button {
        visible: grid.order.length > grid.places
        Layout.alignment: Qt.AlignHCenter
        flat: true
        text: grid.showAll ? L10n.tr("Show Fewer") : L10n.tr("Show All %1 Palettes", grid.order.length + 1)
        icon.name: grid.showAll ? "arrow-up" : "arrow-down"
        onClicked: grid.showAll = !grid.showAll
    }
}
