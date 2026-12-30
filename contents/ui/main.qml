import QtQuick
import QtQuick.Window
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import "../patterns/patternData.js" as PatternData
import "lib/mainConstants.js" as MainConstants
import "lib/activityMap.js" as ActivityMap
import "lib/chill.js" as Chill
import "lib/clockFormat.js" as ClockFormat
import "lib/looks.js" as Looks
import "lib/miniLife.js" as MiniLife
import "lib/rules.js" as Rules
import "lib/startup.js" as Startup
import "components"

WallpaperItem {
    id: root

    readonly property var paletteDefaults: MainConstants.paletteDefaults
    readonly property var coreCuratedIds: MainConstants.coreCuratedIds
    readonly property var clockGlyphs: MainConstants.clockGlyphs
    readonly property var miniClockGlyphs: MainConstants.miniClockGlyphs
    readonly property var ampmGlyphs: MainConstants.ampmGlyphs
    readonly property var defaultCategoryWeights: MainConstants.defaultCategoryWeights

    property var patternCatalog: []
    property var patternById: ({})

    property bool simulationInitialized: false
    property bool currentStateIsA: true

    // Cells waiting in stampCanvas carry the number of the call that queued them: painted once
    // the canvas has drawn them, applied once a generation has consumed them. Numbers rather
    // than flags, because a drag keeps adding cells while earlier ones are still on their way.
    property int stampQueuedSeq: 0
    property int stampPaintedSeq: 0
    property int stampAppliedSeq: 0
    readonly property bool stampPainted: stampPaintedSeq > stampAppliedSeq
    readonly property bool stampApplied: stampAppliedSeq === stampQueuedSeq
    // A generation was scheduled and the scene has not been rendered since. Stepping again
    // before that would overwrite a generation nobody computed.
    property bool framePending: false
    // The first generations always run, so a paused wallpaper has something to show.
    readonly property int settleGenerations: 12
    property bool worldSettled: false
    property int settleAt: settleGenerations
    property bool pendingResetRequested: false
    property string pendingResetReason: ""

    property real randomSeed: 0.0
    property int generation: 0
    // Drifts through the hues so that seeds planted at the same spot differ over time.
    readonly property real lineageEpoch: (generation * 0.0137) % 1.0
    property int inactivityCounter: 0
    property int stepsSincePatternInjection: 0
    property int rescueCooldownSteps: 0

    property bool seedModeA: false
    property bool seedModeB: false
    property bool applyStampA: false
    property bool applyStampB: false

    property bool clockRegionValid: false
    property int clockRegionX: 0
    property int clockRegionY: 0
    property int clockRegionW: 0
    property int clockRegionH: 0
    property int clockLastMinuteToken: -1
    property string clockLastText: ""
    property var clockCurrentCells: []
    property var clockPreviousCells: []
    property var clockNextCells: []
    property var clockRenderCells: []
    property int clockTransitionStep: 0
    property int clockTransitionTotalSteps: 6
    property int clockBarrierPadding: Math.max(2, Math.min(8, Math.round(2 * cfgClockScale)))
    property int clockBarrierThickness: Math.max(1, Math.round(cfgClockScale))

    property string lastPreviewSeedRequest: ""
    property string lastReseedRequest: ""

    property bool cfgDebug: cfgBool("debugLogging", false)
    property string cfgReseedRequest: cfgString("reseedRequest", "")
    property string cfgClockMode: cfgString("clockMode", "Off")
    property real cfgClockScale: cfgReal("clockScale", 1.0, 0.35, 2.0)
    property string cfgClockHourFormat: cfgString("clockHourFormat", "24h")
    property bool cfgClockShowAmPm: cfgBool("clockShowAmPm", true)
    property bool cfgClockLeadingZero: cfgBool("clockLeadingZero", false)
    property bool cfgClockWhilePaused: cfgBool("clockWhilePaused", true)
    property bool clockUse12h: cfgClockHourFormat === "12h"

    property int cfgCellSize: cfgInt("cellSize", 10, 2, 64)
    property int cfgTps: cfgInt("tps", 3, 1, 20)
    property bool cfgWrapEdges: cfgBool("wrapEdges", true)
    property string cfgRuleString: cfgString("ruleString", "B3/S23")
    // Startup seeding intensity dial (0.05..1.00). Mapped to effective alive-cell coverage.
    property real cfgInitialDensity: cfgReal("initialDensity", 0.50, 0.05, 1.00)
    property real startupCoverage: Startup.coverageFromIntensity(cfgInitialDensity)

    property bool cfgAutoInject: cfgBool("autoInject", true)
    property int cfgInjectIntervalMs: cfgInt("injectIntervalMs", 2000, 500, 120000)
    property real cfgMinAliveRatio: cfgReal("minAliveRatio", 0.20, 0.01, 0.95)
    property real cfgRarePatternChance: cfgReal("rarePatternChance", 0.10, 0.0, 1.0)
    property real cfgForcedInjectChance: cfgReal("forcedInjectChance", 0.10, 0.0, 1.0)
    property string cfgInjectionStyle: cfgString("injectionStyle", "Adaptive")
    property real cfgLiveliness: cfgReal("liveliness", 0.5, 0.0, 1.0)

    property string cfgInjectorMode: cfgString("injectorMode", "Mixed")
    property string cfgCategoryWeights: cfgString("categoryWeights", "{\"gliders\":1.1,\"spaceships\":1.0,\"methuselahs\":0.8,\"oscillators\":0.6,\"guns\":0.12,\"still_lifes\":0.25}")
    property string cfgEnabledCategories: cfgStringOrEmpty("enabledCategories", "gliders,spaceships,methuselahs,oscillators,guns,still_lifes")
    property int cfgMaxPatternSize: cfgInt("maxPatternSize", 96, 8, 4096)
    property bool cfgAllowLargePatterns: cfgBool("allowLargePatterns", false)
    property string cfgPreviewPatternId: cfgString("previewPatternId", "glider")
    property string cfgPreviewSeedRequest: cfgString("previewSeedRequest", "")
    property bool cfgCursorDrawEnabled: cfgBool("cursorDrawEnabled", true)
    property int cfgCursorBrushSize: cfgInt("cursorBrushSize", 2, 1, 12)

    property string cfgPalette: cfgString("palette", "Calm Dark")
    property color cfgAliveColor: cfgColor("aliveColor", paletteColor("alive"))
    property color cfgDeadColor: cfgColor("deadColor", paletteColor("dead"))
    property color cfgBackgroundColor: cfgColor("backgroundColor", paletteColor("bg"))
    property string cfgCellShape: cfgString("cellShape", "Go Board")
    property bool cfgDyingFadeEnabled: cfgBool("dyingFadeEnabled", true)
    property int cfgDyingFadeTicks: cfgInt("dyingFadeTicks", 1, 1, 8)
    property string cfgVisualStyle: Looks.normalizeStyle(cfgString("visualStyle", "Classic"))
    property string cfgFlowColorSource: cfgString("flowColorSource", "Place")
    property string cfgKilimDye: cfgString("kilimDye", "Madder")
    property string cfgKilimPattern: cfgString("kilimPattern", "Diamond")
    property bool cfgSmoothMotion: cfgBool("smoothMotion", true)
    // Flow and Kilim colour cells by lineage, which the step shader only tracks on request.
    property bool livingLook: cfgVisualStyle !== "Classic"
    property var livingLookColors: Looks.overlayColors(cfgVisualStyle, cfgKilimDye)
    property color worldInkColor: livingLook ? livingLookColors.ink : cfgAliveColor
    property color worldDeadColor: livingLook ? livingLookColors.ground : cfgDeadColor
    property color worldGroundColor: livingLook ? livingLookColors.ground : cfgBackgroundColor

    property bool cfgPhotoSafe: cfgBool("photosensitiveSafe", false)
    property real cfgSafeContrast: cfgReal("safeContrast", 0.78, 0.4, 1.0)
    property real cfgSafeSaturation: cfgReal("safeSaturation", 0.50, 0.0, 1.0)
    property bool cfgSafeUltraLowTpsEnabled: cfgBool("safeUltraLowTpsEnabled", false)
    property real cfgSafeUltraLowTps: cfgReal("safeUltraLowTps", 0.5, 0.1, 0.99)

    property int cfgSimDownscale: cfgInt("simDownscale", 1, 1, 12)
    property bool cfgSyncFpsWithTps: cfgBool("syncFpsWithTps", true)
    property int cfgMaxFps: cfgInt("maxFps", 60, 10, 240)
    property bool cfgPauseWhenHidden: cfgBool("pauseWhenHidden", false)
    property bool cfgPauseWhenCovered: cfgBool("pauseWhenCovered", true)
    property int cfgPauseCoverPercent: cfgInt("pauseCoverPercent", 90, 5, 100)

    property bool cfgChillMode: cfgBool("chillMode", false)
    property real cfgChillBreathing: cfgReal("chillBreathing", 0.25, 0.0, 0.6)
    property bool cfgChillSoftFade: cfgBool("chillSoftFade", true)
    property bool cfgChillGentleInjection: cfgBool("chillGentleInjection", true)
    property bool cfgChillDimEnabled: cfgBool("chillDimEnabled", false)
    property real cfgChillDimLevel: cfgReal("chillDimLevel", 0.35, 0.05, 0.8)
    property int cfgChillDimStart: cfgInt("chillDimStart", 21, 0, 23)
    property int cfgChillDimEnd: cfgInt("chillDimEnd", 6, 0, 23)
    property real chillTempoFactor: 1.0
    property real chillDimAmount: 0.0
    property real chillTempoActive: cfgChillMode ? chillTempoFactor : 1.0
    property bool chillFadeActive: cfgChillMode && cfgChillSoftFade
    property bool effectiveDyingFadeEnabled: cfgDyingFadeEnabled || chillFadeActive
    property int effectiveDyingFadeTicks: chillFadeActive ? Math.max(cfgDyingFadeTicks, 4) : cfgDyingFadeTicks

    property int effectiveCellSize: cfgCellSize
    property real effectiveTps: cfgPhotoSafe
        ? Math.max(
            0.1,
            Math.min(
                12.0,
                cfgTps * (cfgSafeUltraLowTpsEnabled ? cfgSafeUltraLowTps : 1.0) * chillTempoActive
            )
        )
        : Math.max(0.1, cfgTps * chillTempoActive)
    property int simCellBudget: 450000
    property int maxSafetyDownscale: 12
    property int effectiveSimDownscale: safeSimDownscaleForBudget(cfgSimDownscale)
    // Timer rate behind the simulation. Four checks per generation keep the tempo even.
    property int effectiveStepRate: Math.max(
        Math.ceil(effectiveTps),
        cfgSyncFpsWithTps ? Math.max(2, Math.ceil(effectiveTps * 4.0)) : cfgMaxFps
    )
    property int effectiveInjectIntervalMs: cfgPhotoSafe ? Math.max(2500, cfgInjectIntervalMs) : cfgInjectIntervalMs
    property real stepBudget: 0.0

    property int viewportWidthPx: Math.max(1, Math.round(width))
    property int viewportHeightPx: Math.max(1, Math.round(height))
    property int simGridWidth: Math.max(32, Math.floor(viewportWidthPx / Math.max(1, effectiveCellSize * effectiveSimDownscale)))
    property int simGridHeight: Math.max(32, Math.floor(viewportHeightPx / Math.max(1, effectiveCellSize * effectiveSimDownscale)))

    // Some multi-monitor setups report `visible` unreliably per wallpaper instance.
    // Use geometry-based readiness instead of item visibility for simulation gating.
    property bool sceneVisible: opacity > 0.0 && width > 8 && height > 8
    property bool appActive: Qt.application.state === Qt.ApplicationActive
    property real coveredFraction: coverageLoader.item ? coverageLoader.item.coveredFraction : 0.0
    // Plasma turns active when the desktop is shown or clicked, so the world moves again then.
    property bool pausedByCoverage: cfgPauseWhenCovered && !appActive
        && coveredFraction * 100.0 >= cfgPauseCoverPercent - 0.01
    property bool pausedByInactivity: cfgPauseWhenHidden && !appActive
    // The desktop cannot be active behind a lock screen, so a missed unlock signal is harmless.
    property bool pausedByLock: !!lockLoader.item && lockLoader.item.locked && !appActive
    property bool pauseRequested: pausedByCoverage || pausedByInactivity || pausedByLock
    property bool graphicsSupported: GraphicsInfo.api !== GraphicsInfo.Software
    property bool renderRunning: sceneVisible && graphicsSupported && (!pauseRequested || !worldSettled)
    // Nothing has been drawn for a while: on Wayland the screen is off, locked or hidden.
    // No generation can pass, so nothing may be measured or queued for the next one either.
    property bool frameStalled: false
    property bool worldMoving: renderRunning && !frameStalled
    // A paused world keeps its last frame on screen.
    property bool worldVisible: simulationInitialized && graphicsSupported
    property bool clockModeEnabled: cfgClockMode === "Hybrid Local Time"
    property var activeRule: Rules.parseRule(cfgRuleString)
    property bool lifeRuleActive: activeRule.normalized === Rules.LIFE
    readonly property bool gliderFlies: MiniLife.carriesGlider(activeRule.born, activeRule.survive)

    // Adaptive injector: tile-level activity model fed by the GPU tile probe.
    // The Classic injector reads the same map to see how much of the screen has life.
    property int activityCols: ActivityMap.tileCountsFor(simGridWidth, simGridHeight).cols
    property int activityRows: ActivityMap.tileCountsFor(simGridWidth, simGridHeight).rows
    property var activityState: null
    property bool tileProbeInFlight: false
    property int tileProbeRequestId: 0
    property int tileProbeFailureStreak: 0
    property real tileProbeNonce: 0.0
    property var activityInfo: ({ occupancy: 0, hotCoverage: 0, pressure: 0, stale: 0 })
    property bool tileProbeHealthy: tileProbeFailureStreak < 5
    property bool adaptiveWanted: cfgAutoInject && cfgInjectionStyle !== "Classic"
    property bool adaptiveInjectionActive: adaptiveWanted && tileProbeHealthy
    property bool classicInjectionActive: cfgAutoInject && !adaptiveInjectionActive
    property real effectiveLiveliness: cfgPhotoSafe ? Math.min(cfgLiveliness, 0.45) : cfgLiveliness
    property int adaptiveTickMs: Math.max(700, Math.min(4000, Math.round(6000 / Math.max(0.5, effectiveTps))))
    property int tileProbeIntervalMs: Math.max(600, Math.min(3000, Math.round(2400 / Math.max(0.5, effectiveTps))))

    function cfgValue(name, fallback) {
        const value = configuration[name];
        if (value === undefined || value === null || value === "") {
            return fallback;
        }
        return value;
    }

    function cfgBool(name, fallback) {
        const value = cfgValue(name, fallback);
        if (typeof value === "boolean") {
            return value;
        }
        const lower = String(value).toLowerCase();
        return lower === "true" || lower === "1";
    }

    function cfgInt(name, fallback, minValue, maxValue) {
        const value = Number(cfgValue(name, fallback));
        if (!Number.isFinite(value)) {
            return fallback;
        }
        return Math.max(minValue, Math.min(maxValue, Math.round(value)));
    }

    function cfgReal(name, fallback, minValue, maxValue) {
        const value = Number(cfgValue(name, fallback));
        if (!Number.isFinite(value)) {
            return fallback;
        }
        return Math.max(minValue, Math.min(maxValue, value));
    }

    function cfgString(name, fallback) {
        return String(cfgValue(name, fallback));
    }

    // For settings where an empty string is a deliberate choice, not a missing value.
    function cfgStringOrEmpty(name, fallback) {
        const value = configuration[name];
        return value === undefined || value === null ? fallback : String(value);
    }

    function cfgColor(name, fallback) {
        const value = configuration[name];
        if (value === undefined || value === null || String(value).length === 0) {
            return fallback;
        }
        return value;
    }

    function paletteColor(key) {
        const selected = paletteDefaults[cfgPalette] || paletteDefaults["Calm Dark"];
        return selected[key];
    }

    function logDebug(message) {
        if (cfgDebug) {
            console.log("[konway] " + message);
        }
    }

    function clamp01(value) {
        return Math.max(0.0, Math.min(1.0, Number(value)));
    }

    function safeSimDownscaleForBudget(requestedDownscale) {
        let downscale = Math.max(1, Math.min(maxSafetyDownscale, Math.round(Number(requestedDownscale))));
        const cellSize = Math.max(1, effectiveCellSize);
        const viewportW = Math.max(1, Math.round(width));
        const viewportH = Math.max(1, Math.round(height));

        let gridW = Math.max(32, Math.floor(viewportW / Math.max(1, cellSize * downscale)));
        let gridH = Math.max(32, Math.floor(viewportH / Math.max(1, cellSize * downscale)));
        let cells = gridW * gridH;

        while (cells > simCellBudget && downscale < maxSafetyDownscale) {
            downscale += 1;
            gridW = Math.max(32, Math.floor(viewportW / Math.max(1, cellSize * downscale)));
            gridH = Math.max(32, Math.floor(viewportH / Math.max(1, cellSize * downscale)));
            cells = gridW * gridH;
        }

        return downscale;
    }

    function applySafeSaturation(colorValue) {
        const luma = colorValue.r * 0.2126 + colorValue.g * 0.7152 + colorValue.b * 0.0722;
        const sat = cfgPhotoSafe ? clamp01(cfgSafeSaturation) : 1.0;
        const r = luma + (colorValue.r - luma) * sat;
        const g = luma + (colorValue.g - luma) * sat;
        const b = luma + (colorValue.b - luma) * sat;
        return Qt.rgba(clamp01(r), clamp01(g), clamp01(b), colorValue.a);
    }

    function renderPaletteActivity(activity, alpha) {
        const contrast = cfgPhotoSafe ? clamp01(cfgSafeContrast) : 1.0;
        const centered = (clamp01(activity) - 0.5) * contrast + 0.5;
        const balanced = clamp01(centered);
        let r = worldDeadColor.r + (worldInkColor.r - worldDeadColor.r) * balanced;
        let g = worldDeadColor.g + (worldInkColor.g - worldDeadColor.g) * balanced;
        let b = worldDeadColor.b + (worldInkColor.b - worldDeadColor.b) * balanced;
        r = worldGroundColor.r + (r - worldGroundColor.r) * 0.9;
        g = worldGroundColor.g + (g - worldGroundColor.g) * 0.9;
        b = worldGroundColor.b + (b - worldGroundColor.b) * 0.9;
        const safeAdjusted = applySafeSaturation(Qt.rgba(clamp01(r), clamp01(g), clamp01(b), 1.0));
        return Qt.rgba(safeAdjusted.r, safeAdjusted.g, safeAdjusted.b, alpha === undefined ? 1.0 : clamp01(alpha));
    }

    function parseEnabledCategories() {
        return cfgEnabledCategories.split(",").map(function (entry) {
            return entry.trim();
        }).filter(function (entry) {
            return entry.length > 0;
        });
    }

    function parseCategoryWeights() {
        try {
            const parsed = JSON.parse(cfgCategoryWeights);
            if (typeof parsed === "object" && parsed !== null) {
                return parsed;
            }
        } catch (e) {
        }
        const fallback = {};
        for (const key in defaultCategoryWeights) {
            fallback[key] = defaultCategoryWeights[key];
        }
        return fallback;
    }

    function cellKey(x, y) {
        return String(x) + "," + String(y);
    }

    function projectCellToGrid(xValue, yValue, roundingMode, outsidePolicy) {
        let x = Number(xValue);
        let y = Number(yValue);
        if (!Number.isFinite(x) || !Number.isFinite(y)) {
            return null;
        }

        if (roundingMode === "round") {
            x = Math.round(x);
            y = Math.round(y);
        } else if (roundingMode === "floor") {
            x = Math.floor(x);
            y = Math.floor(y);
        }

        if (cfgWrapEdges) {
            x = ((x % simGridWidth) + simGridWidth) % simGridWidth;
            y = ((y % simGridHeight) + simGridHeight) % simGridHeight;
            return { x: x, y: y };
        }

        const policy = outsidePolicy || "discard";
        if (policy === "clamp") {
            return {
                x: Math.max(0, Math.min(simGridWidth - 1, x)),
                y: Math.max(0, Math.min(simGridHeight - 1, y))
            };
        }
        if (x < 0 || y < 0 || x >= simGridWidth || y >= simGridHeight) {
            return null;
        }
        return { x: x, y: y };
    }

    function uniqueCells(cells) {
        if (!cells || cells.length === 0) {
            return [];
        }

        const seen = {};
        const out = [];
        for (let i = 0; i < cells.length; ++i) {
            const mapped = projectCellToGrid(cells[i].x, cells[i].y, "round", "discard");
            if (!mapped) {
                continue;
            }
            const key = cellKey(mapped.x, mapped.y);
            if (seen[key]) {
                continue;
            }
            seen[key] = true;
            out.push(mapped);
        }
        return out;
    }

    function setClockRegion(x, y, w, h) {
        clockRegionX = Math.max(0, Math.floor(x));
        clockRegionY = Math.max(0, Math.floor(y));
        clockRegionW = Math.max(1, Math.floor(w));
        clockRegionH = Math.max(1, Math.floor(h));
        clockRegionValid = true;
    }

    function clearClockRegion() {
        clockRegionValid = false;
        clockRegionX = 0;
        clockRegionY = 0;
        clockRegionW = 0;
        clockRegionH = 0;
    }

    function isInClockProtectedRegion(x, y) {
        if (!clockModeEnabled || !clockRegionValid) {
            return false;
        }

        const pad = clockBarrierPadding;
        return x >= (clockRegionX - pad)
            && y >= (clockRegionY - pad)
            && x < (clockRegionX + clockRegionW + pad)
            && y < (clockRegionY + clockRegionH + pad);
    }

    function filterStampCells(cells) {
        if (!cells || cells.length === 0) {
            return [];
        }

        const filtered = [];
        const seen = {};
        for (let i = 0; i < cells.length; ++i) {
            const mapped = projectCellToGrid(cells[i].x, cells[i].y, "round", "discard");
            if (!mapped) {
                continue;
            }
            if (isInClockProtectedRegion(mapped.x, mapped.y)) {
                continue;
            }
            const key = cellKey(mapped.x, mapped.y);
            if (seen[key]) {
                continue;
            }
            seen[key] = true;
            filtered.push(mapped);
        }
        return filtered;
    }

    function transitionHash(x, y, seed) {
        const v = Math.sin((x * 12.9898 + y * 78.233 + seed) * 43758.5453123);
        return v - Math.floor(v);
    }

    function resetClockState(resetRegion) {
        clockLastMinuteToken = -1;
        clockLastText = "";
        clockCurrentCells = [];
        clockPreviousCells = [];
        clockNextCells = [];
        clockRenderCells = [];
        clockTransitionStep = 0;
        if (resetRegion) {
            clearClockRegion();
        }
    }

    function clockNowSnapshot() {
        const now = new Date();
        const formatted = ClockFormat.formatClock(now, {
            hour12: clockUse12h,
            showAmPm: cfgClockShowAmPm,
            leadingZero: cfgClockLeadingZero
        });
        return {
            text: formatted.text,
            suffix: formatted.suffix,
            minuteToken: now.getHours() * 60 + now.getMinutes()
        };
    }

    function snappedClockScale(rawValue) {
        const stops = [0.35, 0.55, 0.75, 1.00, 1.35, 1.75, 2.00];
        const value = Math.max(0.35, Math.min(2.0, Number(rawValue)));
        let nearest = stops[0];
        let bestDistance = Math.abs(value - nearest);
        for (let i = 1; i < stops.length; ++i) {
            const distance = Math.abs(value - stops[i]);
            if (distance < bestDistance) {
                bestDistance = distance;
                nearest = stops[i];
            }
        }
        return nearest;
    }

    function clockOverlayScale() {
        const s = snappedClockScale(cfgClockScale);
        // Desk Clock: emulate ~1.5px stroke thickness without switching to full 2px blocks.
        if (Math.abs(s - 0.75) < 0.001) {
            return 1.5;
        }
        // Preserve crisp pixel-art look for small tiers (Pocket/Wristwatch/Desk Clock).
        if (s <= 0.80) {
            return 1.0;
        }
        // For bigger tiers, allow controlled enlargement while keeping readability.
        return Math.max(1.0, Math.min(1.38, 0.86 + s * 0.29));
    }

    function buildClockCellsForText(text, suffix) {
        if (!text || !text.length) {
            return null;
        }

        const chars = text.split("");
        const scale = snappedClockScale(cfgClockScale);
        const profiles = [
            { scale: 0.35, glyphs: miniClockGlyphs, pixelPitch: 1, pixelBlock: 1, charSpacing: 1, colonSlotFactor: 0.62 },
            { scale: 0.55, glyphs: clockGlyphs, pixelPitch: 1, pixelBlock: 1, charSpacing: 1, colonSlotFactor: 0.52 },
            { scale: 0.75, glyphs: clockGlyphs, pixelPitch: 2, pixelBlock: 1, charSpacing: 2, colonSlotFactor: 0.50 },
            { scale: 1.00, glyphs: clockGlyphs, pixelPitch: 2, pixelBlock: 2, charSpacing: 1, colonSlotFactor: 0.50 },
            { scale: 1.35, glyphs: clockGlyphs, pixelPitch: 3, pixelBlock: 2, charSpacing: 2, colonSlotFactor: 0.48 },
            { scale: 1.75, glyphs: clockGlyphs, pixelPitch: 4, pixelBlock: 3, charSpacing: 2, colonSlotFactor: 0.46 },
            { scale: 2.00, glyphs: clockGlyphs, pixelPitch: 4, pixelBlock: 4, charSpacing: 3, colonSlotFactor: 0.46 }
        ];

        function glyphFor(profile, ch) {
            const set = profile.glyphs || clockGlyphs;
            return set[ch] || set["0"] || clockGlyphs[ch] || clockGlyphs["0"];
        }

        function glyphPixelWidth(profile, glyph) {
            if (!glyph || glyph.length === 0) {
                return 0;
            }
            const glyphW = glyph[0].length;
            return (glyphW - 1) * profile.pixelPitch + profile.pixelBlock;
        }

        function glyphPixelHeight(profile, glyph) {
            if (!glyph || glyph.length === 0) {
                return 0;
            }
            const glyphH = glyph.length;
            return (glyphH - 1) * profile.pixelPitch + profile.pixelBlock;
        }

        function colonAdvanceWidth(profile, glyph) {
            if (!glyph || glyph.length === 0) {
                return 0;
            }
            const baseWidth = glyphPixelWidth(profile, glyph);
            if (chars.length < 4 || chars.indexOf(":") < 0) {
                return baseWidth;
            }
            const refGlyph = glyphFor(profile, "0");
            const refWidth = glyphPixelWidth(profile, refGlyph);
            // Digital clocks look more balanced when ":" occupies about half a digit slot.
            const factor = Math.max(0.35, Math.min(0.80, Number(profile.colonSlotFactor || 0.50)));
            const ideal = Math.max(baseWidth, Math.floor(refWidth * factor));
            return ideal;
        }

        function glyphAdvanceWidth(profile, ch, glyph) {
            if (ch === ":") {
                return colonAdvanceWidth(profile, glyph);
            }
            return glyphPixelWidth(profile, glyph);
        }

        function glyphDrawOffsetX(profile, ch, glyph) {
            if (ch !== ":") {
                return 0;
            }
            const advance = glyphAdvanceWidth(profile, ch, glyph);
            const base = glyphPixelWidth(profile, glyph);
            return Math.max(0, Math.floor((advance - base) * 0.5));
        }

        // AM/PM is drawn at roughly half size, bottom-aligned after the digits.
        const suffixChars = (suffix && suffix.length) ? suffix.split("") : [];

        function suffixPitch(profile) {
            return Math.max(1, Math.ceil(profile.pixelPitch / 2));
        }

        function suffixBlock(profile) {
            return Math.max(1, Math.ceil(profile.pixelBlock / 2));
        }

        function suffixGlyphWidth(profile, glyph) {
            return (glyph[0].length - 1) * suffixPitch(profile) + suffixBlock(profile);
        }

        function suffixGlyphHeight(profile, glyph) {
            return (glyph.length - 1) * suffixPitch(profile) + suffixBlock(profile);
        }

        function suffixGap(profile) {
            return profile.pixelPitch * 2 + profile.charSpacing;
        }

        function measureSuffix(profile) {
            let w = 0;
            let h = 0;
            for (let i = 0; i < suffixChars.length; ++i) {
                const glyph = ampmGlyphs[suffixChars[i]];
                if (!glyph) {
                    continue;
                }
                w += suffixGlyphWidth(profile, glyph);
                if (i < suffixChars.length - 1) {
                    w += suffixPitch(profile);
                }
                h = Math.max(h, suffixGlyphHeight(profile, glyph));
            }
            return { w: w, h: h };
        }

        function measurePattern(profile) {
            const digits = measureDigits(profile);
            if (suffixChars.length === 0) {
                return { w: digits.w, h: digits.h, digitsW: digits.w, digitsH: digits.h };
            }
            const tail = measureSuffix(profile);
            return {
                w: digits.w + suffixGap(profile) + tail.w,
                h: Math.max(digits.h, tail.h),
                digitsW: digits.w,
                digitsH: digits.h
            };
        }

        function measureDigits(profile) {
            let w = 0;
            let h = 0;
            for (let i = 0; i < chars.length; ++i) {
                const ch = chars[i];
                const glyph = glyphFor(profile, ch);
                if (!glyph || glyph.length === 0) {
                    continue;
                }
                const glyphPixelW = glyphAdvanceWidth(profile, ch, glyph);
                const glyphPixelH = glyphPixelHeight(profile, glyph);
                w += glyphPixelW;
                if (i < chars.length - 1) {
                    w += profile.charSpacing;
                }
                h = Math.max(h, glyphPixelH);
            }
            return { w: w, h: h };
        }

        let profileIndex = 0;
        let bestDistance = 999.0;
        for (let i = 0; i < profiles.length; ++i) {
            const distance = Math.abs(scale - profiles[i].scale);
            if (distance < bestDistance) {
                bestDistance = distance;
                profileIndex = i;
            }
        }

        let profile = profiles[profileIndex];
        let measured = measurePattern(profile);

        // Keep geometry distinct by selected size as much as possible.
        // Only downshift if the chosen profile cannot fit in current simulation grid.
        while (profileIndex > 0 && (measured.w + 3 >= simGridWidth || measured.h + 3 >= simGridHeight)) {
            profileIndex -= 1;
            profile = profiles[profileIndex];
            measured = measurePattern(profile);
        }

        const totalW = measured.w;
        const totalH = measured.h;
        if (totalW < 1 || totalH < 1) {
            return null;
        }
        if (totalW + 3 >= simGridWidth || totalH + 3 >= simGridHeight) {
            return null;
        }

        const originX = Math.max(1, Math.floor((simGridWidth - totalW) * 0.5));
        const originY = Math.max(1, Math.floor((simGridHeight - totalH) * 0.5));

        const cells = [];
        let cursor = 0;

        for (let ci = 0; ci < chars.length; ++ci) {
            const ch = chars[ci];
            const glyph = glyphFor(profile, ch);
            if (!glyph || glyph.length === 0) {
                continue;
            }

            const drawOffsetX = glyphDrawOffsetX(profile, ch, glyph);
            for (let gy = 0; gy < glyph.length; ++gy) {
                const row = glyph[gy];
                for (let gx = 0; gx < row.length; ++gx) {
                    if (row[gx] !== "1") {
                        continue;
                    }

                    const baseX = originX + cursor + drawOffsetX + gx * profile.pixelPitch;
                    const baseY = originY + gy * profile.pixelPitch;

                    for (let by = 0; by < profile.pixelBlock; ++by) {
                        for (let bx = 0; bx < profile.pixelBlock; ++bx) {
                            cells.push({ x: baseX + bx, y: baseY + by });
                        }
                    }
                }
            }

            cursor += glyphAdvanceWidth(profile, ch, glyph);
            if (ci < chars.length - 1) {
                cursor += profile.charSpacing;
            }
        }

        if (suffixChars.length > 0) {
            const sp = suffixPitch(profile);
            const sb = suffixBlock(profile);
            const tail = measureSuffix(profile);
            let tailCursor = originX + measured.digitsW + suffixGap(profile);
            const tailTop = originY + Math.max(0, measured.h - tail.h);

            for (let si = 0; si < suffixChars.length; ++si) {
                const glyph = ampmGlyphs[suffixChars[si]];
                if (!glyph) {
                    continue;
                }
                for (let gy = 0; gy < glyph.length; ++gy) {
                    for (let gx = 0; gx < glyph[gy].length; ++gx) {
                        if (glyph[gy][gx] !== "1") {
                            continue;
                        }
                        for (let by = 0; by < sb; ++by) {
                            for (let bx = 0; bx < sb; ++bx) {
                                cells.push({
                                    x: tailCursor + gx * sp + bx,
                                    y: tailTop + gy * sp + by
                                });
                            }
                        }
                    }
                }
                tailCursor += suffixGlyphWidth(profile, glyph) + sp;
            }
        }

        const deduped = uniqueCells(cells);
        if (deduped.length === 0) {
            return null;
        }

        return {
            x: originX,
            y: originY,
            w: totalW,
            h: totalH,
            cells: deduped
        };
    }

    function clearClockPatternFromSimulation() {
        // Clock exclusion is handled in life_step shader; only reset overlay state.
        resetClockState(true);
    }

    function scheduleClockPattern(pattern, forceInstant) {
        if (!pattern || !pattern.cells || pattern.cells.length === 0) {
            return false;
        }

        if (!clockCurrentCells.length || forceInstant) {
            setClockRegion(pattern.x, pattern.y, pattern.w, pattern.h);
            clockCurrentCells = pattern.cells;
            clockPreviousCells = [];
            clockNextCells = [];
            clockRenderCells = pattern.cells;
            clockTransitionStep = 0;
            return true;
        }

        const unionX = Math.min(clockRegionX, pattern.x);
        const unionY = Math.min(clockRegionY, pattern.y);
        const unionW = Math.max(clockRegionX + clockRegionW, pattern.x + pattern.w) - unionX;
        const unionH = Math.max(clockRegionY + clockRegionH, pattern.y + pattern.h) - unionY;
        setClockRegion(unionX, unionY, unionW, unionH);

        clockPreviousCells = clockCurrentCells;
        clockNextCells = pattern.cells;
        clockRenderCells = clockCurrentCells;
        clockTransitionStep = 0;
        return true;
    }

    function refreshClock(forceInstant) {
        if (!clockModeEnabled || !simulationInitialized || (!renderRunning && !cfgClockWhilePaused)) {
            return;
        }
        // The transition animation is driven by simulation steps, so snap while paused.
        forceInstant = forceInstant || !renderRunning;

        const snapshot = clockNowSnapshot();
        if (!forceInstant && snapshot.minuteToken === clockLastMinuteToken) {
            return;
        }

        const pattern = buildClockCellsForText(snapshot.text, snapshot.suffix);
        if (!pattern) {
            return;
        }

        if (scheduleClockPattern(pattern, forceInstant)) {
            clockLastMinuteToken = snapshot.minuteToken;
            clockLastText = snapshot.text;
        }
    }

    function rebuildClockNow() {
        if (clockModeEnabled && simulationInitialized) {
            clearClockPatternFromSimulation();
            refreshClock(true);
        }
    }

    function maintainClockDisplay() {
        if (!clockModeEnabled || !simulationInitialized || !renderRunning) {
            return;
        }

        if (!clockCurrentCells || clockCurrentCells.length === 0 || !clockRegionValid) {
            refreshClock(true);
        }
    }

    function runClockTransitionStep() {
        if (!clockModeEnabled) {
            return;
        }

        if (!clockPreviousCells.length || !clockNextCells.length) {
            clockRenderCells = clockCurrentCells;
            return;
        }

        const totalSteps = Math.max(1, clockTransitionTotalSteps);
        const nextStep = Math.min(totalSteps, clockTransitionStep + 1);
        const progress = nextStep / totalSteps;

        const oldSet = {};
        for (let i = 0; i < clockPreviousCells.length; ++i) {
            oldSet[cellKey(clockPreviousCells[i].x, clockPreviousCells[i].y)] = true;
        }

        const newSet = {};
        for (let j = 0; j < clockNextCells.length; ++j) {
            newSet[cellKey(clockNextCells[j].x, clockNextCells[j].y)] = true;
        }

        const renderCells = [];
        const seen = {};
        for (let oi = 0; oi < clockPreviousCells.length; ++oi) {
            const oldCell = clockPreviousCells[oi];
            const oldKey = cellKey(oldCell.x, oldCell.y);
            if (newSet[oldKey]) {
                if (!seen[oldKey]) {
                    seen[oldKey] = true;
                    renderCells.push(oldCell);
                }
                continue;
            }
            if (transitionHash(oldCell.x, oldCell.y, 17.0) > progress) {
                if (!seen[oldKey]) {
                    seen[oldKey] = true;
                    renderCells.push(oldCell);
                }
            }
        }

        for (let ni = 0; ni < clockNextCells.length; ++ni) {
            const newCell = clockNextCells[ni];
            const newKey = cellKey(newCell.x, newCell.y);
            if (oldSet[newKey]) {
                continue;
            }
            if (transitionHash(newCell.x, newCell.y, 73.0) <= progress) {
                if (!seen[newKey]) {
                    seen[newKey] = true;
                    renderCells.push(newCell);
                }
            }
        }

        clockRenderCells = renderCells;
        clockTransitionStep = nextStep;
        if (clockTransitionStep >= totalSteps) {
            clockCurrentCells = clockNextCells;
            clockPreviousCells = [];
            clockNextCells = [];
            clockRenderCells = clockCurrentCells;
        }
    }

    function weightedRandomChoice(candidates) {
        if (!candidates || candidates.length === 0) {
            return null;
        }

        let total = 0.0;
        for (let i = 0; i < candidates.length; ++i) {
            const weight = Math.max(0.0001, Number(candidates[i].effectiveWeight || 0.0001));
            total += weight;
        }

        let cursor = Math.random() * total;
        for (let j = 0; j < candidates.length; ++j) {
            const weight = Math.max(0.0001, Number(candidates[j].effectiveWeight || 0.0001));
            cursor -= weight;
            if (cursor <= 0.0) {
                return candidates[j];
            }
        }
        return candidates[candidates.length - 1];
    }

    function pickPatternCandidate(modeOverride) {
        const enabledCategories = parseEnabledCategories();
        const enabledSet = {};
        for (let i = 0; i < enabledCategories.length; ++i) {
            enabledSet[enabledCategories[i]] = true;
        }

        const mode = modeOverride || cfgInjectorMode;
        const categoryWeights = parseCategoryWeights();
        const allowLarge = cfgAllowLargePatterns;
        const maxSize = cfgMaxPatternSize;

        let candidates = patternCatalog.filter(function (entry) {
            if (!enabledSet[entry.category]) {
                return false;
            }
            if (!allowLarge && Math.max(entry.bboxW || 0, entry.bboxH || 0) > maxSize) {
                return false;
            }
            if (Rules.parseRule(entry.rule).normalized !== activeRule.normalized) {
                return false;
            }
            return true;
        });

        if (mode === "Curated") {
            const curatedSet = {};
            for (let c = 0; c < coreCuratedIds.length; ++c) {
                curatedSet[coreCuratedIds[c]] = true;
            }
            candidates = candidates.filter(function (entry) {
                return !!curatedSet[entry.id];
            });
        } else if (mode === "Random Small") {
            candidates = candidates.filter(function (entry) {
                return (entry.bboxW || 0) <= 48 && (entry.bboxH || 0) <= 48;
            });
        } else if (mode === "Methuselah") {
            candidates = candidates.filter(function (entry) {
                return entry.category === "methuselahs";
            });
        } else if (mode === "Ships") {
            candidates = candidates.filter(function (entry) {
                return entry.category === "spaceships" || entry.category === "gliders";
            });
        }

        if (candidates.length === 0) {
            return null;
        }

        const methuselahs = candidates.filter(function (entry) {
            return entry.category === "methuselahs";
        });
        if (methuselahs.length > 0 && Math.random() < cfgRarePatternChance) {
            for (let m = 0; m < methuselahs.length; ++m) {
                methuselahs[m].effectiveWeight = Math.max(0.01, Number(methuselahs[m].weight || 1.0));
            }
            return weightedRandomChoice(methuselahs);
        }

        for (let k = 0; k < candidates.length; ++k) {
            const baseWeight = Math.max(0.01, Number(candidates[k].weight || 1.0));
            const catWeight = Math.max(0.01, Number(categoryWeights[candidates[k].category] || 1.0));
            candidates[k].effectiveWeight = baseWeight * catWeight;
        }

        return weightedRandomChoice(candidates);
    }

    function loadPatternIndex() {
        if (!PatternData || !PatternData.patternIndex || !PatternData.patternIndex.patterns) {
            patternCatalog = [];
            patternById = {};
            logDebug("pattern index unavailable; injector will use fallback seeds only");
            return;
        }

        try {
            patternCatalog = PatternData.patternIndex.patterns || [];
            const map = {};
            for (let i = 0; i < patternCatalog.length; ++i) {
                map[patternCatalog[i].id] = patternCatalog[i];
            }
            patternById = map;
            logDebug("loaded " + patternCatalog.length + " patterns");
        } catch (e) {
            patternCatalog = [];
            patternById = {};
            logDebug("failed to parse pattern index: " + e);
        }
    }

    function loadPatternCells(entry) {
        const loaded = entry && PatternData.patternCellsById ? PatternData.patternCellsById[entry.id] : null;
        if (!loaded) {
            logDebug("missing compiled pattern data for " + (entry ? entry.id : "unknown pattern"));
            return null;
        }
        return loaded;
    }

    function transformCells(pattern, rotateSteps, flipX, flipY) {
        const rotation = ((rotateSteps % 4) + 4) % 4;
        const sourceW = pattern.bboxW;
        const sourceH = pattern.bboxH;
        const outW = (rotation % 2 === 0) ? sourceW : sourceH;
        const outH = (rotation % 2 === 0) ? sourceH : sourceW;

        const transformed = [];
        for (let i = 0; i < pattern.cells.length; ++i) {
            let x = pattern.cells[i].x;
            let y = pattern.cells[i].y;
            let tx = x;
            let ty = y;

            if (rotation === 1) {
                tx = sourceH - 1 - y;
                ty = x;
            } else if (rotation === 2) {
                tx = sourceW - 1 - x;
                ty = sourceH - 1 - y;
            } else if (rotation === 3) {
                tx = y;
                ty = sourceW - 1 - x;
            }

            if (flipX) {
                tx = outW - 1 - tx;
            }
            if (flipY) {
                ty = outH - 1 - ty;
            }

            transformed.push({ x: tx, y: ty });
        }

        return {
            cells: transformed,
            bboxW: outW,
            bboxH: outH,
            rule: pattern.rule
        };
    }

    // Queues cells for the next generation. `clearArea` (optional) is emptied first so a
    // pattern is not born into debris.
    function appendStampCells(extraCells, clearArea) {
        const filtered = filterStampCells(extraCells);
        if (filtered.length === 0) {
            return false;
        }
        dropAppliedStamps();
        stampQueuedSeq += 1;
        const waiting = {};
        for (let i = 0; i < stampCanvas.pendingCells.length; ++i) {
            waiting[cellKey(stampCanvas.pendingCells[i].x, stampCanvas.pendingCells[i].y)] = true;
        }
        const fresh = uniqueCells(filtered).filter(cell => !waiting[cellKey(cell.x, cell.y)]);
        stampCanvas.pendingCells = stampCanvas.pendingCells.concat(
            fresh.map(cell => ({ x: cell.x, y: cell.y, seq: stampQueuedSeq })));
        if (clearArea) {
            stampCanvas.pendingClears = stampCanvas.pendingClears.concat([{ area: clearArea, seq: stampQueuedSeq }]);
        }
        stampCanvas.requestPaint();
        return true;
    }

    function dropAppliedStamps() {
        stampCanvas.pendingCells = stampCanvas.pendingCells.filter(cell => cell.seq > stampAppliedSeq);
        stampCanvas.pendingClears = stampCanvas.pendingClears.filter(clear => clear.seq > stampAppliedSeq);
    }

    function buildRandomCluster(cellCount, clusterRadius) {
        const count = Math.max(1, Math.min(128, Math.round(cellCount)));
        const radius = Math.max(0, Math.min(12, Math.round(clusterRadius)));
        const cx = Math.floor(Math.random() * Math.max(1, simGridWidth));
        const cy = Math.floor(Math.random() * Math.max(1, simGridHeight));
        const cells = [];

        for (let i = 0; i < count; ++i) {
            const mapped = projectCellToGrid(
                cx + Math.floor((Math.random() * (radius * 2 + 1)) - radius),
                cy + Math.floor((Math.random() * (radius * 2 + 1)) - radius),
                "floor",
                "discard"
            );
            if (!mapped) {
                continue;
            }
            cells.push(mapped);
        }

        return cells;
    }

    function seedRandomCluster(cellCount, clusterRadius) {
        const cells = buildRandomCluster(cellCount, clusterRadius);
        if (!cells.length) {
            return false;
        }
        if (!appendStampCells(cells)) {
            return false;
        }
        inactivityCounter = 0;
        logDebug("micro seed cluster: " + cells.length + " cells");
        return true;
    }

    // A few well-known starters, so the first minute is lively at any seed intensity.
    function seedStarterPatterns() {
        const rPentomino = [[1, 0], [2, 0], [0, 1], [1, 1], [1, 2]];
        const anchors = [[0.22, 0.24], [0.72, 0.28], [0.30, 0.70], [0.76, 0.72]];
        const cells = [];
        for (let a = 0; a < anchors.length; ++a) {
            const x = Math.floor(simGridWidth * anchors[a][0]);
            const y = Math.floor(simGridHeight * anchors[a][1]);
            for (let i = 0; i < rPentomino.length; ++i) {
                cells.push({ x: x + rPentomino[i][0], y: y + rPentomino[i][1] });
            }
        }
        return appendStampCells(cells);
    }

    function seedStartupGun() {
        if (!lifeRuleActive || parseEnabledCategories().indexOf("guns") < 0) {
            return false;
        }
        const gun = loadPatternCells(patternById["gosperglidergun"]);
        return !!gun && placePattern(gun, !clockModeEnabled, false, 24, 3);
    }

    // Paints a stroke between two points, so quick drags leave no gaps.
    function paintStroke(fromX, fromY, toX, toY) {
        if (!simulationInitialized) {
            return;
        }
        const from = gridCellAt(fromX, fromY);
        const to = gridCellAt(toX, toY);
        const steps = Math.max(1, Math.abs(to.x - from.x), Math.abs(to.y - from.y));
        const radius = Math.max(0, cfgCursorBrushSize - 1);
        const cells = [];
        for (let i = 0; i <= steps; ++i) {
            const cx = Math.round(from.x + (to.x - from.x) * i / steps);
            const cy = Math.round(from.y + (to.y - from.y) * i / steps);
            for (let oy = -radius; oy <= radius; ++oy) {
                for (let ox = -radius; ox <= radius; ++ox) {
                    if (ox * ox + oy * oy <= radius * radius) {
                        cells.push({ x: cx + ox, y: cy + oy });
                    }
                }
            }
        }
        if (appendStampCells(cells)) {
            inactivityCounter = 0;
        }
    }

    function gridCellAt(screenX, screenY) {
        return {
            x: Math.max(0, Math.min(simGridWidth - 1, Math.floor((screenX / Math.max(1, width)) * simGridWidth))),
            y: Math.max(0, Math.min(simGridHeight - 1, Math.floor((screenY / Math.max(1, height)) * simGridHeight)))
        };
    }

    function stampGliderAtScreen(screenX, screenY) {
        const glider = loadPatternCells(patternById["glider"]);
        if (!simulationInitialized || !glider) {
            return false;
        }
        const pattern = randomlyTurned(glider);
        const cell = gridCellAt(screenX, screenY);
        const ok = stampPatternAt(pattern, cell.x - 1, cell.y - 1, -1);
        if (ok) {
            inactivityCounter = 0;
        }
        return ok;
    }

    // A click releases a glider, or paints a dot under rules that would tear a glider apart.
    function stampClickAt(screenX, screenY) {
        if (!gliderFlies || !stampGliderAtScreen(screenX, screenY)) {
            paintStroke(screenX, screenY, screenX, screenY);
        }
    }

    function discardStamp() {
        stampCanvas.pendingCells = [];
        stampCanvas.pendingClears = [];
        stampPaintedSeq = stampQueuedSeq;
        stampAppliedSeq = stampQueuedSeq;
    }

    // Places a whole pattern or nothing: never clipped by the clock or by the screen edges.
    // `clearMargin` >= 0 also empties the pattern's surroundings by that many cells.
    function placePattern(loaded, centerPlacement, allowRandomTransform, attempts, clearMargin) {
        for (let attempt = 0; attempt < attempts; ++attempt) {
            const pattern = allowRandomTransform ? randomlyTurned(loaded) : loaded;
            if (pattern.bboxW > simGridWidth || pattern.bboxH > simGridHeight) {
                return false;
            }
            const spareX = simGridWidth - pattern.bboxW;
            const spareY = simGridHeight - pattern.bboxH;
            const centered = centerPlacement && attempt === 0;
            const originX = Math.floor(centered ? spareX * 0.5 : Math.random() * (spareX + 1));
            const originY = Math.floor(centered ? spareY * 0.5 : Math.random() * (spareY + 1));
            if (stampPatternAt(pattern, originX, originY, clearMargin)) {
                return true;
            }
        }
        return false;
    }

    function randomlyTurned(loaded) {
        return transformCells(
            loaded,
            Math.floor(Math.random() * 4),
            Math.random() < 0.5,
            Math.random() < 0.5
        );
    }

    function stampPatternAt(pattern, originX, originY, clearMargin) {
        const cells = [];
        for (let i = 0; i < pattern.cells.length; ++i) {
            cells.push({ x: originX + pattern.cells[i].x, y: originY + pattern.cells[i].y });
        }
        const filtered = filterStampCells(cells);
        // A clipped pattern would just be debris: keep it whole or skip it.
        if (filtered.length === 0 || filtered.length !== pattern.cells.length) {
            return false;
        }
        const clearArea = clearMargin >= 0
            ? Qt.rect(originX - clearMargin, originY - clearMargin,
                pattern.bboxW + clearMargin * 2, pattern.bboxH + clearMargin * 2)
            : null;
        return appendStampCells(filtered, clearArea);
    }

    function injectPattern(modeOverride) {
        const candidate = pickPatternCandidate(modeOverride);
        const loaded = candidate ? loadPatternCells(candidate) : null;
        if (!loaded || !placePattern(loaded, false, true, 8, -1)) {
            return false;
        }
        inactivityCounter = 0;
        stepsSincePatternInjection = 0;
        logDebug("injected pattern: " + candidate.id);
        return true;
    }

    // An explicit request from the settings: ignores categories and size limits.
    function previewPattern(patternId) {
        const loaded = loadPatternCells(patternById[patternId]);
        const ok = !!loaded && placePattern(loaded, !clockModeEnabled, false, 24, 2);
        logDebug("preview " + patternId + " ok=" + ok);
        return ok;
    }

    // Moving patterns first, then growth seeds. Only from the categories the user allows.
    function injectRescuePattern() {
        return injectPattern("Ships") || injectPattern("Methuselah");
    }

    function maybeInjectEnergy() {
        if (!cfgAutoInject || !simulationInitialized) {
            return;
        }

        // The share of the screen with life, not of single cells: Life itself settles at about
        // 3% living cells, so a cell-based target could never be met. Without a measurement,
        // assume the target is met and rely on the time-based rescues below.
        const minTarget = clamp01(cfgMinAliveRatio);
        const measured = tileProbeHealthy && activityState && activityState.probes > 0;
        const aliveRatio = measured ? clamp01(activityState.occEma) : minTarget;
        const deficit = Math.max(0.0, minTarget - aliveRatio);
        const deficitPressure = Math.min(1.0, deficit / Math.max(0.04, minTarget));
        const surplus = Math.max(0.0, aliveRatio - minTarget);
        const surplusPressure = Math.min(1.0, surplus / Math.max(0.05, 1.0 - minTarget));

        const stagnation = Math.min(1.0, inactivityCounter / Math.max(12.0, effectiveTps * 3.0));
        const clockModeFactor = clockModeEnabled ? 0.42 : 1.0;
        const forcedBase = Math.max(0.0, Math.min(1.0, cfgForcedInjectChance * clockModeFactor));
        const forced = forcedBase * (1.0 - 0.75 * surplusPressure);
        const hardRescueSteps = Math.max(90, Math.round(effectiveTps * 18));
        const rescueThresholdSteps = Math.max(120, Math.round(effectiveTps * 45));
        const rescueReady = rescueCooldownSteps <= 0;

        logDebug("inject tick alive=" + aliveRatio.toFixed(3)
            + " target=" + minTarget.toFixed(3)
            + " deficit=" + deficit.toFixed(3)
            + " stagnation=" + stagnation.toFixed(3));

        // If current population is clearly below target, prioritize strong rescue patterns.
        if (rescueReady && deficit > 0.08) {
            if (!injectRescuePattern()) {
                seedRandomCluster(clockModeEnabled ? 7 : 12, 4);
            }
            rescueCooldownSteps = Math.max(24, Math.round(effectiveTps * 10));
            return;
        }

        // Independent rescue: even if micro seeding keeps resetting inactivity,
        // force a strong pattern after enough time without successful pattern injection.
        if (rescueReady && stepsSincePatternInjection >= hardRescueSteps) {
            if (!injectRescuePattern()) {
                seedRandomCluster(clockModeEnabled ? 6 : 10, 4);
            }
            rescueCooldownSteps = Math.max(24, Math.round(effectiveTps * 12));
            return;
        }

        // If the world appears to be stuck for a long time (often tiny oscillators),
        // inject moving/high-energy patterns to break the loop.
        if (rescueReady && inactivityCounter >= rescueThresholdSteps) {
            if (!injectRescuePattern()) {
                seedRandomCluster(clockModeEnabled ? 5 : 8, 3);
            }
            rescueCooldownSteps = Math.max(24, Math.round(effectiveTps * 12));
            return;
        }

        if (surplusPressure > 0.85 && stagnation < 0.35) {
            return;
        }

        const microChanceBase = Math.min(0.90, 0.01 + deficitPressure * 0.58 + stagnation * 0.20);
        const microChance = microChanceBase * clockModeFactor * (1.0 - 0.70 * surplusPressure);
        if (Math.random() < microChance) {
            const microCount = Math.max(1, Math.round(1 + deficitPressure * 6 + stagnation * 4));
            seedRandomCluster(microCount, 2);
        }

        if (forced > 0.0 && Math.random() < forced) {
            const forcedCount = Math.max(1, Math.round(2 + forced * 10 + deficitPressure * 6));
            seedRandomCluster(forcedCount, 3);
        }

        const patternChanceBase = Math.min(0.70, 0.01 + deficitPressure * 0.55 + stagnation * 0.16 + cfgRarePatternChance * 0.08);
        const patternChance = patternChanceBase * clockModeFactor * (1.0 - 0.65 * surplusPressure);
        if (Math.random() < patternChance) {
            let selectedMode = cfgInjectorMode;
            if (deficitPressure > 0.55) {
                selectedMode = "Ships";
            } else if (cfgInjectorMode === "Mixed" && Math.random() < 0.80) {
                selectedMode = "Random Small";
            }
            if (!injectPattern(selectedMode)) {
                seedRandomCluster(2 + Math.round(stagnation * 4 + deficitPressure * 4), 3);
            }
        }
    }

    // ---- Adaptive injector -------------------------------------------------------------
    // Simulation time in "reference seconds" (3 generations each), so behaviour is
    // independent of the configured TPS.
    function activityClockSec() {
        return generation / 3.0;
    }

    function resetActivityModel() {
        activityState = ActivityMap.createState(activityCols, activityRows);
        tileProbeInFlight = false;
        tileProbeRequestId += 1;
        tileProbeTimeout.stop();
        activityInfo = ({ occupancy: 0, hotCoverage: 0, pressure: 0, stale: 0 });
    }

    function finishTileProbe(success, reason) {
        tileProbeTimeout.stop();
        tileProbeInFlight = false;
        if (success) {
            tileProbeFailureStreak = 0;
            return;
        }
        tileProbeFailureStreak += 1;
        if (tileProbeFailureStreak <= 3 || tileProbeFailureStreak % 10 === 0) {
            logDebug("tile probe failed (" + reason + ") streak=" + tileProbeFailureStreak);
        }
        if (tileProbeFailureStreak === 5) {
            logDebug("tile probe unavailable; falling back to classic injector");
        }
    }

    function requestTileProbe() {
        if (!simulationInitialized || !worldMoving || !cfgAutoInject || tileProbeInFlight) {
            return;
        }
        if (!activityState || activityState.cols !== activityCols || activityState.rows !== activityRows) {
            resetActivityModel();
        }

        tileProbeInFlight = true;
        tileProbeRequestId += 1;
        const requestId = tileProbeRequestId;
        tileProbeNonce = Math.random() * 1000.0;
        tileProbeTimeout.requestId = requestId;
        tileProbeTimeout.restart();

        tileProbeTexture.scheduleUpdate();
        tileProbeTexture.grabToImage(function (result) {
            if (requestId !== tileProbeRequestId || !tileProbeInFlight) {
                return;
            }
            if (!result || !result.url) {
                finishTileProbe(false, "no grab");
                return;
            }
            // The grabbed image is decoded by an Image item and read back through a Canvas:
            // QImage pixels are not reachable from QML directly.
            tileProbeImage.source = result.url;
        }, Qt.size(activityCols, activityRows));
    }

    function consumeTileProbe(pixels, imageW, imageH) {
        if (!activityState || !pixels || imageW < 1 || imageH < 1) {
            finishTileProbe(false, "empty image");
            return;
        }

        const cols = activityCols;
        const rows = activityRows;
        if (activityState.cols !== cols || activityState.rows !== rows) {
            finishTileProbe(false, "stale size");
            return;
        }

        // Display scaling can resize the grab; every tile is read at its centre pixel.
        const density = new Float32Array(cols * rows);
        const change = new Float32Array(cols * rows);
        for (let j = 0; j < rows; ++j) {
            const py = Math.min(imageH - 1, Math.floor((j + 0.5) / rows * imageH));
            for (let i = 0; i < cols; ++i) {
                const px = Math.min(imageW - 1, Math.floor((i + 0.5) / cols * imageW));
                const k = (py * imageW + px) * 4;
                const d = pixels[k] / 255.0;
                density[j * cols + i] = d;
                change[j * cols + i] = pixels[k + 1] / 255.0;
            }
        }

        ActivityMap.ingest(activityState, density, change, activityClockSec());
        finishTileProbe(true, "");
    }

    function adaptiveContext() {
        const clockRect = (clockModeEnabled && clockRegionValid)
            ? {
                x: clockRegionX,
                y: clockRegionY,
                w: clockRegionW,
                h: clockRegionH,
                pad: clockBarrierPadding + 2
            }
            : null;
        const categories = parseEnabledCategories();
        return {
            nowSec: activityClockSec(),
            liveliness: effectiveLiveliness,
            chill: cfgChillMode && cfgChillGentleInjection,
            gridW: simGridWidth,
            gridH: simGridHeight,
            wrap: cfgWrapEdges,
            lifeRule: lifeRuleActive,
            allowGliders: categories.indexOf("gliders") >= 0,
            allowSpaceships: categories.indexOf("spaceships") >= 0,
            allowGrowth: categories.indexOf("methuselahs") >= 0,
            clock: clockRect
        };
    }

    function injectGrowthPattern(center) {
        const candidate = pickPatternCandidate("Methuselah");
        if (!candidate) {
            return false;
        }
        const loaded = loadPatternCells(candidate);
        if (!loaded) {
            return false;
        }
        if (!cfgAllowLargePatterns && Math.max(loaded.bboxW, loaded.bboxH) > cfgMaxPatternSize) {
            return false;
        }
        const turned = randomlyTurned(loaded);
        const ok = stampPatternAt(turned, center.x - Math.floor(turned.bboxW * 0.5), center.y - Math.floor(turned.bboxH * 0.5), -1);
        if (ok) {
            logDebug("adaptive bloom: " + candidate.id);
        }
        return ok;
    }

    function applyAdaptiveAction(action) {
        if (!action) {
            return false;
        }

        let ok = false;
        let cells = action.cells;
        if (action.kind === "bloom") {
            ok = injectGrowthPattern(action.center);
            if (!ok) {
                cells = ActivityMap.buildSoup(action.center, 7, 0.42, Math.random);
            }
        }
        if (!ok && cells && cells.length > 0) {
            ok = appendStampCells(cells);
        }
        if (ok) {
            inactivityCounter = 0;
            stepsSincePatternInjection = 0;
        }
        logDebug("adaptive " + action.kind + " at tile " + (action.tile ? action.tile.i + "," + action.tile.j : "-")
            + " pressure=" + Number(action.pressure).toFixed(2) + " ok=" + ok);
        return ok;
    }

    function adaptiveInjectTick() {
        if (!activityState || activityState.probes < 1) {
            requestTileProbe();
            return;
        }

        const ctx = adaptiveContext();
        activityInfo = ActivityMap.describe(activityState, ctx);
        const action = ActivityMap.decide(activityState, ctx, Math.random);
        if (action) {
            applyAdaptiveAction(action);
        }
    }

    function runInjectorTick() {
        if (!cfgAutoInject || !simulationInitialized) {
            return;
        }
        if (adaptiveInjectionActive) {
            adaptiveInjectTick();
        } else {
            maybeInjectEnergy();
        }
    }

    // ---- Chill mode --------------------------------------------------------------------
    function updateChillState() {
        const now = new Date();

        let tempo = 1.0;
        if (cfgChillMode && cfgChillBreathing > 0.001) {
            // 150 s breathing cycle, quantised so bindings do not churn every second.
            tempo = Math.round(Chill.tempoMultiplier(now.getTime(), cfgChillBreathing, 150) * 50.0) / 50.0;
        }
        if (Math.abs(tempo - chillTempoFactor) > 0.001) {
            chillTempoFactor = tempo;
        }

        let dim = 0.0;
        if (cfgChillMode && cfgChillDimEnabled) {
            dim = Chill.dimFraction(now.getHours(), now.getMinutes(), cfgChillDimStart, cfgChillDimEnd, 45) * cfgChillDimLevel;
        }
        if (Math.abs(dim - chillDimAmount) > 0.002) {
            chillDimAmount = dim;
        }
    }

    function checkPreviewSeedRequest() {
        const token = cfgPreviewSeedRequest;
        if (!token.length || token === lastPreviewSeedRequest || !simulationInitialized) {
            return;
        }
        lastPreviewSeedRequest = token;
        previewPattern(cfgPreviewPatternId);
    }

    function checkReseedRequest() {
        const token = cfgReseedRequest;
        if (!token.length || token === lastReseedRequest) {
            return;
        }
        lastReseedRequest = token;
        requestReset("manual reseed");
    }

    function checkConfigRequests() {
        checkPreviewSeedRequest();
        checkReseedRequest();
    }

    function requestReset(reason) {
        logDebug("requestReset: " + reason + " viewport=" + viewportWidthPx + "x" + viewportHeightPx + " sim=" + simGridWidth + "x" + simGridHeight);
        pendingResetRequested = true;
        pendingResetReason = reason;
        // Let the new world draw itself even while paused.
        worldSettled = false;
        settleAt = settleGenerations;
        if (canResetNow()) {
            resetTimer.reason = reason;
            resetTimer.restart();
        } else {
            logDebug("requestReset deferred (not ready): " + reason
                + " renderRunning=" + renderRunning
                + " scene=" + sceneVisible
                + " sim=" + simGridWidth + "x" + simGridHeight);
        }
    }

    function canResetNow() {
        return renderRunning && simGridWidth >= 16 && simGridHeight >= 16;
    }

    function resetSimulation(reason) {
        if (!canResetNow()) {
            pendingResetRequested = true;
            pendingResetReason = reason;
            return;
        }
        pendingResetRequested = false;
        pendingResetReason = "";

        discardStamp();
        resetClockState(true);

        generation = 0;
        inactivityCounter = 0;
        stepsSincePatternInjection = 0;
        rescueCooldownSteps = 0;
        stepBudget = 0.0;
        resetActivityModel();

        // Both ping-pong targets start from the same random world.
        randomSeed = Math.random() * 1000.0;
        applyStampA = false;
        applyStampB = false;
        seedModeA = true;
        seedModeB = true;
        currentStateIsA = true;
        stateATexture.scheduleUpdate();
        stateBTexture.scheduleUpdate();
        awaitFrame();
        simulationInitialized = true;

        if (!activeRule.valid) {
            logDebug("invalid ruleString: " + cfgRuleString + " ; using " + Rules.LIFE);
        }
        if (clockModeEnabled) {
            refreshClock(true);
        }
        // After the clock, so nothing is placed underneath it.
        seedStarterPatterns();
        seedStartupGun();
        logDebug("simulation reset: " + reason + " (" + simGridWidth + "x" + simGridHeight
            + ") coverage=" + startupCoverage.toFixed(4));
    }

    function awaitFrame() {
        framePending = true;
        const win = root.Window.window;
        if (win) {
            win.update();
        }
    }

    function runOneStep() {
        if (!simulationInitialized || framePending) {
            return false;
        }

        runClockTransitionStep();
        maintainClockDisplay();

        const stamping = stampPainted;
        if (currentStateIsA) {
            seedModeB = false;
            applyStampB = stamping;
            stateBTexture.scheduleUpdate();
        } else {
            seedModeA = false;
            applyStampA = stamping;
            stateATexture.scheduleUpdate();
        }
        currentStateIsA = !currentStateIsA;
        if (stamping) {
            stampAppliedSeq = stampPaintedSeq;
        }

        inactivityCounter += 1;
        stepsSincePatternInjection += 1;
        rescueCooldownSteps = Math.max(0, rescueCooldownSteps - 1);
        generation += 1;
        livingSurface.worldStepped();
        if (generation >= settleAt && !worldSettled) {
            worldSettled = true;
        }
        awaitFrame();
        return true;
    }

    Rectangle {
        anchors.fill: parent
        color: worldGroundColor
    }

    ShaderEffect {
        id: statePassA
        visible: false
        width: simGridWidth
        height: simGridHeight

        property variant prevState: stateBTexture
        property variant stampTexture: stampTexture
        property vector2d texSize: Qt.vector2d(simGridWidth, simGridHeight)
        property real density: root.startupCoverage
        property real randomSeed: root.randomSeed
        property real wrapEdges: cfgWrapEdges ? 1.0 : 0.0
        property real seedMode: root.seedModeA ? 1.0 : 0.0
        property real applyStamp: root.applyStampA ? 1.0 : 0.0
        property real bornMask: root.activeRule.born
        property real surviveMask: root.activeRule.survive
        property vector4d clockRect: Qt.vector4d(clockRegionX, clockRegionY, clockRegionW, clockRegionH)
        property real clockEnabled: clockModeEnabled && clockRegionValid ? 1.0 : 0.0
        property real clockPad: clockBarrierPadding
        property real dyingDecayStep: 1.0 / Math.max(1, effectiveDyingFadeTicks)
        property real lineage: livingLook ? 1.0 : 0.0
        property real lineageEpoch: root.lineageEpoch

        fragmentShader: Qt.resolvedUrl("../shaders/life_step.frag.qsb")
    }

    ShaderEffectSource {
        id: stateATexture
        visible: false
        sourceItem: statePassA
        hideSource: true
        live: false
        recursive: false
        smooth: false
        textureSize: Qt.size(simGridWidth, simGridHeight)
    }

    ShaderEffect {
        id: statePassB
        visible: false
        width: simGridWidth
        height: simGridHeight

        property variant prevState: stateATexture
        property variant stampTexture: stampTexture
        property vector2d texSize: Qt.vector2d(simGridWidth, simGridHeight)
        property real density: root.startupCoverage
        property real randomSeed: root.randomSeed
        property real wrapEdges: cfgWrapEdges ? 1.0 : 0.0
        property real seedMode: root.seedModeB ? 1.0 : 0.0
        property real applyStamp: root.applyStampB ? 1.0 : 0.0
        property real bornMask: root.activeRule.born
        property real surviveMask: root.activeRule.survive
        property vector4d clockRect: Qt.vector4d(clockRegionX, clockRegionY, clockRegionW, clockRegionH)
        property real clockEnabled: clockModeEnabled && clockRegionValid ? 1.0 : 0.0
        property real clockPad: clockBarrierPadding
        property real dyingDecayStep: 1.0 / Math.max(1, effectiveDyingFadeTicks)
        property real lineage: livingLook ? 1.0 : 0.0
        property real lineageEpoch: root.lineageEpoch

        fragmentShader: Qt.resolvedUrl("../shaders/life_step.frag.qsb")
    }

    ShaderEffectSource {
        id: stateBTexture
        visible: false
        sourceItem: statePassB
        hideSource: true
        live: false
        recursive: false
        smooth: false
        textureSize: Qt.size(simGridWidth, simGridHeight)
    }

    Canvas {
        id: stampCanvas
        visible: false
        width: simGridWidth
        height: simGridHeight
        renderStrategy: Canvas.Cooperative

        property var pendingCells: []
        property var pendingClears: []

        property int drawnSeq: 0

        onPaint: {
            // The generation on its way to the screen still reads the cells drawn last.
            if (root.framePending) {
                return;
            }
            root.dropAppliedStamps();
            drawnSeq = root.stampQueuedSeq;
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.fillStyle = "#0000ff";
            for (let j = 0; j < pendingClears.length; ++j) {
                const area = pendingClears[j].area;
                ctx.fillRect(area.x, area.y, area.width, area.height);
            }
            ctx.fillStyle = "#ffffff";
            for (let i = 0; i < pendingCells.length; ++i) {
                ctx.fillRect(pendingCells[i].x, pendingCells[i].y, 1, 1);
            }
        }

        onPainted: {
            stampTexture.scheduleUpdate();
            root.stampPaintedSeq = Math.max(root.stampPaintedSeq, drawnSeq);
        }
    }

    ShaderEffectSource {
        id: stampTexture
        visible: false
        sourceItem: stampCanvas
        hideSource: true
        live: false
        recursive: false
        smooth: false
        textureSize: Qt.size(simGridWidth, simGridHeight)
    }

    ShaderEffect {
        id: tileProbePass
        visible: false
        x: 0
        y: 0
        width: Math.max(1, activityCols)
        height: Math.max(1, activityRows)

        property variant stateTexture: currentStateIsA ? stateATexture : stateBTexture
        property variant prevStateTexture: currentStateIsA ? stateBTexture : stateATexture
        property vector2d texSize: Qt.vector2d(simGridWidth, simGridHeight)
        property vector2d tiles: Qt.vector2d(activityCols, activityRows)
        property real nonce: tileProbeNonce
        property real _padding0: 0.0

        fragmentShader: Qt.resolvedUrl("../shaders/tile_probe.frag.qsb")
    }

    ShaderEffectSource {
        id: tileProbeTexture
        visible: false
        // grabToImage() refuses items without a size.
        width: Math.max(1, activityCols)
        height: Math.max(1, activityRows)
        sourceItem: tileProbePass
        hideSource: true
        live: false
        recursive: false
        smooth: false
        textureSize: Qt.size(Math.max(1, activityCols), Math.max(1, activityRows))
    }

    Image {
        id: tileProbeImage
        visible: false
        cache: false
        asynchronous: false
        onStatusChanged: {
            if (status === Image.Ready) {
                tileProbeCanvas.requestPaint();
            } else if (status === Image.Error && root.tileProbeInFlight) {
                root.finishTileProbe(false, "image error");
            }
        }
    }

    Canvas {
        id: tileProbeCanvas
        visible: false
        width: Math.max(1, tileProbeImage.sourceSize.width)
        height: Math.max(1, tileProbeImage.sourceSize.height)
        renderTarget: Canvas.Image

        onPaint: {
            if (tileProbeImage.status !== Image.Ready || !root.tileProbeInFlight) {
                return;
            }
            const w = tileProbeImage.sourceSize.width;
            const h = tileProbeImage.sourceSize.height;
            if (w < 1 || h < 1) {
                root.finishTileProbe(false, "zero size");
                return;
            }
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, w, h);
            ctx.drawImage(tileProbeImage, 0, 0);
            root.consumeTileProbe(ctx.getImageData(0, 0, w, h).data, w, h);
        }
    }

    ShaderEffect {
        id: visualizePass
        visible: !livingLook && worldVisible
        anchors.fill: parent

        property variant stateTexture: currentStateIsA ? stateATexture : stateBTexture
        property variant prevStateTexture: currentStateIsA ? stateBTexture : stateATexture
        property color aliveColor: cfgAliveColor
        property color deadColor: cfgDeadColor
        property color backgroundColor: cfgBackgroundColor
        property real contrast: cfgPhotoSafe ? cfgSafeContrast : 1.0
        property real safeMode: cfgPhotoSafe ? 1.0 : 0.0
        property real safeSaturation: cfgSafeSaturation
        property real dyingPower: effectiveDyingFadeEnabled ? 0.5 : 0.0
        property vector2d texSize: Qt.vector2d(simGridWidth, simGridHeight)
        property real cellShapeMode: cfgCellShape === "Go Board" ? 2.0 : (cfgCellShape === "Circle" ? 1.0 : 0.0)
        property real goBoardGrid: cfgCellShape === "Go Board" ? 1.0 : 0.0
        property real _padding0: 0.0
        property real _padding1: 0.0

        fragmentShader: Qt.resolvedUrl("../shaders/visualize.frag.qsb")
    }

    LivingSurface {
        id: livingSurface
        visible: livingLook && worldVisible
        anchors.fill: parent

        style: cfgVisualStyle
        stateTexture: currentStateIsA ? stateATexture : stateBTexture
        gridSize: Qt.vector2d(simGridWidth, simGridHeight)
        colorFromKin: cfgFlowColorSource === "Family"
        dye: cfgKilimDye
        pattern: cfgKilimPattern
        smoothMotion: cfgSmoothMotion
        stepsPerSecond: effectiveTps
        contrast: cfgPhotoSafe ? cfgSafeContrast : 1.0
        saturation: cfgPhotoSafe ? cfgSafeSaturation : 1.0
    }

    Rectangle {
        id: clockFaceOverlay
        visible: clockModeEnabled && clockRegionValid && (renderRunning || cfgClockWhilePaused)
        z: 14
        clip: true
        radius: 6
        color: root.renderPaletteActivity(0.0, 0.96)

        readonly property real pad: clockBarrierPadding
        x: Math.max(0, Math.floor(((clockRegionX - pad) / Math.max(1, simGridWidth)) * root.width))
        y: Math.max(0, Math.floor(((clockRegionY - pad) / Math.max(1, simGridHeight)) * root.height))
        width: Math.max(2, Math.floor(((clockRegionW + pad * 2) / Math.max(1, simGridWidth)) * root.width))
        height: Math.max(2, Math.floor(((clockRegionH + pad * 2) / Math.max(1, simGridHeight)) * root.height))

        Repeater {
            model: root.clockRenderCells && root.clockRenderCells.length ? root.clockRenderCells : root.clockCurrentCells
            delegate: Rectangle {
                required property var modelData

                readonly property real cellW: root.width / Math.max(1, root.simGridWidth)
                readonly property real cellH: root.height / Math.max(1, root.simGridHeight)
                readonly property real visualScale: root.clockOverlayScale()
                readonly property real pixelW: Math.max(1, Math.ceil(cellW * visualScale))
                readonly property real pixelH: Math.max(1, Math.ceil(cellH * visualScale))
                readonly property real baseX: (modelData.x / Math.max(1, root.simGridWidth)) * root.width
                readonly property real baseY: (modelData.y / Math.max(1, root.simGridHeight)) * root.height

                x: Math.floor(baseX + (cellW - pixelW) * 0.5) - clockFaceOverlay.x
                y: Math.floor(baseY + (cellH - pixelH) * 0.5) - clockFaceOverlay.y
                width: pixelW
                height: pixelH
                color: root.renderPaletteActivity(1.0, cfgPhotoSafe ? 0.88 : 1.0)
                radius: cfgCellShape === "Square" ? 0 : Math.min(width, height) * 0.5
            }
        }
    }

    Rectangle {
        id: clockBoundaryOverlay
        visible: clockModeEnabled && clockRegionValid && (renderRunning || cfgClockWhilePaused)
        z: 15
        color: "transparent"
        radius: 6

        readonly property real pad: clockBarrierPadding
        x: Math.max(0, Math.floor(((clockRegionX - pad) / Math.max(1, simGridWidth)) * root.width))
        y: Math.max(0, Math.floor(((clockRegionY - pad) / Math.max(1, simGridHeight)) * root.height))
        width: Math.max(2, Math.floor(((clockRegionW + pad * 2) / Math.max(1, simGridWidth)) * root.width))
        height: Math.max(2, Math.floor(((clockRegionH + pad * 2) / Math.max(1, simGridHeight)) * root.height))

        border.width: Math.max(1, clockBarrierThickness)
        border.color: root.renderPaletteActivity(0.72, 0.55)
    }

    Rectangle {
        id: chillDimOverlay
        anchors.fill: parent
        z: 18
        color: Qt.darker(worldGroundColor, 3.0)
        opacity: chillDimAmount
        visible: chillDimAmount > 0.002
        Behavior on opacity { NumberAnimation { duration: 1500 } }
    }

    DesktopPointer {
        id: desktopPointer
        wallpaper: root
        enabled: cfgCursorDrawEnabled && renderRunning
        onDragged: (fromX, fromY, toX, toY) => root.paintStroke(fromX, fromY, toX, toY)
        onClicked: (x, y) => root.stampClickAt(x, y)
    }

    // Loaded on demand: the wallpaper must keep working without the task manager module.
    Loader {
        id: coverageLoader
        active: cfgPauseWhenCovered
        source: "CoverageMonitor.qml"
        // X11 reports windows in physical pixels, Wayland in scaled ones. The origin of a
        // screen is never scaled.
        onLoaded: item.screenRect = Qt.binding(function () {
            const scale = Qt.platform.pluginName === "xcb" ? root.Screen.devicePixelRatio : 1.0;
            return Qt.rect(root.Screen.virtualX, root.Screen.virtualY,
                Math.round(root.Screen.width * scale), Math.round(root.Screen.height * scale));
        })
        onStatusChanged: {
            if (status === Loader.Error) {
                console.warn("[konway] window coverage is unavailable; the wallpaper will not pause behind windows");
            }
        }
    }

    // Only X11 needs this: there, desktops keep drawing behind the lock screen.
    Loader {
        id: lockLoader
        active: Qt.platform.pluginName === "xcb"
        source: "LockMonitor.qml"
    }

    Connections {
        id: windowEvents
        target: root.Window.window
        function onFrameSwapped() {
            root.framePending = false;
            root.frameStalled = false;
            if (root.stampQueuedSeq > root.stampPaintedSeq) {
                stampCanvas.requestPaint();
            }
        }
        // The simulation lives in textures, which are lost with the graphics context.
        function onSceneGraphInvalidated() {
            root.framePending = false;
            root.requestReset("graphics context lost");
        }
    }

    // Plasma may miss a frame while the desktop is not being shown.
    Timer {
        interval: 2000
        repeat: true
        running: framePending && renderRunning
        onTriggered: {
            root.frameStalled = true;
            root.awaitFrame();
        }
    }

    QQC2.Label {
        objectName: "graphicsNotice"
        visible: !graphicsSupported
        anchors.centerIn: parent
        width: Math.min(parent.width * 0.7, 640)
        wrapMode: Text.WordWrap
        horizontalAlignment: Text.AlignHCenter
        text: visible ? L10n.trIn(root.cfgString("language", ""), "Konway needs hardware-accelerated graphics (OpenGL or Vulkan), but Plasma is using software rendering on this system.") : ""
        color: cfgAliveColor
        font.pixelSize: 18
    }

    QQC2.Label {
        visible: cfgDebug
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 12
        text: "Konway | gen=" + generation
            + " | sim=" + simGridWidth + "x" + simGridHeight
            + " | tps=" + Number(effectiveTps).toFixed(effectiveTps < 1.0 ? 2 : 1)
            + " | driverHz=" + effectiveStepRate
            + (cfgSyncFpsWithTps ? " (sync)" : " (manual)")
            + " | covered=" + Math.round(coveredFraction * 100) + "%"
            + (adaptiveInjectionActive
                ? " | adaptive occ=" + Number(activityInfo.occupancy).toFixed(2)
                    + " hot=" + Number(activityInfo.hotCoverage).toFixed(2)
                    + " P=" + Number(activityInfo.pressure).toFixed(2)
                    + " stale=" + activityInfo.stale
                : " | classic")
        color: "#d8e4de"
        font.pixelSize: 12
        z: 5
    }

    Timer {
        id: stepTimer
        repeat: true
        running: renderRunning
        interval: Math.max(8, Math.round(1000 / effectiveStepRate))
        onTriggered: {
            // Capped, so a stall is never followed by a burst of generations.
            stepBudget = Math.min(1.5, stepBudget + effectiveTps / effectiveStepRate);
            if (stepBudget >= 0.999 && root.runOneStep()) {
                stepBudget = Math.max(0.0, stepBudget - 1.0);
            }
        }
    }

    Timer {
        id: injectorTimer
        repeat: true
        running: worldMoving && cfgAutoInject
        interval: adaptiveInjectionActive ? adaptiveTickMs : effectiveInjectIntervalMs
        onTriggered: root.runInjectorTick()
    }

    Timer {
        id: tileProbeTimer
        repeat: true
        // While unhealthy the classic injector covers for us; keep retrying slowly.
        running: worldMoving && simulationInitialized && cfgAutoInject
        interval: tileProbeHealthy ? tileProbeIntervalMs : 10000
        onTriggered: root.requestTileProbe()
    }

    Timer {
        id: tileProbeTimeout
        repeat: false
        interval: 1500
        property int requestId: 0
        onTriggered: {
            if (!tileProbeInFlight || requestId !== tileProbeRequestId) {
                return;
            }
            tileProbeRequestId += 1;
            root.finishTileProbe(false, "timeout");
        }
    }

    Timer {
        id: chillTimer
        repeat: true
        running: cfgChillMode
        triggeredOnStart: true
        interval: renderRunning ? 1000 : 60000
        onTriggered: root.updateChillState()
    }

    Timer {
        id: clockTimer
        repeat: true
        running: clockModeEnabled && simulationInitialized && (renderRunning || cfgClockWhilePaused)
        interval: 1000
        onTriggered: root.refreshClock(false)
    }

    Timer {
        id: resetTimer
        repeat: false
        interval: 45
        property string reason: "unspecified"
        onTriggered: root.resetSimulation(reason)
    }

    Timer {
        id: resetPumpTimer
        repeat: true
        running: pendingResetRequested
        interval: 180
        onTriggered: {
            if (!pendingResetRequested || !renderRunning) {
                return;
            }
            if (!resetTimer.running) {
                resetTimer.reason = pendingResetReason.length > 0 ? pendingResetReason : "pump reset";
                if (canResetNow()) {
                    resetTimer.restart();
                }
            }
        }
    }

    onViewportWidthPxChanged: requestReset("size changed")
    onViewportHeightPxChanged: requestReset("size changed")

    // Classic and the living looks read the state texture differently. A few generations
    // convert it, also when the change is made while the world is paused.
    onLivingLookChanged: {
        settleAt = generation + settleGenerations;
        worldSettled = false;
    }
    onCfgCellSizeChanged: requestReset("cell size changed")
    onCfgWrapEdgesChanged: requestReset("topology changed")
    onCfgRuleStringChanged: requestReset("rule changed")
    onCfgInitialDensityChanged: requestReset("startup intensity changed")
    onCfgSimDownscaleChanged: requestReset("downscale changed")
    onCfgSyncFpsWithTpsChanged: stepBudget = 0.0
    onCfgMaxFpsChanged: stepBudget = 0.0
    onEffectiveSimDownscaleChanged: {
        if (effectiveSimDownscale > cfgSimDownscale) {
            logDebug("sim downscale safety clamp requested=" + cfgSimDownscale
                + " effective=" + effectiveSimDownscale
                + " budget=" + simCellBudget);
        }
    }
    onCfgTpsChanged: stepBudget = 0.0
    onCfgSafeUltraLowTpsEnabledChanged: stepBudget = 0.0
    onCfgSafeUltraLowTpsChanged: stepBudget = 0.0
    onCfgPhotoSafeChanged: stepBudget = 0.0
    onCfgDyingFadeTicksChanged: logDebug("dying fade ticks=" + cfgDyingFadeTicks)
    onCfgPreviewSeedRequestChanged: checkPreviewSeedRequest()
    onCfgReseedRequestChanged: checkReseedRequest()
    onCfgClockScaleChanged: rebuildClockNow()
    onCfgClockHourFormatChanged: rebuildClockNow()
    onCfgClockShowAmPmChanged: rebuildClockNow()
    onCfgClockLeadingZeroChanged: rebuildClockNow()
    onCfgClockModeChanged: {
        requestReset(clockModeEnabled ? "clock mode enabled" : "clock mode disabled");
    }

    onRenderRunningChanged: {
        logDebug("renderRunning=" + renderRunning
            + " appActive=" + appActive
            + " locked=" + pausedByLock
            + " covered=" + coveredFraction.toFixed(2)
            + " pauseWhenHidden=" + cfgPauseWhenHidden);
        stepBudget = 0.0;
        if (renderRunning) {
            if (pendingResetRequested) {
                resetTimer.reason = pendingResetReason.length > 0 ? pendingResetReason : "deferred reset";
                if (canResetNow()) {
                    resetTimer.restart();
                }
            } else if (!simulationInitialized) {
                requestReset("render started");
            } else if (clockModeEnabled) {
                refreshClock(true);
            }
            checkConfigRequests();
            requestTileProbe();
            updateChillState();
        }
    }

    onFrameStalledChanged: logDebug("frameStalled=" + frameStalled)
    onCoveredFractionChanged: logDebug("covered=" + coveredFraction.toFixed(3))
    onCfgChillModeChanged: updateChillState()
    onCfgChillBreathingChanged: updateChillState()
    onCfgChillDimEnabledChanged: updateChillState()
    onCfgChillDimLevelChanged: updateChillState()
    onCfgChillDimStartChanged: updateChillState()
    onCfgChillDimEndChanged: updateChillState()
    onCfgInjectionStyleChanged: {
        tileProbeFailureStreak = 0;
        resetActivityModel();
    }
    onActivityColsChanged: resetActivityModel()
    onActivityRowsChanged: resetActivityModel()

    onCfgDebugChanged: console.log("[konway] debug logging " + (cfgDebug ? "enabled" : "disabled"))

    Component.onCompleted: {
        loadPatternIndex();
        // Requests saved by an earlier session are not new requests.
        lastPreviewSeedRequest = cfgPreviewSeedRequest;
        lastReseedRequest = cfgReseedRequest;
        requestReset("startup");
    }

    Component.onDestruction: {
        stepTimer.running = false;
        injectorTimer.running = false;
        tileProbeTimer.running = false;
        tileProbeTimeout.running = false;
        chillTimer.running = false;
        clockTimer.running = false;
        resetTimer.running = false;
    }
}
