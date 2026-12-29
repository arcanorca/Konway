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

    readonly property int born: cfg.ruleMasks.born
    readonly property int survive: cfg.ruleMasks.survive
    readonly property string activePreset: RuleBook.presetFor(cfg.ruleMasks.normalized)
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
        "daynight": {
            title: L10n.tr("Day & Night"),
            description: L10n.tr("Cells gather into large islands with restless shores.")
        },
        "maze": {
            title: L10n.tr("Maze"),
            description: L10n.tr("Corridors grow until they fill the screen, then almost everything stands still.")
        },
        "lace": {
            title: L10n.tr("Lace"),
            description: L10n.tr("Cells never die. A lace pattern spreads until there is no room left.")
        },
        "seeds": {
            title: L10n.tr("Sparks"),
            description: L10n.tr("Every cell lives for a single step, so the screen keeps bursting."),
            note: L10n.tr("Flickers strongly"),
            warning: true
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

    function setRule(bornMask, surviveMask) {
        cfg.cfg_ruleString = "B" + Rules.maskToDigits(bornMask) + "/S" + Rules.maskToDigits(surviveMask);
    }

    onBornChanged: judgeTimer.restart()
    onSurviveChanged: judgeTimer.restart()
    Component.onCompleted: judgeTimer.restart()

    // Plays the rule through once the user stops clicking.
    Timer {
        id: judgeTimer
        interval: 250
        onTriggered: page.verdict = MiniLife.judgeRule(page.born, page.survive)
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
                    readonly property var masks: Rules.parseRule(modelData.rule)
                    readonly property var words: page.presetText[modelData.id]

                    title: words.title
                    description: words.description
                    note: words.note || ""
                    noteIsWarning: !!words.warning
                    selected: page.activePreset === modelData.id
                    onClicked: page.cfg.cfg_ruleString = modelData.rule

                    LifeThumb {
                        anchors.fill: parent
                        columns: 36
                        bornMask: ruleCard.masks.born
                        surviveMask: ruleCard.masks.survive
                        density: ruleCard.modelData.density
                        // A flickering rule must not flicker unasked.
                        stepsPerSecond: ruleCard.words.warning ? 1 : 4
                        color: page.cfg.groundColor
                        aliveColor: page.cfg.inkColor
                    }
                }
            }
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
                text: "• " + page.bornSentence + "\n• " + page.surviveSentence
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
                    onClicked: page.setRule(page.born ^ (1 << count), page.survive)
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
                    onClicked: page.setRule(page.born, page.survive ^ (1 << count))
                }
            }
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
                onTextEdited: {
                    const parsed = Rules.parseRule(text);
                    if (parsed.valid) {
                        const cursor = cursorPosition;
                        page.cfg.cfg_ruleString = parsed.normalized;
                        text = Qt.binding(() => page.cfg.cfg_ruleString);
                        cursorPosition = Math.min(cursor, text.length);
                    }
                }
            }
        }
    }
}
