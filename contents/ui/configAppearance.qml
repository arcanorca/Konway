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
        "Classic": { title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Classic"), description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Crisp cells in the colors you choose.") },
        "Flow": { title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Flow"), description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Soft shapes with colors that drift slowly across the screen.") },
        "Kilim": { title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Kilim"), description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Every cell is a woven knot, colored by its family.") }
    })
    readonly property var dyeNames: ({
        "Madder": i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "dark red natural dye", "Madder"),
        "Indigo": i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "dark blue natural dye", "Indigo"),
        "Wool": i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "undyed light wool", "Wool")
    })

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
        title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Look")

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
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Color comes from")
            description: page.cfg.cfg_flowColorSource === "Family"
                ? i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Each cell inherits the color of the cells it was born from, so groups stay recognizable.")
                : i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Colors lie across the screen like light, and cells take the color of the place they are in.")

            Segmented {
                options: [
                    { id: "Place", label: i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "color comes from", "Place") },
                    { id: "Family", label: i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "color comes from", "Family") }
                ]
                current: page.cfg.cfg_flowColorSource === "Family" ? "Family" : "Place"
                onPicked: id => page.cfg.cfg_flowColorSource = id
            }
        }

        SettingRow {
            visible: page.look === "Kilim"
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Dye")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "The natural dye that sets the ground and yarn colors.")

            Segmented {
                options: Object.keys(Looks.kilimDyes).map(id => ({ id: id, label: page.dyeNames[id] || id }))
                current: page.cfg.cfg_kilimDye
                onPicked: id => page.cfg.cfg_kilimDye = id
            }
        }

        SwitchRow {
            visible: page.look !== "Classic"
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Smooth changes")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Cells grow and fade instead of switching at once. Turn it off to save power.")
            checked: page.cfg.cfg_smoothMotion
            onToggled: on => page.cfg.cfg_smoothMotion = on
        }
    }

    SettingGroup {
        visible: page.look === "Classic"
        title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Colors")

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
            text: page.showAllPalettes ? i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Show Fewer") : i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Show All %1 Palettes", page.paletteOrder.length)
            icon.name: page.showAllPalettes ? "arrow-up" : "arrow-down"
            onClicked: page.showAllPalettes = !page.showAllPalettes
        }

        SettingRow {
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Your own colors")
            description: page.activePalette.length > 0
                ? i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Change any of the three to make your own palette.")
                : i18nd("plasma_wallpaper_com.github.arcanorca.konway", "You are using your own palette.")

            Repeater {
                model: [
                    { key: "cfg_aliveColor", label: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Living"), dialogTitle: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Color of living cells") },
                    { key: "cfg_deadColor", label: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Empty"), dialogTitle: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Color of empty cells") },
                    { key: "cfg_backgroundColor", label: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Ground"), dialogTitle: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Color behind the cells") }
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
        title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Cells")

        SliderRow {
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Cell size")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Large cells look bold and calm. Small ones leave room for bigger patterns but need more power.")
            from: 2
            to: 32
            stepSize: 1
            value: page.cfg.cfg_cellSize
            formatter: v => i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "size in pixels", "%1 px", Math.round(v))
            fromLabel: i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "cell size", "Tiny")
            toLabel: i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "cell size", "Large")
            onValueEdited: v => page.cfg.cfg_cellSize = Math.round(v)
        }

        SettingRow {
            visible: page.look === "Classic"
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Shape")

            Segmented {
                options: [
                    { id: "Square", label: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Squares") },
                    { id: "Circle", label: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Dots") },
                    { id: "Go Board", label: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Dots on a Grid") }
                ]
                current: page.cfg.cfg_cellShape
                onPicked: id => page.cfg.cfg_cellShape = id
            }
        }

        SwitchRow {
            visible: page.look === "Classic"
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Leave a trail")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Cells fade away when they die instead of vanishing.")
            checked: page.cfg.cfg_dyingFadeEnabled
            onToggled: on => page.cfg.cfg_dyingFadeEnabled = on
        }

        SliderRow {
            visible: page.look === "Classic" && page.cfg.cfg_dyingFadeEnabled
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Trail length")
            from: 1
            to: 8
            stepSize: 1
            value: page.cfg.cfg_dyingFadeTicks
            formatter: v => i18ndp("plasma_wallpaper_com.github.arcanorca.konway", "%1 step", "%1 steps", Math.round(v))
            onValueEdited: v => page.cfg.cfg_dyingFadeTicks = Math.round(v)
        }
    }
}
