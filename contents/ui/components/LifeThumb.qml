import QtQuick
import org.kde.kirigami as Kirigami
import "../lib/miniLife.js" as MiniLife

// Small running world for cards and lists. Starts from `points` (centered) when given,
// otherwise from random cells, and starts over when it dies out or after `lifetime`.
Rectangle {
    id: thumb

    property int columns: 32
    property int bornMask: 8
    property int surviveMask: 12
    property var points: null
    property real density: 0.24
    property int seed: 11
    property real stepsPerSecond: 4
    property int lifetime: 120
    property bool running: true
    property color aliveColor: "#50C878"

    property var world: null
    property int generation: 0
    readonly property int rows: Math.max(1, Math.round(columns * height / Math.max(1, width)))

    color: "#1A1A1A"
    radius: 5
    clip: true

    function restart() {
        if (width < 8 || height < 8) {
            return;
        }
        world = MiniLife.createWorld(columns, rows);
        if (points) {
            MiniLife.stampCentered(world, points);
        } else {
            MiniLife.sprinkle(world, density, seed);
        }
        generation = 0;
        canvas.requestPaint();
    }

    onRowsChanged: restart()
    onColumnsChanged: restart()
    onBornMaskChanged: restart()
    onSurviveMaskChanged: restart()
    onPointsChanged: restart()
    onAliveColorChanged: canvas.requestPaint()
    Component.onCompleted: restart()

    Timer {
        interval: 1000 / Math.max(0.5, thumb.stepsPerSecond)
        repeat: true
        running: thumb.running && thumb.visible && thumb.world !== null
        onTriggered: {
            const result = MiniLife.step(thumb.world, thumb.bornMask, thumb.surviveMask);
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
            ctx.fillStyle = thumb.aliveColor;
            for (let y = 0; y < world.h; ++y) {
                for (let x = 0; x < world.w; ++x) {
                    if (world.cells[y * world.w + x]) {
                        ctx.fillRect(x * cell, y * cell, size, size);
                    }
                }
            }
        }
    }
}
