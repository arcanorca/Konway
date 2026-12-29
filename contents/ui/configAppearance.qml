import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQuickControls
import "components"
import "lib/looks.js" as Looks
import "lib/mainConstants.js" as MainConstants

PageScroll {
    id: page

    readonly property var paletteOrder: [
        "Calm Dark", "Paper Light", "Emerald", "Amber", "Monochrome", "Catppuccin",
        "Dracula", "Tokyo Night", "Nord", "Gruvbox", "Everforest", "Rose Pine",
        "Amiga", "Ayu Dark", "Ayu Mirage", "Braun", "Casio Digital", "Classic Macintosh", "Commodore 64", "Cyberpunk", "Grayscale", "Hacker Green", "Handheld", "Kanagawa", "macOS", "Material Ocean", "Monokai", "Nintendo DS", "Night Owl", "Nixie", "Nothing", "One Dark", "Oscilloscope", "Phosphor Blue", "PlayStation 3", "Solarized Dark", "Synthwave 84", "Terminal", "ThinkPad", "UNIX Workstation", "VFD Hi-Fi", "Nintendo Wii", "Windows XP", "Zenburn",
        "Midnight", "Sakura", "Sand Dune", "Glacier"
    ]
    readonly property var palettes: MainConstants.paletteDefaults
    property bool showAllPalettes: false

    readonly property string look: Looks.normalizeStyle(cfg.cfg_visualStyle)
    readonly property var lookText: ({
        "Classic": { title: L10n.tr("Classic"), description: L10n.tr("Crisp cells in the colors you choose.") },
        "Flow": { title: L10n.tr("Flow"), description: L10n.tr("Soft shapes with colors that drift slowly across the screen.") },
        "Kilim": { title: L10n.tr("Kilim"), description: L10n.tr("Every cell is a woven knot, colored by its family.") }
    })
    readonly property var dyeNames: ({
        "Madder": L10n.trc("dark red natural dye", "Madder"),
        "Indigo": L10n.trc("dark blue natural dye", "Indigo"),
        "Wool": L10n.trc("undyed light wool", "Wool")
    })
    readonly property var patternNames: ({
        "Diamond": L10n.trc("woven pattern", "Diamonds"),
        "Comb": L10n.trc("woven pattern", "Combs"),
        "Hook": L10n.trc("woven pattern", "Hooks"),
        "Branch": L10n.trc("woven pattern", "Branches"),
        "Hexagon": L10n.trc("woven pattern", "Hexagons"),
        "Cross": L10n.trc("woven pattern", "Crosses"),
        "Dancers": L10n.trc("woven pattern", "Dancers"),
        "Star": L10n.trc("woven pattern", "Stars"),
        "Plain": L10n.trc("woven pattern", "Plain")
    })
    // An unknown name is drawn as the first pattern, so its card is the selected one.
    readonly property string kilimPattern: Looks.kilimPatterns.indexOf(cfg.cfg_kilimPattern) >= 0
        ? cfg.cfg_kilimPattern : Looks.kilimPatterns[0]

    function sameColor(a, b) {
        return Qt.colorEqual(a, b);
    }

    function paletteMatches(name) {
        const p = palettes[name];
        return !!p && sameColor(cfg.cfg_aliveColor, p.alive) && sameColor(cfg.cfg_deadColor, p.dead)
            && sameColor(cfg.cfg_backgroundColor, p.bg);
    }

    // Some palettes could share colors; the saved name decides between them.
    readonly property string activePalette: {
        if (paletteMatches(cfg.cfg_palette)) {
            return cfg.cfg_palette;
        }
        return paletteOrder.find(paletteMatches) || "";
    }

    // The first rows, always including the palette in use.
    readonly property var shownPalettes: {
        if (showAllPalettes) {
            return paletteOrder;
        }
        const first = paletteOrder.slice(0, paletteGrid.columns * 2);
        if (activePalette.length > 0 && first.indexOf(activePalette) < 0) {
            first[first.length - 1] = activePalette;
        }
        return first;
    }

    function applyPalette(name) {
        const p = palettes[name];
        cfg.cfg_palette = name;
        cfg.cfg_backgroundColor = p.bg;
        cfg.cfg_deadColor = p.dead;
        cfg.cfg_aliveColor = p.alive;
    }

    SettingGroup {
        title: L10n.tr("Look")

        GridLayout {
            Layout.fillWidth: true
            columns: page.narrow ? 1 : 3
            columnSpacing: Kirigami.Units.largeSpacing
            rowSpacing: Kirigami.Units.largeSpacing

            Repeater {
                model: Looks.styles
                delegate: ChoiceCard {
                    id: lookCard
                    required property string modelData
                    title: page.lookText[modelData].title
                    description: page.lookText[modelData].description
                    selected: page.look === modelData
                    onClicked: page.cfg.cfg_visualStyle = modelData

                    LivePreview {
                        anchors.fill: parent
                        look: lookCard.modelData
                        colorFromKin: page.cfg.cfg_flowColorSource === "Family"
                        dye: page.cfg.cfg_kilimDye
                        pattern: page.cfg.cfg_kilimPattern
                        aliveColor: page.cfg.cfg_aliveColor
                        deadColor: page.cfg.cfg_deadColor
                        groundColor: page.cfg.cfg_backgroundColor
                        cellShape: page.cfg.cfg_cellShape
                    }
                }
            }
        }

        SettingRow {
            visible: page.look === "Flow"
            title: L10n.tr("Color comes from")
            description: page.cfg.cfg_flowColorSource === "Family"
                ? L10n.tr("Each cell inherits the color of the cells it was born from, so groups stay recognizable.")
                : L10n.tr("Colors lie across the screen like light, and cells take the color of the place they are in.")

            Segmented {
                options: [
                    { id: "Place", label: L10n.trc("color comes from", "Place") },
                    { id: "Family", label: L10n.trc("color comes from", "Family") }
                ]
                current: page.cfg.cfg_flowColorSource === "Family" ? "Family" : "Place"
                onPicked: id => page.cfg.cfg_flowColorSource = id
            }
        }

        SettingRow {
            visible: page.look === "Kilim"
            title: L10n.tr("Dye")
            description: L10n.tr("The natural dye that sets the ground and yarn colors.")

            Segmented {
                options: Object.keys(Looks.kilimDyes).map(id => ({ id: id, label: page.dyeNames[id] || id }))
                current: page.cfg.cfg_kilimDye
                onPicked: id => page.cfg.cfg_kilimDye = id
            }
        }

        SettingRow {
            visible: page.look === "Kilim"
            stacked: true
            title: L10n.tr("Pattern")
            description: L10n.tr("The motif woven into the ground. It stays still while the cells live on top of it.")

            GridLayout {
                Layout.fillWidth: true
                columns: page.narrow ? 3 : (page.availableWidth < Kirigami.Units.gridUnit * 60 ? 5 : 9)
                columnSpacing: Kirigami.Units.smallSpacing
                rowSpacing: Kirigami.Units.smallSpacing

                Repeater {
                    model: Looks.kilimPatterns
                    delegate: PatternSwatch {
                        required property string modelData
                        text: page.patternNames[modelData] || modelData
                        pattern: modelData
                        dye: page.cfg.cfg_kilimDye
                        selected: page.kilimPattern === modelData
                        onClicked: page.cfg.cfg_kilimPattern = modelData
                    }
                }
            }
        }

        SwitchRow {
            visible: page.look !== "Classic"
            title: L10n.tr("Smooth changes")
            description: L10n.tr("Cells grow and fade instead of switching at once. Turn it off to save power.")
            checked: page.cfg.cfg_smoothMotion
            onToggled: on => page.cfg.cfg_smoothMotion = on
        }
    }

    SettingGroup {
        visible: page.look === "Classic"
        title: L10n.tr("Colors")

        GridLayout {
            id: paletteGrid
            Layout.fillWidth: true
            columns: page.narrow ? 3 : (page.availableWidth < Kirigami.Units.gridUnit * 42 ? 6 : 8)
            columnSpacing: Kirigami.Units.smallSpacing
            rowSpacing: Kirigami.Units.smallSpacing

            Repeater {
                model: page.shownPalettes
                delegate: PaletteSwatch {
                    required property string modelData
                    text: modelData
                    bgColor: page.palettes[modelData].bg
                    deadColor: page.palettes[modelData].dead
                    aliveColor: page.palettes[modelData].alive
                    selected: page.activePalette === modelData
                    onClicked: page.applyPalette(modelData)
                }
            }
        }

        QQC2.Button {
            Layout.alignment: Qt.AlignHCenter
            flat: true
            text: page.showAllPalettes ? L10n.tr("Show Fewer") : L10n.tr("Show All %1 Palettes", page.paletteOrder.length)
            icon.name: page.showAllPalettes ? "arrow-up" : "arrow-down"
            onClicked: page.showAllPalettes = !page.showAllPalettes
        }

        SettingRow {
            title: L10n.tr("Your own colors")
            description: page.activePalette.length > 0
                ? L10n.tr("Change any of the three to make your own palette.")
                : L10n.tr("You are using your own palette.")

            Repeater {
                model: [
                    { key: "cfg_aliveColor", label: L10n.tr("Living"), dialogTitle: L10n.tr("Color of living cells") },
                    { key: "cfg_deadColor", label: L10n.tr("Empty"), dialogTitle: L10n.tr("Color of empty cells") },
                    { key: "cfg_backgroundColor", label: L10n.tr("Ground"), dialogTitle: L10n.tr("Color behind the cells") }
                ]
                delegate: ColumnLayout {
                    id: colorChoice
                    required property var modelData
                    spacing: 0

                    KQuickControls.ColorButton {
                        id: colorButton
                        Layout.alignment: Qt.AlignHCenter
                        dialogTitle: colorChoice.modelData.dialogTitle
                        showAlphaChannel: false
                        color: page.cfg[colorChoice.modelData.key]
                        Accessible.name: dialogTitle
                        onAccepted: {
                            page.cfg[colorChoice.modelData.key] = color;
                            // The dialog replaced the binding; restore it so palettes show up here.
                            color = Qt.binding(() => page.cfg[colorChoice.modelData.key]);
                        }
                    }
                    QQC2.Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: colorChoice.modelData.label
                        font: Kirigami.Theme.smallFont
                    }
                }
            }
        }
    }

    SettingGroup {
        title: L10n.tr("Cells")

        SliderRow {
            title: L10n.tr("Cell size")
            description: L10n.tr("Large cells look bold and calm. Small ones leave room for bigger patterns but need more power.")
            from: 2
            to: 32
            stepSize: 1
            value: page.cfg.cfg_cellSize
            formatter: v => L10n.trc("size in pixels", "%1 px", Math.round(v))
            fromLabel: L10n.trc("cell size", "Tiny")
            toLabel: L10n.trc("cell size", "Large")
            onValueEdited: v => page.cfg.cfg_cellSize = Math.round(v)
        }

        SettingRow {
            visible: page.look === "Classic"
            title: L10n.tr("Shape")

            Segmented {
                options: [
                    { id: "Square", label: L10n.tr("Squares") },
                    { id: "Circle", label: L10n.tr("Dots") },
                    { id: "Go Board", label: L10n.tr("Dots on a Grid") }
                ]
                current: page.cfg.cfg_cellShape
                onPicked: id => page.cfg.cfg_cellShape = id
            }
        }

        SwitchRow {
            visible: page.look === "Classic"
            title: L10n.tr("Leave a trail")
            description: L10n.tr("Cells fade away when they die instead of vanishing.")
            checked: page.cfg.cfg_dyingFadeEnabled
            onToggled: on => page.cfg.cfg_dyingFadeEnabled = on
        }

        SliderRow {
            visible: page.look === "Classic" && page.cfg.cfg_dyingFadeEnabled
            title: L10n.tr("Trail length")
            from: 1
            to: 8
            stepSize: 1
            value: page.cfg.cfg_dyingFadeTicks
            formatter: v => L10n.trp("%1 step", "%1 steps", Math.round(v))
            onValueEdited: v => page.cfg.cfg_dyingFadeTicks = Math.round(v)
        }
    }
}
