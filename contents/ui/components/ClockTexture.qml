import QtQuick

// The clock as the look shaders read it: one texel per cell, with the two sides of
// lib/clockFace.js in red and green.
Item {
    id: clock

    property int columns: 1
    property int rows: 1
    // Two of { x, y, w, h, face }, or null.
    property var sides: [null, null]
    readonly property alias texture: source

    // The texture is drawn with the frame after this.
    signal painted()

    visible: false

    function repaint() {
        canvas.requestPaint();
    }

    onSidesChanged: canvas.requestPaint()

    Canvas {
        id: canvas
        width: clock.columns
        height: clock.rows
        renderStrategy: Canvas.Cooperative

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            const cells = {};
            clock.sides.forEach((side, index) => {
                for (let i = 0; side && i < side.face.roles.length; ++i) {
                    const x = side.x + i % side.w;
                    const y = side.y + Math.floor(i / side.w);
                    if (x < width && y < height) {
                        cells[y * width + x] = (cells[y * width + x] || 0) + side.face.roles[i] * (index ? 16 : 1);
                    }
                }
            });
            for (const key in cells) {
                ctx.fillStyle = "rgb(" + (cells[key] % 16) * 17 + "," + Math.floor(cells[key] / 16) * 17 + ",0)";
                ctx.fillRect(key % width, Math.floor(key / width), 1, 1);
            }
        }
        onPainted: {
            source.scheduleUpdate();
            clock.painted();
        }
    }

    ShaderEffectSource {
        id: source
        sourceItem: canvas
        hideSource: true
        live: false
        smooth: false
        textureSize: Qt.size(clock.columns, clock.rows)
    }
}
