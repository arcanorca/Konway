import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Window
import org.kde.kirigami as Kirigami
import "components"
import "lib/clockFace.js" as ClockFace
import "lib/clockFormat.js" as ClockFormat
import "lib/languages.js" as Languages

PageScroll {
    id: page

    readonly property bool clockOn: cfg.cfg_clockMode === "Hybrid Local Time"
    readonly property bool twelveHour: cfg.cfg_clockHourFormat === "12h"

    readonly property var profileText: ({
        "Zen": { title: L10n.tr("Zen"), description: L10n.tr("Slow and soft, with large cells. For a calm background.") },
        "Balanced": { title: L10n.tr("Balanced"), description: L10n.tr("Always something going on, never in the way. A good start.") },
        "Lively": { title: L10n.tr("Lively"), description: L10n.tr("Small, quick cells and a busy screen.") }
    })

    SettingGroup {
        title: L10n.tr("Choose a profile")
        description: L10n.tr("A profile sets speed, cell size and activity in one go. You can fine-tune everything on the other tabs.")

        GridLayout {
            Layout.fillWidth: true
            columns: page.narrow ? 1 : 3
            columnSpacing: Kirigami.Units.largeSpacing
            rowSpacing: Kirigami.Units.largeSpacing

            Repeater {
                model: page.cfg.practicalPresetOrder
                delegate: ChoiceCard {
                    id: profileCard
                    required property string modelData
                    readonly property var profile: page.cfg.practicalPresets[modelData]

                    title: page.profileText[modelData].title
                    description: page.profileText[modelData].description
                    note: L10n.trp("%1 step per second", "%1 steps per second", profile.tps)
                    selected: page.cfg.cfg_preset === modelData
                    onClicked: page.cfg.applyPracticalPreset(modelData)

                    LifeThumb {
                        anchors.fill: parent
                        columns: Math.max(10, Math.round(width / profileCard.profile.cellSize * 1.6))
                        stepsPerSecond: profileCard.profile.tps
                        density: 0.12 + profileCard.profile.liveliness * 0.3
                        color: page.cfg.groundColor
                        aliveColor: page.cfg.inkColor
                    }
                }
            }
        }

        QQC2.Label {
            Layout.fillWidth: true
            visible: page.cfg.cfg_preset === "Custom"
            text: L10n.tr("You are using your own mix. Choosing a profile replaces its speed, cell size and activity.")
            wrapMode: Text.WordWrap
            font: Kirigami.Theme.smallFont
            opacity: 0.8
        }

        SettingRow {
            title: L10n.tr("Start a new world")
            description: L10n.tr("Clears the desktop and scatters new cells, right away.")

            QQC2.Button {
                text: L10n.tr("New World")
                icon.name: "view-refresh"
                onClicked: page.cfg.triggerReseed()
            }
        }
    }

    SettingGroup {
        title: L10n.tr("Clock")

        SwitchRow {
            title: L10n.tr("Show a clock in the middle of the world")
            controlWidth: hourFormat.contentWidth
            description: L10n.tr("Drawn from cells. Life flows around it and never covers it.")
            checked: page.clockOn
            onToggled: on => page.cfg.cfg_clockMode = on ? "Hybrid Local Time" : "Off"
        }

        GridLayout {
            Layout.fillWidth: true
            visible: page.clockOn
            columns: page.narrow ? 1 : 2
            columnSpacing: Kirigami.Units.largeSpacing * 2
            rowSpacing: Kirigami.Units.largeSpacing

            ClockPicture {
                Layout.alignment: Qt.AlignHCenter | Qt.AlignTop
                screenColor: page.cfg.groundColor
                inkColor: page.cfg.inkColor
                deadColor: page.cfg.cfg_deadColor
                look: page.cfg.classicLook ? "Classic" : page.cfg.cfg_visualStyle
                colorFromKin: page.cfg.cfg_flowColorSource === "Family" || page.cfg.rule.families
                flowPalette: page.cfg.flowPalette
                dye: page.cfg.kilimDye
                familyColors: page.cfg.rule.families ? page.cfg.familyColors : []
                pattern: page.cfg.cfg_kilimPattern
                clockScale: page.cfg.cfg_clockScale
                cellSize: page.cfg.cfg_cellSize * page.cfg.cfg_simDownscale
                time: ClockFormat.formatClock(new Date(2026, 0, 1, 21, 5), {
                    hour12: page.twelveHour,
                    showAmPm: page.cfg.cfg_clockShowAmPm,
                    leadingZero: page.cfg.cfg_clockLeadingZero
                })
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.largeSpacing

                SliderRow {
                    title: L10n.tr("Size")
                    from: 0
                    to: ClockFace.sizes.length - 1
                    stepSize: 1
                    value: ClockFace.sizeIndex(page.cfg.cfg_clockScale)
                    formatter: v => L10n.trc("clock size, e.g. 4 of 7", "%1 of %2", Math.round(v) + 1, ClockFace.sizes.length)
                    onValueEdited: v => page.cfg.cfg_clockScale = ClockFace.sizes[Math.round(v)].scale
                }

                SettingRow {
                    id: hourFormat
                    title: L10n.tr("Hour format")

                    Segmented {
                        options: [
                            { id: "24h", label: L10n.tr("24-hour") },
                            { id: "12h", label: L10n.tr("12-hour") }
                        ]
                        current: page.twelveHour ? "12h" : "24h"
                        onPicked: id => page.cfg.cfg_clockHourFormat = id
                    }
                }

                SwitchRow {
                    visible: page.twelveHour
                    title: L10n.tr("Show AM or PM")
                    controlWidth: hourFormat.contentWidth
                    checked: page.cfg.cfg_clockShowAmPm
                    onToggled: on => page.cfg.cfg_clockShowAmPm = on
                }

                SwitchRow {
                    visible: page.twelveHour
                    title: L10n.tr("Two digits for the hour, as in 09:05")
                    controlWidth: hourFormat.contentWidth
                    checked: page.cfg.cfg_clockLeadingZero
                    onToggled: on => page.cfg.cfg_clockLeadingZero = on
                }

                SwitchRow {
                    title: L10n.tr("Keep time while Konway is paused")
                    controlWidth: hourFormat.contentWidth
                    checked: page.cfg.cfg_clockWhilePaused
                    onToggled: on => page.cfg.cfg_clockWhilePaused = on
                }
            }
        }
    }

    SettingGroup {
        title: L10n.tr("Language")

        SettingRow {
            title: L10n.tr("Language of Konway")
            description: L10n.tr("Changes only Konway's texts. The rest of your system stays as it is.")

            Kirigami.Icon {
                Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                source: "preferences-desktop-locale"
            }

            QQC2.ComboBox {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 13
                wheelEnabled: false
                model: [{ code: "", name: L10n.tr("System language (%1)", Languages.nameOf(L10n.systemLanguage)) }].concat(Languages.list)
                textRole: "name"
                currentIndex: Math.max(0, model.findIndex(entry => entry.code === page.cfg.cfg_language))
                Accessible.name: L10n.tr("Language of Konway")
                onActivated: index => {
                    page.cfg.cfg_language = model[index].code;
                    currentIndex = Qt.binding(() => Math.max(0, model.findIndex(entry => entry.code === page.cfg.cfg_language)));
                }
            }
        }
    }

    QQC2.Label {
        Layout.fillWidth: true
        visible: page.cfg.currentConwayQuote.length > 0
        text: "“" + page.cfg.currentConwayQuote + "”\n— John Horton Conway"
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        font.pointSize: Kirigami.Theme.smallFont.pointSize
        font.italic: true
        opacity: 0.7
    }
}
