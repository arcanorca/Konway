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
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Classic Life"),
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Conway's original. Gliders travel, small groups blink, crowds rise and calm down again."),
            note: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Konway is made for this one")
        },
        "highlife": {
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "High Life"),
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Like Classic Life, but a little more fertile. Some shapes copy themselves.")
        },
        "daynight": {
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Day & Night"),
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Cells gather into large islands with restless shores.")
        },
        "maze": {
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Maze"),
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Corridors grow until they fill the screen, then almost everything stands still.")
        },
        "lace": {
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Lace"),
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Cells never die. A lace pattern spreads until there is no room left.")
        },
        "seeds": {
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Sparks"),
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Every cell lives for a single step, so the screen keeps bursting."),
            note: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Flickers strongly"),
            warning: true
        }
    })

    readonly property var verdictText: ({
        "empty": i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Everything dies out. Only the new cells Konway adds will show up briefly."),
        "flicker": i18nd("plasma_wallpaper_com.github.arcanorca.konway", "The screen flickers strongly. This is tiring to look at and can be risky for people sensitive to flashing light."),
        "full": i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Cells fill almost the whole screen and stay."),
        "still": i18nd("plasma_wallpaper_com.github.arcanorca.konway", "After a while almost everything stands still."),
        "calm": i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Life settles down, with a little movement here and there."),
        "busy": i18nd("plasma_wallpaper_com.github.arcanorca.konway", "The world stays in motion.")
    })

    function listCounts(mask) {
        const counts = Rules.maskToDigits(mask).split("");
        if (counts.length < 2) {
            return counts.join("");
        }
        const last = counts.pop();
        return i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "list of numbers, %1 is '2, 3' and %2 is the last one", "%1 or %2", counts.join(", "), last);
    }

    readonly property string bornSentence: born === 0
        ? i18nd("plasma_wallpaper_com.github.arcanorca.konway", "An empty spot always stays empty.")
        : i18nd("plasma_wallpaper_com.github.arcanorca.konway", "A new cell is born on an empty spot when exactly %1 of the 8 neighbors are alive.", listCounts(born))
    readonly property string surviveSentence: survive === 0
        ? i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Every living cell dies in the next step.")
        : (survive === 511
            ? i18nd("plasma_wallpaper_com.github.arcanorca.konway", "A living cell never dies.")
            : i18nd("plasma_wallpaper_com.github.arcanorca.konway", "A living cell stays alive with %1 living neighbors. Otherwise it dies.", listCounts(survive)))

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
        title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "How the world works")

        GridLayout {
            Layout.fillWidth: true
            columns: page.narrow ? 1 : 3
            columnSpacing: Kirigami.Units.largeSpacing * 2
            rowSpacing: Kirigami.Units.largeSpacing

            RuleScene {
                Layout.alignment: Qt.AlignTop
                before: [0, 1, 0, 0, 0, 1, 0, 1, 0]
                after: 1
                title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Birth")
                text: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "The right number of neighbors brings an empty spot to life.")
            }
            RuleScene {
                Layout.alignment: Qt.AlignTop
                before: [0, 1, 0, 0, 1, 1, 0, 0, 0]
                after: 1
                title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Staying alive")
                text: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "With enough company, a cell lives on.")
            }
            RuleScene {
                Layout.alignment: Qt.AlignTop
                before: [1, 1, 0, 1, 1, 1, 0, 1, 0]
                after: 0
                title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Dying")
                text: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Too lonely or too crowded, and it dies.")
            }
        }

        QQC2.Label {
            Layout.fillWidth: true
            text: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "In every step, each cell counts how many of the 8 cells around it are alive. A rule is simply a list of which numbers mean birth and which mean staying alive. The pictures show Classic Life.")
            wrapMode: Text.WordWrap
        }
    }

    SettingGroup {
        title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Choose a rule")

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
                    ? i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "%1 is the name of a rule", "%1 in words", page.presetText[page.activePreset].title)
                    : i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Your own rule in words")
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
                text: i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "%1 is a sentence about how a rule behaves", "What to expect: %1", page.verdictText[page.verdict] || "")
                color: page.verdict === "flicker" ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
                wrapMode: Text.WordWrap
            }
        }
    }

    SettingGroup {
        title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Make your own rule")
        description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Switch the numbers on and off and watch the preview above. In each picture the middle square is the cell itself, and the filled dots are its living neighbors.")

        SettingRow {
            stacked: true
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "A new cell is born when it has this many living neighbors:")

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
                    spokenName: i18ndp("plasma_wallpaper_com.github.arcanorca.konway", "Born with %1 living neighbor", "Born with %1 living neighbors", count)
                    onClicked: page.setRule(page.born ^ (1 << count), page.survive)
                }
            }
        }

        SettingRow {
            stacked: true
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "A living cell stays alive when it has this many living neighbors:")

            Repeater {
                model: 9
                delegate: NeighborChip {
                    required property int index
                    count: index
                    centerAlive: true
                    on: ((page.survive >> count) & 1) === 1
                    spokenName: i18ndp("plasma_wallpaper_com.github.arcanorca.konway", "Stays alive with %1 living neighbor", "Stays alive with %1 living neighbors", count)
                    onClicked: page.setRule(page.born, page.survive ^ (1 << count))
                }
            }
        }

        SettingRow {
            visible: page.activePreset !== "life"
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Good to know")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Gliders, guns and the other ready-made patterns are built for Classic Life. With another rule, Konway adds small random groups instead.")

            QQC2.Button {
                text: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Back to Classic Life")
                icon.name: "edit-undo"
                onClicked: page.cfg.cfg_ruleString = Rules.LIFE
            }
        }

        SettingRow {
            id: codeRow
            visible: page.cfg.showAdvanced
            readonly property bool valid: Rules.parseRule(codeField.text).valid
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Rule code")
            description: valid
                ? i18nd("plasma_wallpaper_com.github.arcanorca.konway", "The usual short form, for rules you find online: birth numbers after B, staying-alive numbers after S.")
                : i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Not a valid code, so the rule stays as it is. It should look like B3/S23.")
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
