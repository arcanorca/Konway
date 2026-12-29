import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "components"

PageScroll {
    id: page

    readonly property bool zen: cfg.cfg_chillMode
    readonly property bool gentle: cfg.cfg_photosensitiveSafe

    function hourText(hour) {
        return Qt.locale().toString(new Date(2026, 0, 1, hour, 0), Qt.locale().timeFormat(Locale.ShortFormat));
    }

    function breathingName(v) {
        if (v < 0.02) {
            return L10n.tr("Off");
        }
        if (v < 0.20) {
            return L10n.tr("Slight");
        }
        return v < 0.40 ? L10n.tr("Gentle") : L10n.tr("Deep");
    }

    component HourBox: QQC2.ComboBox {
        id: hourBox
        wheelEnabled: false
        property int hour: 0
        signal picked(int newHour)
        model: Array.from({ length: 24 }, (_, h) => page.hourText(h))
        currentIndex: hour
        onActivated: index => {
            picked(index);
            currentIndex = Qt.binding(() => hourBox.hour);
        }
    }

    SettingGroup {
        title: L10n.tr("Zen mode")

        SwitchRow {
            title: L10n.tr("Make the world calmer")
            description: L10n.tr("Softer movement, longer trails and gentler new life. The Zen profile turns this on too.")
            checked: page.zen
            onToggled: on => page.cfg.cfg_chillMode = on
        }

        SliderRow {
            visible: page.zen
            title: L10n.tr("Breathing")
            description: L10n.tr("The speed rises and falls slowly, like breath.")
            from: 0
            to: 0.6
            stepSize: 0.05
            value: page.cfg.cfg_chillBreathing
            formatter: v => page.breathingName(v)
            onValueEdited: v => page.cfg.cfg_chillBreathing = v
        }

        SwitchRow {
            visible: page.zen && page.cfg.classicLook
            title: L10n.tr("Long, soft trails")
            checked: page.cfg.cfg_chillSoftFade
            onToggled: on => page.cfg.cfg_chillSoftFade = on
        }

        SwitchRow {
            visible: page.zen
            title: L10n.tr("Gentle new life")
            description: L10n.tr("Mostly drifting gliders instead of sudden crowds.")
            checked: page.cfg.cfg_chillGentleInjection
            onToggled: on => page.cfg.cfg_chillGentleInjection = on
        }

        SwitchRow {
            visible: page.zen
            title: L10n.tr("Dim in the evening")
            description: L10n.tr("Darkens the wallpaper during the hours you choose.")
            checked: page.cfg.cfg_chillDimEnabled
            onToggled: on => page.cfg.cfg_chillDimEnabled = on
        }

        SliderRow {
            visible: page.zen && page.cfg.cfg_chillDimEnabled
            title: L10n.tr("How dark")
            description: L10n.tr("The preview above shows it now, whatever the time.")
            from: 0.05
            to: 0.80
            stepSize: 0.05
            value: page.cfg.cfg_chillDimLevel
            onValueEdited: v => page.cfg.cfg_chillDimLevel = v
        }

        SettingRow {
            visible: page.zen && page.cfg.cfg_chillDimEnabled
            title: L10n.tr("Hours")
            description: page.cfg.cfg_chillDimStart === page.cfg.cfg_chillDimEnd
                ? L10n.tr("Both times are the same, so the wallpaper never dims.") : ""
            warning: page.cfg.cfg_chillDimStart === page.cfg.cfg_chillDimEnd

            HourBox {
                hour: page.cfg.cfg_chillDimStart
                Accessible.name: L10n.tr("Dimming starts at")
                onPicked: newHour => page.cfg.cfg_chillDimStart = newHour
            }
            QQC2.Label {
                text: "–"
            }
            HourBox {
                hour: page.cfg.cfg_chillDimEnd
                Accessible.name: L10n.tr("Dimming ends at")
                onPicked: newHour => page.cfg.cfg_chillDimEnd = newHour
            }
        }
    }

    SettingGroup {
        title: L10n.tr("Easy on the eyes")

        SwitchRow {
            title: L10n.tr("Reduce contrast and flicker")
            description: L10n.tr("Softens the colors, keeps the speed at 12 steps per second or less, and adds new life more slowly. This lowers the strain of flashing cells but is not a medical safeguard.")
            checked: page.gentle
            onToggled: on => page.cfg.cfg_photosensitiveSafe = on
        }

        SliderRow {
            visible: page.gentle
            title: L10n.tr("Contrast")
            from: 0.40
            to: 1
            value: page.cfg.cfg_safeContrast
            onValueEdited: v => page.cfg.cfg_safeContrast = v
        }

        SliderRow {
            visible: page.gentle
            title: L10n.tr("Color strength")
            value: page.cfg.cfg_safeSaturation
            onValueEdited: v => page.cfg.cfg_safeSaturation = v
        }

        SwitchRow {
            visible: page.gentle
            title: L10n.tr("Slow it down further")
            checked: page.cfg.cfg_safeUltraLowTpsEnabled
            onToggled: on => page.cfg.cfg_safeUltraLowTpsEnabled = on
        }

        SliderRow {
            visible: page.gentle && page.cfg.cfg_safeUltraLowTpsEnabled
            title: L10n.tr("Share of normal speed")
            from: 0.10
            to: 0.95
            value: page.cfg.cfg_safeUltraLowTps
            onValueEdited: v => page.cfg.cfg_safeUltraLowTps = v
        }
    }
}
