import QtQuick
import "../lib/looks.js" as Looks

// Colors of the three rival families. Shown on the Look tab and beside the rules that have them.
SettingRow {
    id: row

    property var cfg
    readonly property bool own: Looks.colorList(cfg.cfg_familyColors, 3) !== null

    title: L10n.tr("Family colors")
    description: row.own ? L10n.tr("Click a color, or type its hex code.")
        : L10n.tr("The three families take colors that fit the look.")

    ColorWells {
        visible: row.own
        names: [1, 2, 3].map(n => L10n.tr("Family %1", n))
        colors: row.cfg.familyColors
        onEdited: (index, code) => {
            const colors = row.cfg.familyColors.slice();
            colors[index] = code;
            row.cfg.cfg_familyColors = Looks.joinColors(colors);
        }
    }

    Segmented {
        options: [
            { id: "auto", label: L10n.tr("Automatic") },
            { id: "own", label: L10n.tr("Custom") }
        ]
        current: row.own ? "own" : "auto"
        onPicked: id => {
            if (id === current) {
                return;
            }
            if (id === "own") {
                row.cfg.cfg_familyColors = row.cfg.lastFamilyColors || Looks.joinColors(row.cfg.familyColors);
            } else {
                row.cfg.lastFamilyColors = row.cfg.cfg_familyColors;
                row.cfg.cfg_familyColors = "";
            }
        }
    }
}
