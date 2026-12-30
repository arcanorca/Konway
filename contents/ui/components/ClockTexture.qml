import QtQuick
import "../lib/clockFace.js" as ClockFace

// The clock as the look shaders read it: one texel per cell of the clock, with the two sides
// of lib/clockFace.js in red and green.
Item {
    id: clock

    // Two of ClockFace.placed(), or null. Both have the same pitch.
    property var sides: [null, null]
    readonly property alias texture: source
    // What the texture shows: its place in the world in cells of the clock, and how many
    // living cells one of those covers. Changes together with the texture.
    property vector4d area: Qt.vector4d(0, 0, 1, 1)
    property real pitch: 1

    readonly property var space: ClockFace.around(sides[0], sides[1]) || { x: 0, y: 0, w: 1, h: 1, pitch: 1 }

    // The texture is drawn with the frame after this.
    signal painted()

    visible: false

    onSidesChanged: canvas.requestPaint()

    Canvas {
        id: canvas

        // On a screen scaled by 125% or 150%, a unit of the canvas is not a whole number of
        // pixels, so cells one unit wide run into each other. Of these larger blocks the
        // texture only reads the middle.
        readonly property int block: 4
        property var drawn: null

        width: clock.space.w * block
        height: clock.space.h * block
        renderStrategy: Canvas.Cooperative

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            const space = clock.space;
            ctx.clearRect(0, 0, width, height);
            const cells = {};
            clock.sides.forEach((side, index) => {
                for (let i = 0; side && i < side.face.roles.length; ++i) {
                    const x = side.x - space.x + i % side.w;
                    const y = side.y - space.y + Math.floor(i / side.w);
                    cells[y * space.w + x] = (cells[y * space.w + x] || 0) + side.face.roles[i] * (index ? 16 : 1);
                }
            });
            for (const key in cells) {
                ctx.fillStyle = "rgb(" + (cells[key] % 16) * 17 + "," + Math.floor(cells[key] / 16) * 17 + ",0)";
                ctx.fillRect(key % space.w * block, Math.floor(key / space.w) * block, block, block);
            }
            drawn = space;
        }
        onPainted: {
            source.scheduleUpdate();
            if (drawn) {
                clock.area = Qt.vector4d(drawn.x, drawn.y, drawn.w, drawn.h);
                clock.pitch = drawn.pitch;
            }
            clock.painted();
        }
    }

    ShaderEffectSource {
        id: source
        sourceItem: canvas
        hideSource: true
        live: false
        smooth: false
        textureSize: Qt.size(clock.space.w, clock.space.h)
    }
}
