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
            return i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Off");
        }
        if (v < 0.20) {
            return i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Slight");
        }
        return v < 0.40 ? i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Gentle") : i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Deep");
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
        title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Zen mode")

        SwitchRow {
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Make the world calmer")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Softer movement, longer trails and gentler new life. The Zen profile turns this on too.")
            checked: page.zen
            onToggled: on => page.cfg.cfg_chillMode = on
        }

        SliderRow {
            visible: page.zen
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Breathing")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "The speed rises and falls slowly, like breath.")
            from: 0
            to: 0.6
            stepSize: 0.05
            value: page.cfg.cfg_chillBreathing
            formatter: v => page.breathingName(v)
            onValueEdited: v => page.cfg.cfg_chillBreathing = v
        }

        SwitchRow {
            visible: page.zen && page.cfg.classicLook
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Long, soft trails")
            checked: page.cfg.cfg_chillSoftFade
            onToggled: on => page.cfg.cfg_chillSoftFade = on
        }

        SwitchRow {
            visible: page.zen
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Gentle new life")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Mostly drifting gliders instead of sudden crowds.")
            checked: page.cfg.cfg_chillGentleInjection
            onToggled: on => page.cfg.cfg_chillGentleInjection = on
        }

        SwitchRow {
            visible: page.zen
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Dim in the evening")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Darkens the wallpaper during the hours you choose.")
            checked: page.cfg.cfg_chillDimEnabled
            onToggled: on => page.cfg.cfg_chillDimEnabled = on
        }

        SliderRow {
            visible: page.zen && page.cfg.cfg_chillDimEnabled
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "How dark")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "The preview above shows it now, whatever the time.")
            from: 0.05
            to: 0.80
            stepSize: 0.05
            value: page.cfg.cfg_chillDimLevel
            onValueEdited: v => page.cfg.cfg_chillDimLevel = v
        }

        SettingRow {
            visible: page.zen && page.cfg.cfg_chillDimEnabled
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Hours")
            description: page.cfg.cfg_chillDimStart === page.cfg.cfg_chillDimEnd
                ? i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Both times are the same, so the wallpaper never dims.") : ""
            warning: page.cfg.cfg_chillDimStart === page.cfg.cfg_chillDimEnd

            HourBox {
                hour: page.cfg.cfg_chillDimStart
                Accessible.name: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Dimming starts at")
                onPicked: newHour => page.cfg.cfg_chillDimStart = newHour
            }
            QQC2.Label {
                text: "–"
            }
            HourBox {
                hour: page.cfg.cfg_chillDimEnd
                Accessible.name: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Dimming ends at")
                onPicked: newHour => page.cfg.cfg_chillDimEnd = newHour
            }
        }
    }

    SettingGroup {
        title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Easy on the eyes")

        SwitchRow {
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Reduce contrast and flicker")
            description: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Softens the colors, keeps the speed at 12 steps per second or less, and adds new life more slowly. This lowers the strain of flashing cells but is not a medical safeguard.")
            checked: page.gentle
            onToggled: on => page.cfg.cfg_photosensitiveSafe = on
        }

        SliderRow {
            visible: page.gentle
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Contrast")
            from: 0.40
            to: 1
            value: page.cfg.cfg_safeContrast
            onValueEdited: v => page.cfg.cfg_safeContrast = v
        }

        SliderRow {
            visible: page.gentle
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Color strength")
            value: page.cfg.cfg_safeSaturation
            onValueEdited: v => page.cfg.cfg_safeSaturation = v
        }

        SwitchRow {
            visible: page.gentle
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Slow it down further")
            checked: page.cfg.cfg_safeUltraLowTpsEnabled
            onToggled: on => page.cfg.cfg_safeUltraLowTpsEnabled = on
        }

        SliderRow {
            visible: page.gentle && page.cfg.cfg_safeUltraLowTpsEnabled
            title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Share of normal speed")
            from: 0.10
            to: 0.95
            value: page.cfg.cfg_safeUltraLowTps
            onValueEdited: v => page.cfg.cfg_safeUltraLowTps = v
        }
    }
}
