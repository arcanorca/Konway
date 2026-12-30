import QtQuick
import QtQuick.Window
import "../lib/looks.js" as Looks

// Draws the Flow and Kilim looks. Classic keeps its own pass in main.qml and creates
// nothing here.
Item {
    id: surface

    property string style: "Classic"
    property var stateTexture: null
    property vector2d gridSize: Qt.vector2d(1, 1)
    property bool colorFromKin: false
    // Names or lists of colors, see chosen() in looks.js.
    property string flowPalette: "Aurora"
    property string dye: "Madder"
    // Three colors while the rule has rival families, otherwise none.
    property var familyColors: []
    property string pattern: "Diamond"
    property bool smoothMotion: true
    property real stepsPerSecond: 3
    property real contrast: 1.0
    property real saturation: 1.0
    property var clockTexture: stateTexture
    property bool clockOn: false
    // See ClockTexture.
    property vector4d clockArea: Qt.vector4d(0, 0, 1, 1)
    property real clockPitch: 1

    // Progress of the change between two generations. 1 means at rest: nothing is redrawn.
    property real phase: 1.0
    // Position of the Flow light field. All its rates are multiples of 0.1 (see flow.vert),
    // so it can wrap here without a visible jump.
    property real flowTime: Math.random() * flowPeriod
    readonly property real flowPeriod: 20 * Math.PI

    // Kilim changes slowly over the whole generation, Flow quickly and then rests.
    readonly property bool slowChange: style === "Kilim"
    readonly property int usualFrameMs: slowChange ? 66 : 50
    readonly property real easeMs: slowChange
        ? Math.min(600, 1000 / Math.max(0.1, stepsPerSecond))
        : Math.min(260, 800 / Math.max(0.1, stepsPerSecond))
    // Whole frames fill the change, so that the last one is not drawn just before the next generation.
    readonly property int frameMs: Math.ceil(easeMs / Math.max(1, Math.round(easeMs / usualFrameMs)))
    // Above about eight generations a second there is no room left for a transition.
    readonly property bool easing: smoothMotion && visible && style !== "Classic" && easeMs >= 2 * usualFrameMs
    readonly property real cellPx: width * Screen.devicePixelRatio / Math.max(1, gridSize.x)
    readonly property var dyes: Looks.dyeSet(dye)
    readonly property bool rivals: familyColors.length === 3
    // Rival families are three hues, which fall on every other yarn.
    readonly property var yarns: rivals
        ? [familyColors[0], dyes.yarns[1], familyColors[1], dyes.yarns[3], familyColors[2]] : dyes.yarns
    readonly property var lightSet: Looks.flowSet(flowPalette)
    // Colors along the hues, none for all hues.
    readonly property var lights: rivals ? familyColors : (lightSet ? lightSet.lights : [])

    property real easeStart: 0
    property real lastFlowUpdate: 0

    onEasingChanged: {
        if (!easing) {
            motionTimer.stop();
            phase = 1.0;
        }
    }

    function advanceFlow(now) {
        const elapsed = Math.max(0, Math.min(1000, now - lastFlowUpdate));
        lastFlowUpdate = now;
        flowTime = (flowTime + elapsed * 0.000035) % flowPeriod;
    }

    // Called after each generation.
    function worldStepped() {
        if (style === "Classic" || !visible) {
            return;
        }
        const now = Date.now();
        advanceFlow(now);
        if (easing) {
            easeStart = now;
            phase = 0.0;
            motionTimer.restart();
        }
    }

    Timer {
        id: motionTimer
        repeat: true
        interval: surface.frameMs
        onTriggered: {
            const now = Date.now();
            surface.advanceFlow(now);
            // A clock set backwards must not leave the transition hanging.
            const progress = now < surface.easeStart ? 1.0 : (now - surface.easeStart) / surface.easeMs;
            // Timers may be a little early, which is no reason for one more frame.
            surface.phase = progress > 0.97 ? 1.0 : progress;
            if (surface.phase >= 1.0) {
                stop();
            }
        }
    }

    Loader {
        anchors.fill: parent
        sourceComponent: surface.style === "Flow" ? flowPass : (surface.style === "Kilim" ? kilimPass : null)
    }

    Component {
        id: flowPass

        ShaderEffect {
            property var stateTexture: surface.stateTexture
            property var clockTexture: surface.clockTexture
            property real clockShown: surface.clockOn ? 1.0 : 0.0
            property vector4d clockArea: surface.clockArea
            property real clockPitch: surface.clockPitch
            property real phase: surface.phase
            property vector2d texSize: surface.gridSize
            property real cellPx: surface.cellPx
            property real flowTime: surface.flowTime
            property real colorFromKin: surface.colorFromKin ? 1.0 : 0.0
            property real contrast: surface.contrast
            property real saturation: surface.saturation
            property real tints: surface.lights.length
            property color tint0: surface.lights[0] || "black"
            property color tint1: surface.lights[1] || "black"
            property color tint2: surface.lights[2] || "black"
            property color tint3: surface.lights[3] || "black"
            // Transparent for the ground of Aurora.
            property color ownGround: surface.lightSet ? surface.lightSet.ground : "transparent"

            mesh: GridMesh { resolution: Qt.size(64, 36) }
            vertexShader: Qt.resolvedUrl("../../shaders/flow.vert.qsb")
            fragmentShader: Qt.resolvedUrl("../../shaders/flow.frag.qsb")
        }
    }

    Component {
        id: kilimPass

        ShaderEffect {
            property var stateTexture: surface.stateTexture
            property var clockTexture: surface.clockTexture
            property real clockShown: surface.clockOn ? 1.0 : 0.0
            property vector4d clockArea: surface.clockArea
            property real clockPitch: surface.clockPitch
            property var woolTexture: ShaderEffectSource {
                sourceItem: Image {
                    width: 512
                    height: 512
                    source: Qt.resolvedUrl("../../textures/wool.jpg")
                }
                textureSize: Qt.size(512, 512)
                wrapMode: ShaderEffectSource.Repeat
                mipmap: true
                smooth: true
                live: false
            }
            property var motifTexture: Image {
                visible: false
                smooth: false
                source: {
                    const file = Looks.patternFile(surface.pattern);
                    return file ? Qt.resolvedUrl("../../textures/" + file) : "";
                }
            }
            property vector2d motifSize: motifTexture.status === Image.Ready
                ? Qt.vector2d(motifTexture.sourceSize.width, motifTexture.sourceSize.height)
                : Qt.vector2d(0, 0)
            property real motifMirrored: Looks.patternMirrored(surface.pattern) ? 1.0 : 0.0
            property real phase: surface.phase
            property vector2d texSize: surface.gridSize
            property real cellPx: surface.cellPx
            property real contrast: surface.contrast
            property real saturation: surface.saturation
            property color groundColor: surface.dyes.ground
            property color yarn0: surface.yarns[0]
            property color yarn1: surface.yarns[1]
            property color yarn2: surface.yarns[2]
            property color yarn3: surface.yarns[3]
            property color yarn4: surface.yarns[4]

            fragmentShader: Qt.resolvedUrl("../../shaders/kilim.frag.qsb")
        }
    }
}
