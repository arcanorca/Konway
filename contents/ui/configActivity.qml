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
    readonly property bool classicRule: cfg.rule.normalized === Rules.LIFE
    readonly property var categoryIds: ["gliders", "spaceships", "methuselahs", "oscillators", "guns", "still_lifes"]
    readonly property var categoryNames: ({
        "gliders": L10n.tr("Gliders"),
        "spaceships": L10n.tr("Spaceships"),
        "methuselahs": L10n.tr("Growth seeds"),
        "oscillators": L10n.tr("Blinkers"),
        "guns": L10n.tr("Glider guns"),
        "still_lifes": L10n.tr("Still shapes")
    })

    // What the current style really uses. Adaptive treats all travelers as one kind,
    // plants a gun only when a world starts, and never adds blinkers or still shapes.
    readonly property var patternKinds: adaptive ? [
        { ids: ["gliders", "spaceships"], sample: "glider", columns: 30, title: L10n.tr("Travelers"), description: L10n.tr("Small shapes that cross the screen.") },
        { ids: ["methuselahs"], sample: "rpentomino", columns: 40, title: categoryNames.methuselahs, description: L10n.tr("A few cells that grow into a crowd.") },
        { ids: ["guns"], sample: "gosperglidergun", columns: 44, title: categoryNames.guns, description: L10n.tr("One may appear when a world starts, firing gliders.") }
    ] : [
        { ids: ["gliders"], sample: "glider", columns: 30, title: categoryNames.gliders, description: L10n.tr("Small shapes that cross the screen.") },
        { ids: ["spaceships"], sample: "lwss", columns: 34, title: categoryNames.spaceships, description: L10n.tr("Larger travelers.") },
        { ids: ["methuselahs"], sample: "rpentomino", columns: 40, title: categoryNames.methuselahs, description: L10n.tr("A few cells that grow into a crowd.") },
        { ids: ["oscillators"], sample: "pulsar", columns: 52, title: categoryNames.oscillators, description: L10n.tr("Stay in place and pulse.") },
        { ids: ["guns"], sample: "gosperglidergun", columns: 44, title: categoryNames.guns, description: L10n.tr("Fire gliders without end.") },
        { ids: ["still_lifes"], sample: "beehive", columns: 24, title: categoryNames.still_lifes, description: L10n.tr("Quiet shapes that never change.") }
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
            return L10n.tr("Very quiet");
        }
        if (v < 0.40) {
            return L10n.tr("Calm");
        }
        if (v < 0.65) {
            return L10n.tr("Moderate");
        }
        return v < 0.85 ? L10n.tr("Busy") : L10n.tr("Very busy");
    }

    SettingGroup {
        title: L10n.tr("Pace")

        SliderRow {
            enabled: !page.cfg.cfg_slowPace
            title: L10n.tr("Speed")
            description: L10n.tr("How often the world takes a step. 1 to 3 is relaxing, above 6 is lively.")
            from: 1
            to: 20
            stepSize: 1
            value: page.cfg.cfg_tps
            formatter: v => L10n.trc("simulation steps per second", "%1 per second", Math.round(v))
            fromLabel: L10n.trc("speed", "Slow")
            toLabel: L10n.trc("speed", "Fast")
            onValueEdited: v => page.cfg.cfg_tps = Math.round(v)
        }

        SwitchRow {
            title: L10n.tr("Slower than one step per second")
            checked: page.cfg.cfg_slowPace
            onToggled: on => page.cfg.cfg_slowPace = on
        }

        SliderRow {
            visible: page.cfg.cfg_slowPace
            title: L10n.tr("Time between steps")
            from: 1.5
            to: 10
            stepSize: 0.5
            value: page.cfg.cfg_slowStepSeconds
            formatter: v => L10n.trc("seconds", "%1 s", v.toLocaleString(Qt.locale(), "f", 1))
            onValueEdited: v => page.cfg.cfg_slowStepSeconds = v
        }
    }

    SettingGroup {
        title: L10n.tr("Keeping the world alive")

        SwitchRow {
            title: L10n.tr("Add new life")
            controlWidth: whereRow.contentWidth
            description: L10n.tr("Left alone, every world calms down in the end. Konway can add new cells to keep it going.")
            checked: page.cfg.cfg_autoInject
            onToggled: on => page.cfg.cfg_autoInject = on
        }

        SliderRow {
            visible: page.cfg.cfg_autoInject && page.adaptive
            title: L10n.tr("How much")
            description: L10n.tr("Higher values refill quiet areas sooner.")
            stepSize: 0.05
            value: page.cfg.cfg_liveliness
            formatter: v => page.livelinessName(v)
            fromLabel: L10n.trc("amount of new life", "Quiet")
            toLabel: L10n.trc("amount of new life", "Busy")
            onValueEdited: v => page.cfg.cfg_liveliness = v
        }

        SettingRow {
            id: whereRow
            visible: page.cfg.cfg_autoInject
            title: L10n.tr("Where")
            description: page.adaptive
                ? L10n.tr("Konway looks for areas that have gone quiet and adds life there.")
                : L10n.tr("New cells arrive at random places on a timer, as in older versions of Konway.")

            Segmented {
                options: [
                    { id: "Adaptive", label: L10n.tr("Quiet Areas") },
                    { id: "Classic", label: L10n.tr("Anywhere") }
                ]
                current: page.adaptive ? "Adaptive" : "Classic"
                onPicked: id => page.cfg.cfg_injectionStyle = id
            }
        }

        SliderRow {
            visible: page.cfg.cfg_autoInject && !page.adaptive
            title: L10n.tr("Check every")
            from: 500
            to: 12000
            stepSize: 500
            value: page.cfg.cfg_injectIntervalMs
            formatter: v => L10n.trc("seconds", "%1 s", (v / 1000).toLocaleString(Qt.locale(), "f", 1))
            onValueEdited: v => page.cfg.cfg_injectIntervalMs = Math.round(v)
        }

        SliderRow {
            visible: page.cfg.cfg_autoInject && !page.adaptive
            title: L10n.tr("Refill below")
            description: L10n.tr("New life arrives when fewer parts of the screen than this have living cells.")
            from: 0.05
            to: 0.70
            value: page.cfg.cfg_minAliveRatio
            onValueEdited: v => page.cfg.cfg_minAliveRatio = v
        }

        SliderRow {
            visible: page.cfg.cfg_autoInject && !page.adaptive
            title: L10n.tr("Surprise chance")
            description: L10n.tr("Chance that a check adds something even when the screen is full enough.")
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
            title: L10n.tr("What may appear")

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
            title: L10n.tr("What may appear")
            description: L10n.tr("Small random groups. Gliders and other ready-made patterns need the Classic Life rule, which you can choose on the Rules tab.")
        }

        SettingRow {
            visible: page.cfg.showAdvanced && page.cfg.cfg_autoInject && !page.adaptive
            title: L10n.tr("Pattern choice")
            controlWidth: whereRow.contentWidth

            QQC2.ComboBox {
                wheelEnabled: false
                textRole: "label"
                valueRole: "id"
                Accessible.name: L10n.tr("Pattern choice")
                model: [
                    { id: "Mixed", label: L10n.tr("Mixed") },
                    { id: "Curated", label: L10n.tr("Famous patterns") },
                    { id: "Random Small", label: L10n.tr("Small patterns") },
                    { id: "Methuselah", label: L10n.tr("Growth seeds") },
                    { id: "Ships", label: L10n.tr("Travelers") }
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
            title: L10n.tr("Extra growth seeds")
            description: L10n.tr("Chance that a growth seed is chosen instead of another pattern.")
            from: 0
            to: 0.5
            value: page.cfg.cfg_rarePatternChance
            onValueEdited: v => page.cfg.cfg_rarePatternChance = v
        }

        SettingRow {
            visible: page.cfg.showAdvanced
            title: L10n.tr("Largest pattern")
            controlWidth: whereRow.contentWidth
            description: L10n.tr("Patterns wider or taller than this are left out.")

            QQC2.SpinBox {
                wheelEnabled: false
                enabled: !page.cfg.cfg_allowLargePatterns
                from: 8
                to: 1024
                editable: true
                value: page.cfg.cfg_maxPatternSize
                Accessible.name: L10n.tr("Largest pattern")
                onValueModified: {
                    page.cfg.cfg_maxPatternSize = value;
                    value = Qt.binding(() => page.cfg.cfg_maxPatternSize);
                }
            }
            QQC2.Label {
                text: L10n.tr("cells")
            }
        }

        SwitchRow {
            visible: page.cfg.showAdvanced
            title: L10n.tr("No size limit")
            controlWidth: whereRow.contentWidth
            checked: page.cfg.cfg_allowLargePatterns
            onToggled: on => page.cfg.cfg_allowLargePatterns = on
        }
    }

    SettingGroup {
        title: L10n.tr("Mouse")

        SwitchRow {
            title: L10n.tr("Draw on the desktop")
            description: L10n.tr("Click to release a glider, or hold and drag to paint living cells.")
            checked: page.cfg.cfg_cursorDrawEnabled
            onToggled: on => page.cfg.cfg_cursorDrawEnabled = on
        }

        SliderRow {
            visible: page.cfg.cfg_cursorDrawEnabled
            title: L10n.tr("Brush size")
            from: 1
            to: 12
            stepSize: 1
            value: page.cfg.cfg_cursorBrushSize
            formatter: v => Math.round(v)
            onValueEdited: v => page.cfg.cfg_cursorBrushSize = Math.round(v)
        }
    }

    SettingGroup {
        title: L10n.tr("World")

        SwitchRow {
            title: L10n.tr("Endless edges")
            description: page.cfg.cfg_wrapEdges
                ? L10n.tr("What leaves the screen on one side comes back on the other.")
                : L10n.tr("Shapes break up when they reach the edge of the screen.")
            checked: page.cfg.cfg_wrapEdges
            onToggled: on => page.cfg.cfg_wrapEdges = on
        }

        SliderRow {
            readonly property real coverage: Startup.coverageFromIntensity(page.cfg.cfg_initialDensity)
            title: L10n.tr("Cells at the start")
            description: coverage >= 0.35
                ? L10n.tr("This is very crowded. Most cells will die in the first few steps.")
                : L10n.tr("How much of the screen is filled when a new world begins.")
            warning: coverage >= 0.35
            from: 0.05
            to: 1
            stepSize: 0.05
            value: page.cfg.cfg_initialDensity
            formatter: v => L10n.trc("percentage", "%1%", (100 * Startup.coverageFromIntensity(v)).toLocaleString(Qt.locale(), "f", v < 0.5 ? 1 : 0))
            onValueEdited: v => page.cfg.cfg_initialDensity = v
        }
    }

    SettingGroup {
        visible: page.cfg.showAdvanced
        title: L10n.tr("Pattern library")
        description: L10n.tr("%1 patterns collected by Game of Life fans. Release one on the desktop to see it at work.", page.allPatterns.length)

        RowLayout {
            Layout.fillWidth: true

            Kirigami.SearchField {
                Layout.fillWidth: true
                onTextChanged: page.searchText = text
            }

            QQC2.ComboBox {
                wheelEnabled: false
                Accessible.name: L10n.tr("Kind of pattern")
                model: [L10n.tr("All kinds")].concat(page.categoryIds.map(id => page.categoryNames[id]))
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
                    rule: Rules.parseRule(entry.modelData.rule)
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
                        text: L10n.trc("pattern kind, width and height", "%1, %2 × %3 cells",
                                    page.categoryNames[entry.modelData.category] || entry.modelData.category,
                                    entry.modelData.bboxW, entry.modelData.bboxH)
                        font: Kirigami.Theme.smallFont
                        opacity: 0.75
                        elide: Text.ElideRight
                    }
                }

                QQC2.Button {
                    text: L10n.tr("Release")
                    icon.name: "media-playback-start"
                    Accessible.description: entry.modelData.name
                    onClicked: page.cfg.plantPattern(entry.modelData.id)
                }
            }

            QQC2.Label {
                anchors.centerIn: parent
                visible: library.count === 0
                text: L10n.tr("No patterns match")
                opacity: 0.75
            }
        }
    }
}
