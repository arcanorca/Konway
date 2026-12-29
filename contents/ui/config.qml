import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "components"
import "lib/looks.js" as Looks
import "lib/presets.js" as Presets
import "lib/rules.js" as Rules
import "lib/conwayQuotes.js" as QuoteData

Item {
    id: root

    // The Plasma dialog scrolls whatever is taller than itself. Asking for little keeps
    // the tabs, preview and buttons in place while only the page scrolls.
    implicitWidth: Kirigami.Units.gridUnit * 30
    implicitHeight: Kirigami.Units.gridUnit * 20

    property var configDialog
    property var wallpaperConfiguration
    property var parentLayout
    // Lets tests and tooling jump to a tab.
    property alias currentTabIndex: tabBar.currentIndex

    property string cfg_preset
    property bool cfg_debugLogging
    property string cfg_reseedRequest
    property string cfg_clockMode
    property double cfg_clockScale
    property string cfg_clockHourFormat
    property bool cfg_clockShowAmPm
    property bool cfg_clockLeadingZero
    property bool cfg_clockWhilePaused

    property int cfg_cellSize
    property int cfg_tps
    property bool cfg_wrapEdges
    property string cfg_ruleString
    property double cfg_initialDensity

    property bool cfg_autoInject
    property string cfg_injectionStyle
    property double cfg_liveliness
    property int cfg_injectIntervalMs
    property double cfg_minAliveRatio
    property double cfg_rarePatternChance
    property double cfg_forcedInjectChance

    property string cfg_injectorMode
    property string cfg_categoryWeights
    property string cfg_enabledCategories
    property int cfg_maxPatternSize
    property bool cfg_allowLargePatterns
    property string cfg_previewPatternId
    property string cfg_previewSeedRequest
    property bool cfg_cursorDrawEnabled
    property int cfg_cursorBrushSize

    property string cfg_palette
    property color cfg_aliveColor
    property color cfg_deadColor
    property color cfg_backgroundColor
    property string cfg_cellShape
    property bool cfg_dyingFadeEnabled
    property int cfg_dyingFadeTicks
    property string cfg_visualStyle
    property string cfg_flowColorSource
    property string cfg_kilimDye
    property bool cfg_smoothMotion

    property bool cfg_chillMode
    property double cfg_chillBreathing
    property bool cfg_chillSoftFade
    property bool cfg_chillGentleInjection
    property bool cfg_chillDimEnabled
    property double cfg_chillDimLevel
    property int cfg_chillDimStart
    property int cfg_chillDimEnd

    property bool cfg_photosensitiveSafe
    property double cfg_safeContrast
    property double cfg_safeSaturation
    property bool cfg_safeUltraLowTpsEnabled
    property double cfg_safeUltraLowTps

    property int cfg_simDownscale
    property bool cfg_syncFpsWithTps
    property int cfg_maxFps
    property bool cfg_pauseWhenHidden
    property bool cfg_pauseWhenCovered
    property int cfg_pauseCoverPercent

    // Shared by every tab: reveals the rarely needed controls.
    property bool showAdvanced: false

    property bool presetApplyInProgress: false
    property bool presetTrackingReady: false
    property string currentConwayQuote: ""

    readonly property var defaults: Presets.defaults
    readonly property var practicalPresetOrder: Presets.practicalPresetOrder
    readonly property var practicalPresets: Presets.practicalPresets

    readonly property var ruleMasks: Rules.parseRule(cfg_ruleString)
    // Classic's colors do not apply to the other looks; pictures use these two instead.
    readonly property bool classicLook: Looks.normalizeStyle(cfg_visualStyle) === "Classic"
    readonly property var lookColors: Looks.overlayColors(cfg_visualStyle, cfg_kilimDye)
    readonly property color inkColor: classicLook ? cfg_aliveColor : lookColors.ink
    readonly property color groundColor: classicLook ? cfg_backgroundColor : lookColors.ground

    readonly property var tabs: [
        { source: "configGeneral.qml", label: i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "@title:tab", "Start"), icon: "go-home", keys: ["reseedRequest", "clockMode", "clockHourFormat", "clockShowAmPm", "clockLeadingZero", "clockWhilePaused", "clockScale"] },
        { source: "configAppearance.qml", label: i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "@title:tab", "Look"), icon: "preferences-desktop-color", keys: ["visualStyle", "flowColorSource", "kilimDye", "smoothMotion", "palette", "aliveColor", "deadColor", "backgroundColor", "cellShape", "cellSize", "dyingFadeEnabled", "dyingFadeTicks"] },
        { source: "configActivity.qml", label: i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "@title:tab", "Life"), icon: "media-playback-start", keys: ["tps", "wrapEdges", "initialDensity", "autoInject", "injectionStyle", "liveliness", "injectIntervalMs", "minAliveRatio", "rarePatternChance", "forcedInjectChance", "injectorMode", "categoryWeights", "enabledCategories", "maxPatternSize", "allowLargePatterns", "previewPatternId", "cursorDrawEnabled", "cursorBrushSize"] },
        { source: "configRules.qml", label: i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "@title:tab", "Rules"), icon: "view-grid", keys: ["ruleString"] },
        { source: "configComfort.qml", label: i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "@title:tab", "Comfort"), icon: "weather-clear-night", keys: ["chillMode", "chillBreathing", "chillSoftFade", "chillGentleInjection", "chillDimEnabled", "chillDimLevel", "chillDimStart", "chillDimEnd", "photosensitiveSafe", "safeContrast", "safeSaturation", "safeUltraLowTpsEnabled", "safeUltraLowTps"] },
        { source: "configPerformance.qml", label: i18ndc("plasma_wallpaper_com.github.arcanorca.konway", "@title:tab", "Power"), icon: "battery-profile-powersave", keys: ["pauseWhenCovered", "pauseCoverPercent", "pauseWhenHidden", "simDownscale", "syncFpsWithTps", "maxFps", "debugLogging"] }
    ]
    readonly property var currentTab: tabs[tabBar.currentIndex]

    // Plasma 6.3 and older only hand over the dialog, not the configuration itself.
    readonly property var desktopConfiguration: wallpaperConfiguration
        || (configDialog ? configDialog.wallpaperConfiguration : null)

    function newToken() {
        return Date.now() + "-" + Math.floor(Math.random() * 1000000);
    }

    // These two act on the desktop right away, without Apply.
    function triggerReseed() {
        cfg_reseedRequest = newToken();
        if (desktopConfiguration) {
            desktopConfiguration["reseedRequest"] = cfg_reseedRequest;
        }
    }

    function plantPattern(patternId) {
        cfg_previewPatternId = patternId;
        cfg_previewSeedRequest = newToken();
        if (desktopConfiguration) {
            desktopConfiguration["previewPatternId"] = cfg_previewPatternId;
            desktopConfiguration["previewSeedRequest"] = cfg_previewSeedRequest;
        }
    }

    // Everything a profile decides. Safety and pause settings are the user's own.
    readonly property var profileKeys: [
        "cellSize", "tps", "initialDensity", "injectIntervalMs", "minAliveRatio", "rarePatternChance",
        "forcedInjectChance", "liveliness", "chillMode", "simDownscale", "syncFpsWithTps", "maxFps", "clockScale"
    ]

    function applyPracticalPreset(name) {
        const preset = practicalPresets[name];
        if (!preset) {
            return;
        }
        presetApplyInProgress = true;
        cfg_preset = name;
        cfg_autoInject = true;
        for (const key of profileKeys) {
            if (preset[key] !== undefined) {
                root["cfg_" + key] = preset[key];
            }
        }
        presetApplyInProgress = false;
    }

    function markPresetCustom() {
        if (presetTrackingReady && !presetApplyInProgress) {
            cfg_preset = "Custom";
        }
    }

    function resetKeys(keys) {
        for (const key of keys) {
            if (defaults[key] !== undefined) {
                root["cfg_" + key] = defaults[key];
            }
        }
    }

    function resetCurrentTab() {
        if (tabBar.currentIndex === 0) {
            applyPracticalPreset(defaults.preset);
        }
        resetKeys(currentTab.keys);
    }

    function resetAllDefaults() {
        presetApplyInProgress = true;
        for (const tab of tabs) {
            resetKeys(tab.keys);
        }
        cfg_preset = defaults.preset;
        presetApplyInProgress = false;
    }

    Component.onCompleted: {
        for (const key of profileKeys.concat(["autoInject"])) {
            root["cfg_" + key + "Changed"].connect(markPresetCustom);
        }
        const quotes = QuoteData.quotes;
        if (quotes && quotes.length > 0) {
            currentConwayQuote = quotes[Math.floor(Math.random() * quotes.length)];
        }
        presetTrackingReady = true;
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        QQC2.TabBar {
            id: tabBar
            Layout.fillWidth: true
            readonly property bool roomForText: width > Kirigami.Units.gridUnit * 31

            Repeater {
                model: root.tabs
                delegate: QQC2.TabButton {
                    required property var modelData
                    text: modelData.label
                    icon.name: modelData.icon
                    display: tabBar.roomForText ? QQC2.AbstractButton.TextBesideIcon : QQC2.AbstractButton.TextOnly
                }
            }
        }

        LivePreview {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.round(Math.max(Kirigami.Units.gridUnit * 5, Math.min(Kirigami.Units.gridUnit * 14, root.height * 0.22)))
            Layout.margins: Kirigami.Units.largeSpacing
            Layout.bottomMargin: 0

            look: Looks.normalizeStyle(root.cfg_visualStyle)
            colorFromKin: root.cfg_flowColorSource === "Family"
            dye: root.cfg_kilimDye
            smoothMotion: root.cfg_smoothMotion
            aliveColor: root.cfg_aliveColor
            deadColor: root.cfg_deadColor
            groundColor: root.cfg_backgroundColor
            cellShape: root.cfg_cellShape
            fading: root.cfg_dyingFadeEnabled || (root.cfg_chillMode && root.cfg_chillSoftFade)
            fadeTicks: root.cfg_chillMode && root.cfg_chillSoftFade ? Math.max(4, root.cfg_dyingFadeTicks) : root.cfg_dyingFadeTicks
            safe: root.cfg_photosensitiveSafe
            contrast: root.cfg_safeContrast
            saturation: root.cfg_safeSaturation
            cellSize: Math.max(2, root.cfg_cellSize) * Math.max(1, root.cfg_simDownscale)
            stepsPerSecond: root.cfg_photosensitiveSafe
                ? Math.min(12, root.cfg_tps * (root.cfg_safeUltraLowTpsEnabled ? root.cfg_safeUltraLowTps : 1))
                : root.cfg_tps
            bornMask: root.ruleMasks.born
            surviveMask: root.ruleMasks.survive
            wrap: root.cfg_wrapEdges
            liveliness: !root.cfg_autoInject ? -1 : (root.cfg_photosensitiveSafe ? Math.min(0.45, root.cfg_liveliness) : root.cfg_liveliness)
            // The dimming shows while its page is open, whatever the time.
            dim: root.cfg_chillMode && root.cfg_chillDimEnabled && root.currentTab.source === "configComfort.qml" ? root.cfg_chillDimLevel : 0

            QQC2.Label {
                anchors { left: parent.left; bottom: parent.bottom; margins: Kirigami.Units.smallSpacing }
                padding: Kirigami.Units.smallSpacing
                text: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Live preview at real size")
                font: Kirigami.Theme.smallFont
                color: "white"
                background: Rectangle {
                    radius: 4
                    color: Qt.rgba(0, 0, 0, 0.6)
                }
            }
        }

        Loader {
            id: pageLoader
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.topMargin: Kirigami.Units.smallSpacing

            readonly property string page: root.currentTab.source
            onPageChanged: setSource(page, { "cfg": root })
        }

        Kirigami.Separator {
            Layout.fillWidth: true
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.margins: Kirigami.Units.smallSpacing
            Layout.leftMargin: Kirigami.Units.largeSpacing
            spacing: Kirigami.Units.smallSpacing

            QQC2.Switch {
                text: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Show advanced settings")
                checked: root.showAdvanced
                onToggled: root.showAdvanced = checked
            }

            Item {
                Layout.fillWidth: true
            }

            QQC2.Button {
                text: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Reset This Tab")
                icon.name: "edit-undo"
                flat: true
                onClicked: root.resetCurrentTab()
            }

            QQC2.Button {
                text: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Reset All…")
                icon.name: "edit-reset"
                flat: true
                onClicked: resetAllDialog.open()
            }
        }
    }

    Kirigami.PromptDialog {
        id: resetAllDialog
        title: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Reset all settings?")
        subtitle: i18nd("plasma_wallpaper_com.github.arcanorca.konway", "Every Konway setting returns to its original value. Nothing changes on the desktop until you press Apply.")
        standardButtons: Kirigami.Dialog.Ok | Kirigami.Dialog.Cancel
        onAccepted: root.resetAllDefaults()
    }
}
