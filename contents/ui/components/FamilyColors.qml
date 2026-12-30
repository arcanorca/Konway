import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "../lib/looks.js" as Looks

// Colors of the three rival families. Shown on the Look tab and beside the rules that have them.
ColumnLayout {
    id: row

    property var cfg
    readonly property bool own: Looks.colorList(cfg.cfg_familyColors, 3) !== null

    Layout.fillWidth: true
    spacing: Kirigami.Units.smallSpacing

    SettingRow {
        title: L10n.tr("Family colors")
        description: row.own ? L10n.tr("Click a color, or type its hex code.")
            : L10n.tr("The three families take colors that fit the look.")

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
}
