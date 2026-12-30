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

    property string cfg_language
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
    property double cfg_previewSize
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
    property string cfg_flowPalette
    property string cfg_flowColors
    property string cfg_kilimDye
    property string cfg_kilimColors
    property string cfg_familyColors
    property string cfg_kilimPattern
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

    LayoutMirroring.enabled: L10n.rightToLeft
    LayoutMirroring.childrenInherit: true
    Binding {
        target: L10n
        property: "language"
        value: root.cfg_language
    }

    // Shared by every tab: reveals the rarely needed controls.
    property bool showAdvanced: false

    property bool presetApplyInProgress: false
    property bool presetTrackingReady: false
    property string currentConwayQuote: ""

    readonly property var defaults: Presets.defaults
    readonly property var practicalPresetOrder: Presets.practicalPresetOrder
    readonly property var practicalPresets: Presets.practicalPresets

    readonly property var rule: Rules.parseRule(cfg_ruleString)
    SystemColors { id: systemPalette }
    readonly property string systemColors: systemPalette.list
    // Names, or lists of colors for the user's own and those of the system.
    readonly property string kilimDye: Looks.chosen(cfg_kilimDye, cfg_kilimColors, systemColors)
    readonly property string flowPalette: Looks.chosen(cfg_flowPalette, cfg_flowColors, systemColors)
    // Own family colors stay at hand while the window is open, even when they are switched off.
    property string lastFamilyColors: ""
    // Classic's own colors were asked for, although they still are those of a palette.
    property bool ownPaletteOpen: false
    // Classic's colors do not apply to the other looks; pictures use these two instead.
    readonly property bool classicLook: Looks.normalizeStyle(cfg_visualStyle) === "Classic"
    readonly property var lookColors: Looks.overlayColors(cfg_visualStyle, kilimDye, flowPalette)
    readonly property color inkColor: classicLook ? cfg_aliveColor : lookColors.ink
    readonly property var familyColors: Looks.familyColors(cfg_familyColors, Looks.normalizeStyle(cfg_visualStyle), kilimDye, flowPalette, cfg_aliveColor, cfg_deadColor)
    readonly property color groundColor: classicLook ? cfg_backgroundColor : lookColors.ground

    // `advanced` marks the tabs on which "Show advanced settings" reveals something.
    readonly property var tabs: [
        { source: "configGeneral.qml", icon: "go-home", keys: ["reseedRequest", "clockMode", "clockHourFormat", "clockShowAmPm", "clockLeadingZero", "clockWhilePaused", "clockScale", "language"] },
        { source: "configAppearance.qml", icon: "preferences-desktop-color", keys: ["visualStyle", "flowColorSource", "flowPalette", "flowColors", "kilimDye", "kilimColors", "kilimPattern", "familyColors", "smoothMotion", "palette", "aliveColor", "deadColor", "backgroundColor", "cellShape", "cellSize", "dyingFadeEnabled", "dyingFadeTicks"] },
        { source: "configRules.qml", icon: "view-grid", advanced: true, keys: ["ruleString"] },
        { source: "configActivity.qml", icon: "media-playback-start", advanced: true, keys: ["tps", "wrapEdges", "initialDensity", "autoInject", "injectionStyle", "liveliness", "injectIntervalMs", "minAliveRatio", "rarePatternChance", "forcedInjectChance", "injectorMode", "categoryWeights", "enabledCategories", "maxPatternSize", "allowLargePatterns", "previewPatternId", "cursorDrawEnabled", "cursorBrushSize"] },
        { source: "configComfort.qml", icon: "weather-clear-night", keys: ["chillMode", "chillBreathing", "chillSoftFade", "chillGentleInjection", "chillDimEnabled", "chillDimLevel", "chillDimStart", "chillDimEnd", "photosensitiveSafe", "safeContrast", "safeSaturation", "safeUltraLowTpsEnabled", "safeUltraLowTps"] },
        { source: "configPerformance.qml", icon: "battery-profile-powersave", advanced: true, keys: ["pauseWhenCovered", "pauseCoverPercent", "pauseWhenHidden", "simDownscale", "syncFpsWithTps", "maxFps", "debugLogging"] }
    ]
    // Apart from `tabs`, so that another language does not rebuild the tab bar.
    readonly property var tabLabels: [
        L10n.trc("@title:tab", "Start"),
        L10n.trc("@title:tab", "Look"),
        L10n.trc("@title:tab", "Rules"),
        L10n.trc("@title:tab", "Life"),
        L10n.trc("@title:tab", "Comfort"),
        L10n.trc("@title:tab", "Power")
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

    // The live preview's share of the window's height, 0 when it is closed. Like the two
    // above it is saved at once, so resizing never asks for Apply.
    property real previewSize: cfg_previewSize
    readonly property real smallestPreview: Kirigami.Units.gridUnit * 3
    readonly property real largestPreview: Math.max(smallestPreview, height - Kirigami.Units.gridUnit * 13)

    function resizePreview(newHeight) {
        // Less than half of the smallest size closes it.
        previewSize = newHeight < smallestPreview / 2 ? 0
            : Math.max(smallestPreview, Math.min(largestPreview, newHeight)) / Math.max(1, height);
    }

    function savePreviewSize() {
        const size = previewSize;
        if (desktopConfiguration) {
            desktopConfiguration["previewSize"] = size;
            // Plasma itself writes to disk only on Apply.
            if (typeof desktopConfiguration.writeConfig === "function") {
                desktopConfiguration.writeConfig();
            }
        }
        cfg_previewSize = size;
        previewSize = Qt.binding(() => cfg_previewSize);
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
        if (keys.includes("palette")) {
            ownPaletteOpen = false;
        }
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
            // Icons go first when the longest name would not fit beside one.
            readonly property real longestName: Math.max(...root.tabLabels.map(label => tabFont.advanceWidth(label)))
            readonly property bool roomForIcons: width / root.tabs.length
                > longestName + Kirigami.Units.iconSizes.smallMedium + Kirigami.Units.gridUnit * 1.5

            FontMetrics {
                id: tabFont
                font: tabBar.font
            }

            Repeater {
                model: root.tabs
                delegate: QQC2.TabButton {
                    required property var modelData
                    required property int index
                    text: root.tabLabels[index]
                    icon.name: modelData.icon
                    display: tabBar.roomForIcons ? QQC2.AbstractButton.TextBesideIcon : QQC2.AbstractButton.TextOnly
                }
            }
        }

        LivePreview {
            id: livePreview
            visible: root.previewSize > 0
            Layout.fillWidth: true
            Layout.preferredHeight: Math.round(Math.max(root.smallestPreview, Math.min(root.largestPreview, root.height * root.previewSize)))
            Layout.margins: Kirigami.Units.largeSpacing
            Layout.bottomMargin: 0

            look: Looks.normalizeStyle(root.cfg_visualStyle)
            colorFromKin: root.cfg_flowColorSource === "Family"
            flowPalette: root.flowPalette
            dye: root.kilimDye
            ownFamilyColors: root.cfg_familyColors
            pattern: root.cfg_kilimPattern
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
            rule: root.rule
            wrap: root.cfg_wrapEdges
            liveliness: !root.cfg_autoInject ? -1 : (root.cfg_photosensitiveSafe ? Math.min(0.45, root.cfg_liveliness) : root.cfg_liveliness)
            // The dimming shows while its page is open, whatever the time.
            dim: root.cfg_chillMode && root.cfg_chillDimEnabled && root.currentTab.source === "configComfort.qml" ? root.cfg_chillDimLevel : 0

            QQC2.Label {
                anchors { left: parent.left; bottom: parent.bottom; margins: Kirigami.Units.smallSpacing }
                padding: Kirigami.Units.smallSpacing
                text: L10n.tr("Live preview at real size")
                font: Kirigami.Theme.smallFont
                color: "white"
                background: Rectangle {
                    radius: 4
                    color: Qt.rgba(0, 0, 0, 0.6)
                }
            }
        }

        PreviewHandle {
            Layout.fillWidth: true
            Layout.leftMargin: Kirigami.Units.largeSpacing
            Layout.rightMargin: Kirigami.Units.largeSpacing
            open: root.previewSize > 0
            onDragged: distance => root.resizePreview((root.previewSize > 0 ? livePreview.height : 0) + distance)
            onDropped: root.savePreviewSize()
            onToggled: {
                root.previewSize = root.previewSize > 0 ? 0 : root.defaults.previewSize;
                root.savePreviewSize();
            }
        }

        Loader {
            id: pageLoader
            Layout.fillWidth: true
            Layout.fillHeight: true

            readonly property string page: root.currentTab.source
            onPageChanged: setSource(page, { "cfg": root })
        }

        Kirigami.Separator {
            Layout.fillWidth: true
        }

        RowLayout {
            id: footer
            // Long languages keep the icons of the two buttons and show their names on hover.
            readonly property bool roomForNames: root.width > advancedSwitch.implicitWidth + Kirigami.Units.gridUnit * 6
                + tabFont.advanceWidth(resetTabButton.text) + tabFont.advanceWidth(resetAllButton.text)
            Layout.fillWidth: true
            Layout.margins: Kirigami.Units.smallSpacing
            Layout.leftMargin: Kirigami.Units.largeSpacing
            spacing: Kirigami.Units.smallSpacing

            QQC2.Switch {
                id: advancedSwitch
                visible: root.currentTab.advanced === true
                text: L10n.tr("Show advanced settings")
                checked: root.showAdvanced
                onToggled: root.showAdvanced = checked
            }

            Item {
                Layout.fillWidth: true
            }

            QQC2.Button {
                id: resetTabButton
                display: footer.roomForNames ? QQC2.AbstractButton.TextBesideIcon : QQC2.AbstractButton.IconOnly
                QQC2.ToolTip.text: text
                QQC2.ToolTip.visible: !footer.roomForNames && hovered
                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                text: L10n.tr("Reset This Tab")
                icon.name: "edit-undo"
                flat: true
                onClicked: root.resetCurrentTab()
            }

            QQC2.Button {
                id: resetAllButton
                display: footer.roomForNames ? QQC2.AbstractButton.TextBesideIcon : QQC2.AbstractButton.IconOnly
                QQC2.ToolTip.text: text
                QQC2.ToolTip.visible: !footer.roomForNames && hovered
                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                text: L10n.tr("Reset All…")
                icon.name: "edit-reset"
                flat: true
                onClicked: resetAllDialog.open()
            }
        }
    }

    Kirigami.PromptDialog {
        id: resetAllDialog
        title: L10n.tr("Reset all settings?")
        subtitle: L10n.tr("Every Konway setting returns to its original value. Nothing changes on the desktop until you press Apply.")
        standardButtons: Kirigami.Dialog.Ok | Kirigami.Dialog.Cancel
        onAccepted: root.resetAllDefaults()
    }
}
