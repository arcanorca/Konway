import QtQuick
import "../lib/rules.js" as Rules

// Computes one generation of the world with life_step.frag, one pixel per cell. The input of
// the shader is listed only here; the wallpaper and the live preview say what differs.
ShaderEffect {
    id: pass

    required property var rule
    property bool wrap: true
    // Start a new world instead of continuing the last one.
    property bool seeding: false
    property bool stamping: false
    // Follow the age and family of cells, for looks and rules that need them.
    property bool tracking: false
    property int fadeTicks: 1
    property int generation: 0

    property var prevState: null
    property var stampTexture: null
    property vector2d texSize: Qt.vector2d(width, height)
    property real density: 0.12
    property real randomSeed: 0
    readonly property real wrapEdges: wrap ? 1.0 : 0.0
    readonly property real seedMode: seeding ? 1.0 : 0.0
    readonly property real applyStamp: stamping ? 1.0 : 0.0
    readonly property real bornMask: rule.born
    readonly property real surviveMask: rule.survive
    // Cells that are kept free for the clock, and how far around it.
    property vector4d clockRect: Qt.vector4d(0, 0, 0, 0)
    property real clockEnabled: 0.0
    property real clockPad: 0.0
    readonly property real dyingDecayStep: 1.0 / Math.max(1, fadeTicks)
    readonly property real lineage: tracking ? 1.0 : 0.0
    // Drifts through the hues, so that seeds planted at the same spot differ over time.
    readonly property real lineageEpoch: (generation * 0.0137) % 1.0
    readonly property vector2d aging: Rules.aging(rule)
    readonly property vector4d families: Rules.families(rule)

    visible: false
    fragmentShader: Qt.resolvedUrl("../../shaders/life_step.frag.qsb")
}
