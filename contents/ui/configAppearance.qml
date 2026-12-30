import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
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
    // Own colors of Classic: open as soon as they differ from every palette, or on request.
    readonly property bool ownPalette: cfg.ownPaletteOpen || activePalette.length === 0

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
        // The last place is for the user's own colors.
        const first = paletteOrder.slice(0, paletteGrid.columns * 2 - 1);
        if (activePalette.length > 0 && first.indexOf(activePalette) < 0) {
            first[first.length - 1] = activePalette;
        }
        return first;
    }

    function applyPalette(name) {
        const p = palettes[name];
        cfg.ownPaletteOpen = false;
        cfg.cfg_palette = name;
        cfg.cfg_backgroundColor = p.bg;
        cfg.cfg_deadColor = p.dead;
        cfg.cfg_aliveColor = p.alive;
    }

    readonly property string groundName: L10n.tr("Ground")

    // The colors that the look draws with now, ground first.
    readonly property var kilimColors: {
        const set = Looks.dyeSet(cfg.kilimDye);
        return [set.ground].concat(set.yarns);
    }
    readonly property var flowColors: {
        const set = Looks.flowSet(cfg.flowPalette) || Looks.aurora;
        return [set.ground].concat(set.lights);
    }

    // Own colors start as those in use, and are kept when a ready-made set is chosen again.
    function useOwn(nameKey, colorsKey, colors) {
        if (Looks.colorList(cfg[colorsKey], colors.length) === null) {
            cfg[colorsKey] = Looks.joinColors(colors);
        }
        cfg[nameKey] = Looks.CUSTOM;
    }

    function withColor(colors, index, code) {
        const changed = colors.slice();
        changed[index] = code;
        return Looks.joinColors(changed);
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
                        flowPalette: page.cfg.flowPalette
                        dye: page.cfg.kilimDye
                        pattern: page.cfg.cfg_kilimPattern
                        aliveColor: page.cfg.cfg_aliveColor
                        deadColor: page.cfg.cfg_deadColor
                        groundColor: page.cfg.cfg_backgroundColor
                        cellShape: page.cfg.cfg_cellShape
                    }
                }
            }
        }
    }

    SettingGroup {
        title: L10n.tr("Colors")

        GridLayout {
            id: paletteGrid
            visible: page.look === "Classic"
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
                    selected: !page.ownPalette && page.activePalette === modelData
                    onClicked: page.applyPalette(modelData)
                }
            }

            PaletteSwatch {
                text: L10n.tr("Custom")
                bgColor: page.cfg.cfg_backgroundColor
                deadColor: page.cfg.cfg_deadColor
                aliveColor: page.cfg.cfg_aliveColor
                selected: page.ownPalette
                onClicked: page.cfg.ownPaletteOpen = true
            }
        }

        QQC2.Button {
            visible: page.look === "Classic"
            Layout.alignment: Qt.AlignHCenter
            flat: true
            text: page.showAllPalettes ? L10n.tr("Show Fewer") : L10n.tr("Show All %1 Palettes", page.paletteOrder.length)
            icon.name: page.showAllPalettes ? "arrow-up" : "arrow-down"
            onClicked: page.showAllPalettes = !page.showAllPalettes
        }

        GridLayout {
            visible: page.look === "Flow"
            Layout.fillWidth: true
            columns: page.narrow ? 3 : 6
            columnSpacing: Kirigami.Units.smallSpacing
            rowSpacing: Kirigami.Units.smallSpacing

            Repeater {
                model: Object.keys(Looks.flowPalettes)
                delegate: PaletteSwatch {
                    required property string modelData
                    readonly property var set: Looks.flowPalettes[modelData] || Looks.aurora
                    text: modelData
                    bgColor: set.ground
                    colors: set.lights
                    selected: page.cfg.cfg_flowPalette === modelData
                    onClicked: page.cfg.cfg_flowPalette = modelData
                }
            }

            PaletteSwatch {
                readonly property var own: Looks.colorList(page.cfg.cfg_flowColors, page.flowColors.length) || page.flowColors
                text: L10n.tr("Custom")
                bgColor: own[0]
                colors: own.slice(1)
                selected: page.cfg.cfg_flowPalette === Looks.CUSTOM
                onClicked: page.useOwn("cfg_flowPalette", "cfg_flowColors", page.flowColors)
            }
        }

        GridLayout {
            visible: page.look === "Kilim"
            Layout.fillWidth: true
            columns: page.narrow ? 2 : 4
            columnSpacing: Kirigami.Units.smallSpacing
            rowSpacing: Kirigami.Units.smallSpacing

            Repeater {
                model: Object.keys(Looks.kilimDyes)
                delegate: PaletteSwatch {
                    required property string modelData
                    readonly property var set: Looks.kilimDyes[modelData]
                    text: page.dyeNames[modelData] || modelData
                    bgColor: set.ground
                    colors: set.yarns
                    dots: false
                    selected: page.cfg.cfg_kilimDye === modelData
                    onClicked: page.cfg.cfg_kilimDye = modelData
                }
            }

            PaletteSwatch {
                readonly property var own: Looks.colorList(page.cfg.cfg_kilimColors, page.kilimColors.length) || page.kilimColors
                text: L10n.tr("Custom")
                bgColor: own[0]
                colors: own.slice(1)
                dots: false
                selected: page.cfg.cfg_kilimDye === Looks.CUSTOM
                onClicked: page.useOwn("cfg_kilimDye", "cfg_kilimColors", page.kilimColors)
            }
        }

        SettingRow {
            visible: page.look === "Classic" ? page.ownPalette
                : (page.look === "Flow" ? page.cfg.cfg_flowPalette : page.cfg.cfg_kilimDye) === Looks.CUSTOM
            stacked: true
            title: L10n.tr("Your own colors")
            description: L10n.tr("Click a color, or type its hex code.")

            ColorWells {
                visible: page.look === "Classic"
                names: [L10n.tr("Living"), L10n.tr("Empty"), page.groundName]
                colors: [page.cfg.cfg_aliveColor, page.cfg.cfg_deadColor, page.cfg.cfg_backgroundColor]
                onEdited: (index, code) => {
                    page.cfg.ownPaletteOpen = true;
                    page.cfg[["cfg_aliveColor", "cfg_deadColor", "cfg_backgroundColor"][index]] = code;
                }
            }

            ColorWells {
                visible: page.look === "Flow"
                names: [page.groundName].concat([1, 2, 3, 4].map(n => L10n.tr("Color %1", n)))
                colors: page.flowColors
                onEdited: (index, code) => page.cfg.cfg_flowColors = page.withColor(page.flowColors, index, code)
            }

            ColorWells {
                visible: page.look === "Kilim"
                names: [page.groundName].concat([1, 2, 3, 4, 5].map(n => L10n.tr("Color %1", n)))
                colors: page.kilimColors
                onEdited: (index, code) => page.cfg.cfg_kilimColors = page.withColor(page.kilimColors, index, code)
            }
        }

        SettingRow {
            // Rival families always wear their own colors.
            visible: page.look === "Flow" && !page.cfg.rule.families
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

        FamilyColors {
            visible: page.cfg.rule.families
            cfg: page.cfg
        }
    }

    SettingGroup {
        visible: page.look === "Kilim"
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
                    dye: page.cfg.kilimDye
                    selected: page.kilimPattern === modelData
                    onClicked: page.cfg.cfg_kilimPattern = modelData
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

        SwitchRow {
            visible: page.look !== "Classic"
            title: L10n.tr("Smooth changes")
            description: L10n.tr("Cells grow and fade instead of switching at once. Turn it off to save power.")
            checked: page.cfg.cfg_smoothMotion
            onToggled: on => page.cfg.cfg_smoothMotion = on
        }
    }
}
