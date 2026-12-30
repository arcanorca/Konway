import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import "../lib/looks.js" as Looks
import "../lib/rules.js" as Rules

// A small running world drawn with the wallpaper's own shaders, so colors, cell size,
// speed and rule look exactly as they will on the desktop.
Rectangle {
    id: preview

    property string look: "Classic"
    property bool colorFromKin: false
    property string dye: "Madder"
    property string pattern: "Diamond"
    property bool smoothMotion: true
    property color aliveColor: "#50C878"
    property color deadColor: "#1A1A1A"
    property color groundColor: "#1A1A1A"
    property string cellShape: "Go Board"
    property int fadeTicks: 1
    property bool fading: true
    property bool safe: false
    property real contrast: 1.0
    property real saturation: 1.0
    property int cellSize: 10
    property real stepsPerSecond: 3
    property var rule: Rules.parseRule(Rules.LIFE)
    property bool wrap: true
    // 0 .. 1, or negative to add nothing after the start.
    property real liveliness: 0.5
    property real dim: 0.0

    readonly property bool living: look !== "Classic"
    readonly property var lookColors: Looks.overlayColors(look, dye)
    readonly property bool windowOpen: Window.visibility !== Window.Hidden
    readonly property bool canDraw: GraphicsInfo.api !== GraphicsInfo.Software
    // Tall cells would leave only a few rows, too few for anything to live in, so the
    // world may be larger than the visible part. It grows a dozen rows at a time, because
    // every new size starts a new world.
    readonly property int gridW: Math.max(24, Math.ceil(width / cellSize))
    readonly property int gridH: Math.max(24, Math.ceil(height / cellSize / 12) * 12)

    property int generation: 0
    property int quietSteps: 0
    property bool seeding: true
    property real randomSeed: Math.random() * 1000

    color: living ? lookColors.ground : groundColor
    radius: 5
    clip: true

    function restart() {
        seeding = true;
        randomSeed = Math.random() * 1000;
        generation = 0;
        quietSteps = 0;
        stampCells.model = [];
        world.scheduleUpdate();
    }

    // A handful of random cells somewhere, as the wallpaper's own injections do.
    function plant() {
        const left = Math.floor(Math.random() * Math.max(1, gridW - 6));
        const top = Math.floor(Math.random() * Math.max(1, gridH - 6));
        const cells = [];
        for (let y = 0; y < 5; ++y) {
            for (let x = 0; x < 5; ++x) {
                if (Math.random() < 0.45) {
                    cells.push({ px: left + x, py: top + y });
                }
            }
        }
        stampCells.model = cells;
    }

    function step() {
        if (generation >= 400) {
            restart();
            return;
        }
        seeding = false;
        stampCells.model = [];
        quietSteps += 1;
        if (liveliness >= 0 && quietSteps > 26 - 20 * liveliness) {
            quietSteps = 0;
            plant();
        }
        generation += 1;
        world.scheduleUpdate();
        surface.worldStepped();
    }

    onGridWChanged: Qt.callLater(restart)
    onGridHChanged: Qt.callLater(restart)
    onLivingChanged: Qt.callLater(restart)
    onRuleChanged: Qt.callLater(restart)
    Component.onCompleted: restart()

    Timer {
        interval: 1000 / Math.max(0.2, preview.stepsPerSecond)
        repeat: true
        running: preview.canDraw && preview.windowOpen && preview.visible && preview.width > 8 && preview.height > 8
        onTriggered: preview.step()
    }

    ShaderEffect {
        id: stepPass
        visible: false
        width: preview.gridW
        height: preview.gridH

        // The world feeds itself, and that loop would keep these items attached to a window
        // that is being destroyed, which crashes Plasma. So it is cut when the window closes.
        property var prevState: preview.windowOpen ? world : null
        property var stampTexture: stampSource
        property vector2d texSize: Qt.vector2d(preview.gridW, preview.gridH)
        property real density: 0.12
        property real randomSeed: preview.randomSeed
        property real wrapEdges: preview.wrap ? 1.0 : 0.0
        property real seedMode: preview.seeding ? 1.0 : 0.0
        property real applyStamp: stampCells.count > 0 ? 1.0 : 0.0
        property real bornMask: preview.rule.born
        property real surviveMask: preview.rule.survive
        property vector4d clockRect: Qt.vector4d(0, 0, 0, 0)
        property real clockEnabled: 0.0
        property real clockPad: 0.0
        property real dyingDecayStep: 1.0 / Math.max(1, preview.fadeTicks)
        property real lineage: preview.living || preview.rule.tracked ? 1.0 : 0.0
        property real lineageEpoch: (preview.generation * 0.0137) % 1.0
        property vector2d aging: Rules.aging(preview.rule)
        property vector4d families: Rules.families(preview.rule)

        fragmentShader: Qt.resolvedUrl("../../shaders/life_step.frag.qsb")
    }

    ShaderEffectSource {
        id: world
        visible: false
        sourceItem: stepPass
        live: false
        recursive: true
        smooth: false
        textureSize: Qt.size(preview.gridW, preview.gridH)
    }

    Rectangle {
        id: stampBoard
        visible: false
        width: preview.gridW
        height: preview.gridH
        color: "black"

        Repeater {
            id: stampCells
            model: []
            delegate: Rectangle {
                required property var modelData
                x: modelData.px
                y: modelData.py
                width: 1
                height: 1
                color: "white"
                antialiasing: false
            }
        }
    }

    ShaderEffectSource {
        id: stampSource
        visible: false
        sourceItem: stampBoard
        smooth: false
        textureSize: Qt.size(preview.gridW, preview.gridH)
    }

    Item {
        id: canvas
        anchors.centerIn: parent
        width: preview.gridW * preview.cellSize
        height: preview.gridH * preview.cellSize
        visible: preview.canDraw

        ShaderEffect {
            anchors.fill: parent
            visible: !preview.living

            property var stateTexture: world
            property var prevStateTexture: world
            property var clockTexture: world
            property vector3d clockTurn: Qt.vector3d(1, 0, 0)
            property color aliveColor: preview.aliveColor
            property color deadColor: preview.deadColor
            property color backgroundColor: preview.groundColor
            property real contrast: preview.safe ? preview.contrast : 1.0
            property real safeMode: preview.safe ? 1.0 : 0.0
            property real safeSaturation: preview.saturation
            property real dyingPower: preview.fading ? 0.5 : 0.0
            property vector2d texSize: Qt.vector2d(preview.gridW, preview.gridH)
            property real cellShapeMode: preview.cellShape === "Go Board" ? 2.0 : (preview.cellShape === "Circle" ? 1.0 : 0.0)
            property real goBoardGrid: preview.cellShape === "Go Board" ? 1.0 : 0.0
            property vector2d tracked: Rules.drawing(preview.rule, preview.fadeTicks)

            fragmentShader: Qt.resolvedUrl("../../shaders/visualize.frag.qsb")
        }

        LivingSurface {
            id: surface
            anchors.fill: parent
            visible: preview.living
            style: preview.look
            stateTexture: world
            gridSize: Qt.vector2d(preview.gridW, preview.gridH)
            colorFromKin: preview.colorFromKin || preview.rule.families
            dye: preview.dye
            pattern: preview.pattern
            smoothMotion: preview.smoothMotion
            stepsPerSecond: preview.stepsPerSecond
            contrast: preview.safe ? preview.contrast : 1.0
            saturation: preview.safe ? preview.saturation : 1.0
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.darker(preview.color, 3.0)
        opacity: preview.dim
        visible: preview.dim > 0
    }

    QQC2.Label {
        anchors.centerIn: parent
        width: parent.width - Kirigami.Units.gridUnit * 2
        visible: !preview.canDraw
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        color: "white"
        style: Text.Outline
        styleColor: "black"
        text: L10n.tr("Konway needs hardware-accelerated graphics (OpenGL or Vulkan), but Plasma is using software rendering on this system.")
    }
}
