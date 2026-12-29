import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "components"

PageScroll {
    id: page

    readonly property int percent: cfg.cfg_pauseCoverPercent

    SettingGroup {
        title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Pause to save power")

        SwitchRow {
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Pause when windows cover the desktop")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "There is no point in drawing what you cannot see. Konway stops and keeps its last picture until the desktop is visible again.")
            checked: page.cfg.cfg_pauseWhenCovered
            onToggled: on => page.cfg.cfg_pauseWhenCovered = on
        }

        GridLayout {
            Layout.fillWidth: true
            visible: page.cfg.cfg_pauseWhenCovered
            columns: page.narrow ? 1 : 2
            columnSpacing: Kirigami.Units.largeSpacing * 2
            rowSpacing: Kirigami.Units.largeSpacing

            ScreenPicture {
                id: monitor
                Layout.alignment: Qt.AlignHCenter | Qt.AlignTop
                screenColor: page.cfg.groundColor

                LifeThumb {
                    anchors.fill: parent
                    radius: 0
                    columns: 40
                    color: page.cfg.groundColor
                    aliveColor: page.cfg.inkColor
                }

                Rectangle {
                    // Same share of the picture as of the real screen.
                    readonly property real side: Math.sqrt(page.percent / 100)
                    anchors.centerIn: parent
                    width: monitor.screenWidth * side
                    height: monitor.screenHeight * side
                    color: Kirigami.Theme.backgroundColor
                    border.width: 1
                    border.color: Kirigami.Theme.highlightColor

                    Rectangle {
                        width: parent.width
                        height: Math.min(parent.height, Kirigami.Units.smallSpacing * 1.5)
                        color: Kirigami.Theme.highlightColor
                    }

                    QQC2.Label {
                        anchors.centerIn: parent
                        visible: parent.width > implicitWidth && parent.height > implicitHeight * 1.5
                        text: i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "percentage", "%1%", page.percent)
                        font.bold: true
                    }
                }
            }

            SliderRow {
                Layout.alignment: Qt.AlignTop
                title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Pause once this much is covered")
                description: page.percent >= 100
                    ? i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Konway pauses only when windows cover the whole screen.")
                    : i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Konway keeps running until windows cover %1% of the screen, like the one in the picture. Smaller windows never stop it.", page.percent)
                from: 5
                to: 100
                stepSize: 5
                value: page.percent
                formatter: v => i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "percentage", "%1%", Math.round(v))
                onValueEdited: v => page.cfg.cfg_pauseCoverPercent = Math.round(v)
            }
        }

        QQC2.Label {
            Layout.fillWidth: true
            visible: page.cfg.cfg_pauseWhenCovered
            text: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "All windows open on the same screen count together, and a maximized window counts as the whole screen. Minimized windows and panels do not count. While you are on the desktop or a panel, Konway keeps running.")
            wrapMode: Text.WordWrap
            font: Kirigami.Theme.smallFont
            opacity: 0.75
        }

        SwitchRow {
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Also pause whenever you use another app")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Stops as soon as any window has the focus, however small it is. Konway then runs only while you are on the desktop or a panel.")
            checked: page.cfg.cfg_pauseWhenHidden
            onToggled: on => page.cfg.cfg_pauseWhenHidden = on
        }
    }

    SettingGroup {
        visible: page.cfg.showAdvanced
        title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Fine-tuning")

        SliderRow {
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Coarser world")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Makes every cell this many times larger, so there is less to compute. The Cell size setting stays as it is.")
            from: 1
            to: 12
            stepSize: 1
            value: page.cfg.cfg_simDownscale
            formatter: v => v < 1.5 ? i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Off") : i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "multiplier", "%1×", Math.round(v))
            onValueEdited: v => page.cfg.cfg_simDownscale = Math.round(v)
        }

        SwitchRow {
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Wake up only as often as needed")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Matches Konway's internal timer to the speed you chose. Best left on.")
            checked: page.cfg.cfg_syncFpsWithTps
            onToggled: on => page.cfg.cfg_syncFpsWithTps = on
        }

        SettingRow {
            visible: !page.cfg.cfg_syncFpsWithTps
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Timer rate")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "How many times per second Konway checks whether a step is due.")

            QQC2.SpinBox {
                wheelEnabled: false
                from: 10
                to: 240
                editable: true
                value: page.cfg.cfg_maxFps
                Accessible.name: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Timer rate")
                onValueModified: {
                    page.cfg.cfg_maxFps = value;
                    value = Qt.binding(() => page.cfg.cfg_maxFps);
                }
            }
        }

        SwitchRow {
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Show technical details on the desktop")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Adds an overlay and writes to the system log. Useful when you report a problem.")
            checked: page.cfg.cfg_debugLogging
            onToggled: on => page.cfg.cfg_debugLogging = on
        }
    }
}
