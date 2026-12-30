import QtQuick
import org.kde.kirigami as Kirigami
import "../lib/miniLife.js" as MiniLife
import "../lib/rules.js" as Rules

// Small running world for cards and lists. Starts from `points` (centered) when given,
// otherwise from random cells, and starts over when it dies out or after `lifetime`.
Rectangle {
    id: thumb

    property int columns: 32
    property var rule: Rules.parseRule(Rules.LIFE)
    property var points: null
    property real density: 0.24
    property int seed: 11
    property real stepsPerSecond: 4
    property int lifetime: 120
    // Steps to run ahead of the first picture.
    property int warmup: 0
    property bool running: true
    property color aliveColor: "#50C878"
    // Colors of rival families, for rules that have them.
    property var familyColors: []

    property var world: null
    property int generation: 0
    readonly property int rows: Math.max(1, Math.min(columns, Math.round(columns * height / Math.max(1, width))))

    color: "#1A1A1A"
    radius: 5
    clip: true

    function restart() {
        // While a page is laid out, cards are a few pixels wide for a moment. A world that narrow
        // would be hundreds of rows tall, and running it ahead stopped the desktop for seconds.
        if (width < 32 || height < 8) {
            return;
        }
        world = MiniLife.createWorld(columns, rows);
        if (points) {
            MiniLife.stampCentered(world, points);
        } else {
            MiniLife.sprinkle(world, density, seed);
        }
        for (let i = 0; i < warmup; ++i) {
            MiniLife.step(world, rule);
        }
        generation = 0;
        canvas.requestPaint();
    }

    // Several of these change together while a page is laid out. One new world is enough.
    onRowsChanged: Qt.callLater(restart)
    onColumnsChanged: Qt.callLater(restart)
    onRuleChanged: Qt.callLater(restart)
    onPointsChanged: Qt.callLater(restart)
    onAliveColorChanged: canvas.requestPaint()
    onFamilyColorsChanged: canvas.requestPaint()
    Component.onCompleted: Qt.callLater(restart)

    Timer {
        interval: 1000 / Math.max(0.5, thumb.stepsPerSecond)
        repeat: true
        running: thumb.running && thumb.visible && thumb.world !== null
        onTriggered: {
            const result = MiniLife.step(thumb.world, thumb.rule);
            thumb.generation += 1;
            if (result.alive === 0 || thumb.generation >= thumb.lifetime) {
                thumb.restart();
            } else {
                canvas.requestPaint();
            }
        }
    }

    Canvas {
        id: canvas
        anchors.fill: parent
        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            const world = thumb.world;
            if (!world) {
                return;
            }
            const cell = Math.max(width / world.w, height / world.h);
            const size = Math.max(1, cell * 0.86);
            const trail = thumb.rule.rest > 0 ? thumb.rule.rest + 4 : 0;
            const rivals = thumb.rule.families && thumb.familyColors.length === 3;
            for (let k = 0; k < (rivals ? 3 : 1); ++k) {
                ctx.fillStyle = rivals ? thumb.familyColors[k] : thumb.aliveColor;
                for (let i = 0; i < world.cells.length; ++i) {
                    // Where a spot has to rest after a death, the cell leaves a trail.
                    const light = world.cells[i] ? 1 : (world.age[i] < trail ? 0.5 * (1 - world.age[i] / trail) : 0);
                    if (light > 0 && (!rivals || world.family[i] === k)) {
                        ctx.globalAlpha = light;
                        ctx.fillRect(i % world.w * cell, Math.floor(i / world.w) * cell, size, size);
                    }
                }
            }
        }
    }
}
