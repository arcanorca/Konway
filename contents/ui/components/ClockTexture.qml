import QtQuick
import "../lib/clockFace.js" as ClockFace

// The clock as the look shaders read it: one texel per cell of the clock, with its
// role from lib/clockFace.js in red.
Item {
    id: clock

    // One of ClockFace.placed() or onTheWay(), or null.
    property var shown: null
    // While the clock changes: an area that holds every step, so that the texture keeps its size.
    property var room: null
    readonly property alias texture: source
    // What the texture shows: its place in the world in cells of the clock, and how many
    // living cells one of those covers. Changes together with the texture.
    property vector4d area: Qt.vector4d(0, 0, 1, 1)
    property real pitch: 1

    readonly property var space: ClockFace.around(shown, room) || { x: 0, y: 0, w: 1, h: 1, pitch: 1 }

    visible: false

    onShownChanged: canvas.requestPaint()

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
            const side = clock.shown;
            for (let y = 0; side && y < side.h; ++y) {
                for (let x = 0, end = 0; x < side.w; x = end) {
                    const role = side.face.roles[y * side.w + x];
                    for (end = x + 1; end < side.w && side.face.roles[y * side.w + end] === role;) {
                        ++end;
                    }
                    ctx.fillStyle = "rgb(" + role * 17 + ",0,0)";
                    ctx.fillRect((side.x - space.x + x) * block, (side.y - space.y + y) * block, (end - x) * block, block);
                }
            }
            drawn = space;
        }
        onPainted: {
            source.scheduleUpdate();
            if (drawn) {
                clock.area = Qt.vector4d(drawn.x, drawn.y, drawn.w, drawn.h);
                clock.pitch = drawn.pitch;
            }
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
