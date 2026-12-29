import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "components"
import "lib/rules.js" as Rules
import "lib/startup.js" as Startup
import "../patterns/patternData.js" as PatternData

PageScroll {
    id: page

    readonly property bool adaptive: cfg.cfg_injectionStyle !== "Classic"
    readonly property bool classicRule: cfg.ruleMasks.normalized === Rules.LIFE
    readonly property var categoryIds: ["gliders", "spaceships", "methuselahs", "oscillators", "guns", "still_lifes"]
    readonly property var categoryNames: ({
        "gliders": i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Gliders"),
        "spaceships": i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Spaceships"),
        "methuselahs": i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Growth seeds"),
        "oscillators": i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Blinkers"),
        "guns": i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Glider guns"),
        "still_lifes": i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Still shapes")
    })

    // What the current style really uses. Adaptive treats all travelers as one kind,
    // plants a gun only when a world starts, and never adds blinkers or still shapes.
    readonly property var patternKinds: adaptive ? [
        { ids: ["gliders", "spaceships"], sample: "glider", columns: 30, title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Travelers"), description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Small shapes that cross the screen.") },
        { ids: ["methuselahs"], sample: "rpentomino", columns: 40, title: categoryNames.methuselahs, description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "A few cells that grow into a crowd.") },
        { ids: ["guns"], sample: "gosperglidergun", columns: 44, title: categoryNames.guns, description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "One may appear when a world starts, firing gliders.") }
    ] : [
        { ids: ["gliders"], sample: "glider", columns: 30, title: categoryNames.gliders, description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Small shapes that cross the screen.") },
        { ids: ["spaceships"], sample: "lwss", columns: 34, title: categoryNames.spaceships, description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Larger travelers.") },
        { ids: ["methuselahs"], sample: "rpentomino", columns: 40, title: categoryNames.methuselahs, description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "A few cells that grow into a crowd.") },
        { ids: ["oscillators"], sample: "pulsar", columns: 52, title: categoryNames.oscillators, description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Stay in place and pulse.") },
        { ids: ["guns"], sample: "gosperglidergun", columns: 44, title: categoryNames.guns, description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Fire gliders without end.") },
        { ids: ["still_lifes"], sample: "beehive", columns: 24, title: categoryNames.still_lifes, description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Quiet shapes that never change.") }
    ]

    property string searchText: ""
    property string categoryFilter: ""
    readonly property var allPatterns: PatternData.patternIndex.patterns.slice().sort((a, b) => a.name.localeCompare(b.name))
    readonly property var visiblePatterns: allPatterns.filter(p =>
        (categoryFilter.length === 0 || p.category === categoryFilter)
        && p.name.toLowerCase().includes(searchText.trim().toLowerCase()))

    function cellsOf(patternId) {
        const pattern = PatternData.patternCellsById[patternId];
        return pattern ? pattern.cells : [];
    }

    function enabledCategories() {
        return cfg.cfg_enabledCategories.split(",").map(s => s.trim()).filter(s => s.length > 0);
    }

    function kindEnabled(ids) {
        const enabled = enabledCategories();
        return ids.some(id => enabled.includes(id));
    }

    function setKindEnabled(ids, on) {
        const others = enabledCategories().filter(id => !ids.includes(id));
        cfg.cfg_enabledCategories = (on ? others.concat(ids) : others).join(",");
    }

    function livelinessName(v) {
        if (v < 0.15) {
            return i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Very quiet");
        }
        if (v < 0.40) {
            return i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Calm");
        }
        if (v < 0.65) {
            return i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Moderate");
        }
        return v < 0.85 ? i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Busy") : i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Very busy");
    }

    SettingGroup {
        title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Pace")

        SliderRow {
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Speed")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "How often the world takes a step. 1 to 3 is relaxing, above 6 is lively.")
            from: 1
            to: 20
            stepSize: 1
            value: page.cfg.cfg_tps
            formatter: v => i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "simulation steps per second", "%1 per second", Math.round(v))
            fromLabel: i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "speed", "Slow")
            toLabel: i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "speed", "Fast")
            onValueEdited: v => page.cfg.cfg_tps = Math.round(v)
        }
    }

    SettingGroup {
        title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Keeping the world alive")

        SwitchRow {
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Add new life")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Left alone, every world calms down in the end. Konway can add new cells to keep it going.")
            checked: page.cfg.cfg_autoInject
            onToggled: on => page.cfg.cfg_autoInject = on
        }

        SliderRow {
            visible: page.cfg.cfg_autoInject && page.adaptive
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "How much")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Higher values refill quiet areas sooner.")
            stepSize: 0.05
            value: page.cfg.cfg_liveliness
            formatter: v => page.livelinessName(v)
            fromLabel: i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "amount of new life", "Quiet")
            toLabel: i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "amount of new life", "Busy")
            onValueEdited: v => page.cfg.cfg_liveliness = v
        }

        SettingRow {
            visible: page.cfg.cfg_autoInject
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Where")
            description: page.adaptive
                ? i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Konway looks for areas that have gone quiet and adds life there.")
                : i18nd("plasma_wallpaper_com.github.arcanorca.konway", "New cells arrive at random places on a timer, as in older versions of Konway.")

            Segmented {
                options: [
                    { id: "Adaptive", label: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Quiet Areas") },
                    { id: "Classic", label: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Anywhere") }
                ]
                current: page.adaptive ? "Adaptive" : "Classic"
                onPicked: id => page.cfg.cfg_injectionStyle = id
            }
        }

        SliderRow {
            visible: page.cfg.cfg_autoInject && !page.adaptive
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Check every")
            from: 500
            to: 12000
            stepSize: 500
            value: page.cfg.cfg_injectIntervalMs
            formatter: v => i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "seconds", "%1 s", (v / 1000).toLocaleString(Qt.locale(), "f", 1))
            onValueEdited: v => page.cfg.cfg_injectIntervalMs = Math.round(v)
        }

        SliderRow {
            visible: page.cfg.cfg_autoInject && !page.adaptive
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Refill below")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "New life arrives when fewer parts of the screen than this have living cells.")
            from: 0.05
            to: 0.70
            value: page.cfg.cfg_minAliveRatio
            onValueEdited: v => page.cfg.cfg_minAliveRatio = v
        }

        SliderRow {
            visible: page.cfg.cfg_autoInject && !page.adaptive
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Surprise chance")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Chance that a check adds something even when the screen is full enough.")
            from: 0
            to: 0.30
            stepSize: 0.02
            value: page.cfg.cfg_forcedInjectChance
            onValueEdited: v => page.cfg.cfg_forcedInjectChance = v
        }

        SettingRow {
            visible: page.classicRule
            enabled: page.cfg.cfg_autoInject
            stacked: true
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "What may appear")

            GridLayout {
                Layout.fillWidth: true
                columns: page.narrow ? 2 : 3
                columnSpacing: Kirigami.Units.largeSpacing
                rowSpacing: Kirigami.Units.largeSpacing

                Repeater {
                    model: page.patternKinds
                    delegate: ChoiceCard {
                        id: kindCard
                        required property var modelData
                        title: modelData.title
                        description: modelData.description
                        multiple: true
                        selected: page.kindEnabled(modelData.ids)
                        onClicked: page.setKindEnabled(modelData.ids, !selected)

                        LifeThumb {
                            anchors.fill: parent
                            columns: kindCard.modelData.columns
                            points: page.cellsOf(kindCard.modelData.sample)
                            color: page.cfg.groundColor
                            aliveColor: page.cfg.inkColor
                            opacity: kindCard.selected ? 1 : 0.4
                        }
                    }
                }
            }
        }

        SettingRow {
            visible: !page.classicRule
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "What may appear")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Small random groups. Gliders and other ready-made patterns need the Classic Life rule, which you can choose on the Rules tab.")
        }

        SettingRow {
            visible: page.cfg.showAdvanced && page.cfg.cfg_autoInject && !page.adaptive
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Pattern choice")

            QQC2.ComboBox {
                wheelEnabled: false
                textRole: "label"
                valueRole: "id"
                Accessible.name: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Pattern choice")
                model: [
                    { id: "Mixed", label: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Mixed") },
                    { id: "Curated", label: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Famous patterns") },
                    { id: "Random Small", label: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Small patterns") },
                    { id: "Methuselah", label: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Growth seeds") },
                    { id: "Ships", label: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Travelers") }
                ]
                currentIndex: Math.max(0, model.findIndex(m => m.id === page.cfg.cfg_injectorMode))
                onActivated: index => {
                    page.cfg.cfg_injectorMode = model[index].id;
                    currentIndex = Qt.binding(() => Math.max(0, model.findIndex(m => m.id === page.cfg.cfg_injectorMode)));
                }
            }
        }

        SliderRow {
            visible: page.cfg.showAdvanced && page.cfg.cfg_autoInject && !page.adaptive
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Extra growth seeds")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Chance that a growth seed is chosen instead of another pattern.")
            from: 0
            to: 0.5
            value: page.cfg.cfg_rarePatternChance
            onValueEdited: v => page.cfg.cfg_rarePatternChance = v
        }

        SettingRow {
            visible: page.cfg.showAdvanced
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Largest pattern")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Patterns wider or taller than this are left out.")

            QQC2.SpinBox {
                wheelEnabled: false
                enabled: !page.cfg.cfg_allowLargePatterns
                from: 8
                to: 1024
                editable: true
                value: page.cfg.cfg_maxPatternSize
                Accessible.name: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Largest pattern")
                onValueModified: {
                    page.cfg.cfg_maxPatternSize = value;
                    value = Qt.binding(() => page.cfg.cfg_maxPatternSize);
                }
            }
            QQC2.Label {
                text: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "cells")
            }
        }

        SwitchRow {
            visible: page.cfg.showAdvanced
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "No size limit")
            checked: page.cfg.cfg_allowLargePatterns
            onToggled: on => page.cfg.cfg_allowLargePatterns = on
        }
    }

    SettingGroup {
        title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Mouse")

        SwitchRow {
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Draw on the desktop")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Click to release a glider, or hold and drag to paint living cells.")
            checked: page.cfg.cfg_cursorDrawEnabled
            onToggled: on => page.cfg.cfg_cursorDrawEnabled = on
        }

        SliderRow {
            visible: page.cfg.cfg_cursorDrawEnabled
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Brush size")
            from: 1
            to: 12
            stepSize: 1
            value: page.cfg.cfg_cursorBrushSize
            formatter: v => Math.round(v)
            onValueEdited: v => page.cfg.cfg_cursorBrushSize = Math.round(v)
        }
    }

    SettingGroup {
        title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "World")

        SwitchRow {
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Endless edges")
            description: page.cfg.cfg_wrapEdges
                ? i18nd("plasma_wallpaper_com.github.arcanorca.konway", "What leaves the screen on one side comes back on the other.")
                : i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Shapes break up when they reach the edge of the screen.")
            checked: page.cfg.cfg_wrapEdges
            onToggled: on => page.cfg.cfg_wrapEdges = on
        }

        SliderRow {
            readonly property real coverage: Startup.coverageFromIntensity(page.cfg.cfg_initialDensity)
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Cells at the start")
            description: coverage >= 0.35
                ? i18nd("plasma_wallpaper_com.github.arcanorca.konway", "This is very crowded. Most cells will die in the first few steps.")
                : i18nd("plasma_wallpaper_com.github.arcanorca.konway", "How much of the screen is filled when a new world begins.")
            warning: coverage >= 0.35
            from: 0.05
            to: 1
            stepSize: 0.05
            value: page.cfg.cfg_initialDensity
            formatter: v => i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "percentage", "%1%", (100 * Startup.coverageFromIntensity(v)).toLocaleString(Qt.locale(), "f", v < 0.5 ? 1 : 0))
            onValueEdited: v => page.cfg.cfg_initialDensity = v
        }
    }

    SettingGroup {
        visible: page.cfg.showAdvanced
        title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Pattern library")
        description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "%1 patterns collected by Game of Life fans. Release one on the desktop to see it at work.", page.allPatterns.length)

        RowLayout {
            Layout.fillWidth: true

            Kirigami.SearchField {
                Layout.fillWidth: true
                onTextChanged: page.searchText = text
            }

            QQC2.ComboBox {
                wheelEnabled: false
                Accessible.name: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Kind of pattern")
                model: [i18nd("plasma_wallpaper_com.github.arcanorca.konway", "All kinds")].concat(page.categoryIds.map(id => page.categoryNames[id]))
                onActivated: index => page.categoryFilter = index === 0 ? "" : page.categoryIds[index - 1]
            }
        }

        ListView {
            id: library
            Layout.fillWidth: true
            Layout.preferredHeight: Kirigami.Units.gridUnit * 15
            clip: true
            model: page.visiblePatterns
            boundsBehavior: Flickable.StopAtBounds
            QQC2.ScrollBar.vertical: QQC2.ScrollBar { id: libraryBar }

            delegate: RowLayout {
                id: entry
                required property var modelData
                width: library.width - libraryBar.width - Kirigami.Units.smallSpacing
                height: Kirigami.Units.gridUnit * 3
                spacing: Kirigami.Units.largeSpacing

                LifeThumb {
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 4.6
                    Layout.preferredHeight: Kirigami.Units.gridUnit * 2.6
                    columns: Math.max(12, entry.modelData.bboxW + 6, Math.ceil((entry.modelData.bboxH + 6) * 1.8))
                    points: page.cellsOf(entry.modelData.id)
                    bornMask: Rules.parseRule(entry.modelData.rule).born
                    surviveMask: Rules.parseRule(entry.modelData.rule).survive
                    color: page.cfg.groundColor
                    aliveColor: page.cfg.inkColor
                    lifetime: 60
                    // Large worlds are costly to compute here; those stay still pictures.
                    running: columns <= 80
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    QQC2.Label {
                        Layout.fillWidth: true
                        text: entry.modelData.name
                        elide: Text.ElideRight
                    }
                    QQC2.Label {
                        Layout.fillWidth: true
                        text: i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "pattern kind, width and height", "%1, %2 × %3 cells",
                                    page.categoryNames[entry.modelData.category] || entry.modelData.category,
                                    entry.modelData.bboxW, entry.modelData.bboxH)
                        font: Kirigami.Theme.smallFont
                        opacity: 0.75
                        elide: Text.ElideRight
                    }
                }

                QQC2.Button {
                    text: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Release")
                    icon.name: "media-playback-start"
                    Accessible.description: entry.modelData.name
                    onClicked: page.cfg.plantPattern(entry.modelData.id)
                }
            }

            QQC2.Label {
                anchors.centerIn: parent
                visible: library.count === 0
                text: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "No patterns match")
                opacity: 0.75
            }
        }
    }
}
