import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "components"
import "lib/miniLife.js" as MiniLife
import "lib/ruleBook.js" as RuleBook
import "lib/rules.js" as Rules

PageScroll {
    id: page

    readonly property var rule: cfg.rule
    readonly property int born: rule.born
    readonly property int survive: rule.survive
    readonly property string activePreset: RuleBook.presetFor(rule.normalized)
    property string verdict: ""

    readonly property var presetText: ({
        "life": {
            title: L10n.tr("Classic Life"),
            description: L10n.tr("Conway's original. Gliders travel, small groups blink, crowds rise and calm down again."),
            note: L10n.tr("Konway is made for this one")
        },
        "highlife": {
            title: L10n.tr("High Life"),
            description: L10n.tr("Like Classic Life, but a little more fertile. Some shapes copy themselves.")
        },
        "restless": {
            title: L10n.tr("Restless Life"),
            description: L10n.tr("Crowds like in Classic Life, but they never calm down.")
        },
        "maze": {
            title: L10n.tr("Endless Maze"),
            description: L10n.tr("Old walls crumble and new ones grow in the gaps, so the maze never stops redrawing itself.")
        },
        "comets": {
            title: L10n.tr("Comets"),
            description: L10n.tr("Bright heads race across the screen, each with a tail behind it.")
        },
        "waves": {
            title: L10n.tr("Waves"),
            description: L10n.tr("Waves roll over the screen, collide and start again.")
        },
        "mazes": {
            title: L10n.tr("Rival Mazes"),
            description: L10n.tr("Three families build mazes and keep taking ground from each other."),
            note: L10n.tr("Families compete")
        },
        "tribes": {
            title: L10n.tr("Tribes"),
            description: L10n.tr("Three restless families. Each hunts one of the others and flees from the third."),
            note: L10n.tr("Families compete")
        },
        "horns": {
            title: L10n.tr("Ram's Horns"),
            description: L10n.tr("Three families chase each other in endless spirals, like the ram's horns on a kilim."),
            note: L10n.tr("Families compete")
        }
    })

    readonly property var verdictText: ({
        "empty": L10n.tr("Everything dies out. Only the new cells Konway adds will show up briefly."),
        "flicker": L10n.tr("The screen flickers strongly. This is tiring to look at and can be risky for people sensitive to flashing light."),
        "full": L10n.tr("Cells fill almost the whole screen and stay."),
        "still": L10n.tr("After a while almost everything stands still."),
        "calm": L10n.tr("Life settles down, with a little movement here and there."),
        "busy": L10n.tr("The world stays in motion.")
    })

    function listCounts(mask) {
        const counts = Rules.maskToDigits(mask).split("");
        if (counts.length < 2) {
            return counts.join("");
        }
        const last = counts.pop();
        return L10n.trc("list of numbers, %1 is '2, 3' and %2 is the last one", "%1 or %2", counts.join(", "), last);
    }

    readonly property string bornSentence: born === 0
        ? L10n.tr("An empty spot always stays empty.")
        : L10n.tr("A new cell is born on an empty spot when exactly %1 of the 8 neighbors are alive.", listCounts(born))
    readonly property string surviveSentence: survive === 0
        ? L10n.tr("Every living cell dies in the next step.")
        : (survive === 511
            ? L10n.tr("A living cell never dies.")
            : L10n.tr("A living cell stays alive with %1 living neighbors. Otherwise it dies.", listCounts(survive)))

    // The rule in words, one sentence for each part.
    readonly property var sentences: {
        const found = [bornSentence];
        // "Never dies" would be wrong where age or hunters kill.
        if (survive !== 511 || (rule.span === 0 && rule.killAt === 0)) {
            found.push(surviveSentence);
        }
        if (rule.span > 0) {
            found.push(L10n.tr("Cells die of old age. Steps they live at most: %1", rule.span));
        }
        if (rule.rest > 0) {
            found.push(L10n.tr("After a death the spot rests before a new cell can be born there. Steps of rest: %1", rule.rest));
        }
        if (rule.families) {
            found.push(L10n.tr("There are three families, and each one is hunted by the next, in a circle."));
            found.push(rule.killAt > 0 ? L10n.tr("Hunters kill the cells they touch.")
                : (rule.takeAt > 0 ? L10n.tr("A cell touched by hunters joins their family.")
                    : L10n.tr("New cells on the border between two families join the hunters.")));
        }
        return found;
    }

    function changeRule(fields) {
        cfg.cfg_ruleString = Rules.changed(rule, fields);
    }

    onRuleChanged: judgeTimer.restart()
    Component.onCompleted: judgeTimer.restart()

    // Plays the rule through once the user stops clicking.
    Timer {
        id: judgeTimer
        interval: 250
        onTriggered: page.verdict = MiniLife.judgeRule(page.rule)
    }

    SettingGroup {
        title: L10n.tr("Choose a rule")

        GridLayout {
            Layout.fillWidth: true
            columns: page.narrow ? 2 : 3
            columnSpacing: Kirigami.Units.largeSpacing
            rowSpacing: Kirigami.Units.largeSpacing

            Repeater {
                model: RuleBook.presets
                delegate: ChoiceCard {
                    id: ruleCard
                    required property var modelData
                    readonly property var rule: Rules.parseRule(modelData.rule)
                    readonly property var words: page.presetText[modelData.id]

                    title: words.title
                    description: words.description
                    note: words.note || ""
                    selected: page.activePreset === modelData.id
                    onClicked: page.cfg.cfg_ruleString = modelData.rule

                    LifeThumb {
                        anchors.fill: parent
                        columns: ruleCard.modelData.columns
                        rule: ruleCard.rule
                        warmup: ruleCard.modelData.warmup
                        seed: ruleCard.modelData.seed
                        density: ruleCard.modelData.density
                        color: page.cfg.groundColor
                        aliveColor: page.cfg.inkColor
                        familyColors: page.cfg.familyColors
                    }
                }
            }
        }

        FamilyColors {
            visible: page.rule.families
            cfg: page.cfg
        }

        Kirigami.Separator {
            Layout.fillWidth: true
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            QQC2.Label {
                Layout.fillWidth: true
                text: page.activePreset.length > 0
                    ? L10n.trc("%1 is the name of a rule", "%1 in words", page.presetText[page.activePreset].title)
                    : L10n.tr("Your own rule in words")
                font.bold: true
                wrapMode: Text.WordWrap
            }
            QQC2.Label {
                Layout.fillWidth: true
                text: "• " + page.sentences.join("\n• ")
                wrapMode: Text.WordWrap
            }
            QQC2.Label {
                Layout.fillWidth: true
                visible: page.verdict.length > 0
                text: L10n.trc("%1 is a sentence about how a rule behaves", "What to expect: %1", page.verdictText[page.verdict] || "")
                color: page.verdict === "flicker" ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
                wrapMode: Text.WordWrap
            }
        }
    }

    SettingGroup {
        title: L10n.tr("How the world works")

        GridLayout {
            Layout.fillWidth: true
            columns: page.narrow ? 1 : 3
            columnSpacing: Kirigami.Units.largeSpacing * 2
            rowSpacing: Kirigami.Units.largeSpacing

            RuleScene {
                Layout.alignment: Qt.AlignTop
                before: [0, 1, 0, 0, 0, 1, 0, 1, 0]
                after: 1
                title: L10n.tr("Birth")
                text: L10n.tr("The right number of neighbors brings an empty spot to life.")
            }
            RuleScene {
                Layout.alignment: Qt.AlignTop
                before: [0, 1, 0, 0, 1, 1, 0, 0, 0]
                after: 1
                title: L10n.tr("Staying alive")
                text: L10n.tr("With enough company, a cell lives on.")
            }
            RuleScene {
                Layout.alignment: Qt.AlignTop
                before: [1, 1, 0, 1, 1, 1, 0, 1, 0]
                after: 0
                title: L10n.tr("Dying")
                text: L10n.tr("Too lonely or too crowded, and it dies.")
            }
        }

        QQC2.Label {
            Layout.fillWidth: true
            text: L10n.tr("In every step, each cell counts how many of the 8 cells around it are alive. A rule is simply a list of which numbers mean birth and which mean staying alive. The pictures show Classic Life.")
            wrapMode: Text.WordWrap
        }
    }

    SettingGroup {
        title: L10n.tr("Make your own rule")
        description: L10n.tr("Switch the numbers on and off and watch the preview above. In each picture the middle square is the cell itself, and the filled dots are its living neighbors.")

        SettingRow {
            stacked: true
            title: L10n.tr("A new cell is born when it has this many living neighbors:")

            Repeater {
                model: 9
                delegate: NeighborChip {
                    required property int index
                    count: index
                    // Birth from nothing makes the whole screen flash, so it is not offered.
                    // It can still be switched off when a rule code brought it in.
                    enabled: index > 0 || (page.born & 1) === 1
                    opacity: enabled ? 1 : 0
                    on: ((page.born >> count) & 1) === 1
                    spokenName: L10n.trp("Born with %1 living neighbor", "Born with %1 living neighbors", count)
                    onClicked: page.changeRule({ born: page.born ^ (1 << count) })
                }
            }
        }

        SettingRow {
            stacked: true
            title: L10n.tr("A living cell stays alive when it has this many living neighbors:")

            Repeater {
                model: 9
                delegate: NeighborChip {
                    required property int index
                    count: index
                    centerAlive: true
                    on: ((page.survive >> count) & 1) === 1
                    spokenName: L10n.trp("Stays alive with %1 living neighbor", "Stays alive with %1 living neighbors", count)
                    onClicked: page.changeRule({ survive: page.survive ^ (1 << count) })
                }
            }
        }

        SwitchRow {
            title: L10n.tr("Three rival families")
            description: L10n.tr("Each family has its own color, hunts another and is hunted by the third.")
            checked: page.rule.families
            onToggled: on => page.changeRule({ families: on })
        }

        SliderRow {
            title: L10n.tr("Old age")
            description: L10n.tr("Steps after which a cell dies in any case. This keeps rules that fill the screen in motion.")
            from: 0
            to: 200
            stepSize: 10
            value: page.rule.span
            formatter: v => v > 0 ? String(Math.round(v)) : L10n.tr("Off")
            onValueEdited: v => page.changeRule({ span: Math.round(v) })
        }

        SliderRow {
            title: L10n.tr("Rest after a death")
            description: L10n.tr("Steps before a new cell can be born on the same spot. Moving shapes leave tails.")
            from: 0
            to: 20
            stepSize: 1
            value: page.rule.rest
            formatter: v => v > 0 ? String(Math.round(v)) : L10n.tr("Off")
            onValueEdited: v => page.changeRule({ rest: Math.round(v) })
        }

        SettingRow {
            visible: page.activePreset !== "life"
            title: L10n.tr("Good to know")
            description: L10n.tr("Gliders, guns and the other ready-made patterns are built for Classic Life. With another rule, Konway adds small random groups instead.")

            QQC2.Button {
                text: L10n.tr("Back to Classic Life")
                icon.name: "edit-undo"
                onClicked: page.cfg.cfg_ruleString = Rules.LIFE
            }
        }

        SettingRow {
            id: codeRow
            visible: page.cfg.showAdvanced
            readonly property bool valid: Rules.parseRule(codeField.text).valid
            title: L10n.tr("Rule code")
            description: valid
                ? L10n.tr("The usual short form, for rules you find online: birth numbers after B, staying-alive numbers after S.")
                : L10n.tr("Not a valid code, so the rule stays as it is. It should look like B3/S23.")
            warning: !valid

            QQC2.TextField {
                id: codeField
                Layout.preferredWidth: Kirigami.Units.gridUnit * 9
                font.family: "monospace"
                text: page.cfg.cfg_ruleString
                Accessible.name: codeRow.title
                // The text stays as typed until the user is done: a tidied "/C2" would be gone
                // before it could become "/C20".
                onTextEdited: {
                    const parsed = Rules.parseRule(text);
                    if (parsed.valid) {
                        page.cfg.cfg_ruleString = parsed.normalized;
                    }
                }
                onEditingFinished: {
                    if (codeRow.valid) {
                        text = page.cfg.cfg_ruleString;
                    }
                }

                Connections {
                    target: page.cfg
                    function onCfg_ruleStringChanged() {
                        const typed = Rules.parseRule(codeField.text);
                        if (!typed.valid || typed.normalized !== Rules.parseRule(page.cfg.cfg_ruleString).normalized) {
                            codeField.text = page.cfg.cfg_ruleString;
                        }
                    }
                }
            }
        }
    }
}
