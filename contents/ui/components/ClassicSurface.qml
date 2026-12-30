import QtQuick
import "../lib/rules.js" as Rules

// Draws the Classic look with visualize.frag. The input of the shader is listed only here;
// the wallpaper, the live preview and the clock picture say what differs.
ShaderEffect {
    property vector2d gridSize: Qt.vector2d(1, 1)
    property string cellShape: "Square"
    // Null for a world without life.
    property var rule: null
    property bool fading: false
    property int fadeTicks: 1
    property bool safe: false
    property real safeContrast: 1.0
    property real safeSaturation: 1.0

    property var stateTexture: null
    property var prevStateTexture: stateTexture
    property var clockTexture: stateTexture
    // As in LivingSurface.
    property vector4d clockArea: Qt.vector4d(0, 0, 1, 1)
    property real clockPitch: 1
    property bool clockOn: false
    readonly property real clockShown: clockOn ? 1.0 : 0.0
    property color aliveColor: "#50C878"
    // Of rival families, for rules that have them.
    property var familyColors: []
    readonly property color family0: familyColors.length === 3 ? familyColors[0] : aliveColor
    readonly property color family1: familyColors.length === 3 ? familyColors[1] : aliveColor
    readonly property color family2: familyColors.length === 3 ? familyColors[2] : aliveColor
    property color deadColor: "#1A1A1A"
    property color backgroundColor: "#1A1A1A"
    readonly property vector2d texSize: gridSize
    readonly property real contrast: safe ? safeContrast : 1.0
    readonly property real safeMode: safe ? 1.0 : 0.0
    readonly property real dyingPower: fading ? 0.5 : 0.0
    readonly property real cellShapeMode: cellShape === "Go Board" ? 2.0 : (cellShape === "Circle" ? 1.0 : 0.0)
    readonly property real goBoardGrid: cellShape === "Go Board" ? 1.0 : 0.0
    readonly property vector2d tracked: rule ? Rules.drawing(rule, fadeTicks) : Qt.vector2d(0, 0)

    fragmentShader: Qt.resolvedUrl("../../shaders/visualize.frag.qsb")
}
