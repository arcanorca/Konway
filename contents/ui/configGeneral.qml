import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Window
import org.kde.kirigami as Kirigami
import "components"
import "lib/clockFormat.js" as ClockFormat

PageScroll {
    id: page

    readonly property var clockSizes: [0.35, 0.55, 0.75, 1.00, 1.35, 1.75, 2.00]
    readonly property bool clockOn: cfg.cfg_clockMode === "Hybrid Local Time"
    readonly property bool twelveHour: cfg.cfg_clockHourFormat === "12h"

    readonly property var profileText: ({
        "Zen": { title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Zen"), description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Slow and soft, with large cells. For a calm background.") },
        "Balanced": { title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Balanced"), description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Always something going on, never in the way. A good start.") },
        "Lively": { title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Lively"), description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Small, quick cells and a busy screen.") }
    })

    function clockSizeIndex(scale) {
        let nearest = 0;
        for (let i = 1; i < clockSizes.length; ++i) {
            if (Math.abs(scale - clockSizes[i]) < Math.abs(scale - clockSizes[nearest])) {
                nearest = i;
            }
        }
        return nearest;
    }

    SettingGroup {
        title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Choose a profile")
        description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "A profile sets speed, cell size and activity in one go. You can fine-tune everything on the other tabs.")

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
                    note: i18ndp("plasma_wallpaper_com.github.arcanorca.konway", "%1 step per second", "%1 steps per second", profile.tps)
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
            text: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "You are using your own mix. Choosing a profile replaces its speed, cell size and activity.")
            wrapMode: Text.WordWrap
            font: Kirigami.Theme.smallFont
            opacity: 0.8
        }

        SettingRow {
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Start a new world")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Clears the desktop and scatters new cells, right away.")

            QQC2.Button {
                text: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "New World")
                icon.name: "view-refresh"
                onClicked: page.cfg.triggerReseed()
            }
        }
    }

    SettingGroup {
        title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Clock")

        SwitchRow {
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Show a clock in the middle of the world")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Drawn from cells. Life flows around it and never covers it.")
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
                clockScale: page.clockSizes[page.clockSizeIndex(page.cfg.cfg_clockScale)]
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
                    title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Size")
                    from: 0
                    to: page.clockSizes.length - 1
                    stepSize: 1
                    value: page.clockSizeIndex(page.cfg.cfg_clockScale)
                    formatter: v => i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "clock size, e.g. 4 of 7", "%1 of %2", Math.round(v) + 1, page.clockSizes.length)
                    onValueEdited: v => page.cfg.cfg_clockScale = page.clockSizes[Math.round(v)]
                }

                SettingRow {
                    title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Hour format")

                    Segmented {
                        options: [
                            { id: "24h", label: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "24-hour") },
                            { id: "12h", label: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "12-hour") }
                        ]
                        current: page.twelveHour ? "12h" : "24h"
                        onPicked: id => page.cfg.cfg_clockHourFormat = id
                    }
                }

                SwitchRow {
                    visible: page.twelveHour
                    title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Show AM or PM")
                    checked: page.cfg.cfg_clockShowAmPm
                    onToggled: on => page.cfg.cfg_clockShowAmPm = on
                }

                SwitchRow {
                    visible: page.twelveHour
                    title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Two digits for the hour, as in 09:05")
                    checked: page.cfg.cfg_clockLeadingZero
                    onToggled: on => page.cfg.cfg_clockLeadingZero = on
                }

                SwitchRow {
                    title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Keep time while Konway is paused")
                    checked: page.cfg.cfg_clockWhilePaused
                    onToggled: on => page.cfg.cfg_clockWhilePaused = on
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
