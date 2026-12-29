import QtQuick
import QtQuick.Window
import "../lib/mainConstants.js" as Glyphs

// The clock on a little monitor, in proportion to the real screen.
ScreenPicture {
    id: picture

    property var time: ({ text: "21:05", suffix: "" })
    property real clockScale: 1.0
    property int cellSize: 10
    property color inkColor: "#50C878"

    // Distance between glyph dots, dot size and letter gap, in cells, for each size.
    readonly property var profile: ({
        "0.35": [1, 1, 1], "0.55": [1, 1, 1], "0.75": [2, 1.5, 2], "1": [2, 2, 1],
        "1.35": [3, 2.2, 2], "1.75": [4, 3.2, 2], "2": [4, 4, 3]
    })[String(clockScale)] || [2, 2, 1]
    readonly property var digits: clockScale < 0.5 ? Glyphs.miniClockGlyphs : Glyphs.clockGlyphs
    readonly property real cell: cellSize * screenWidth / Math.max(1, Screen.width)

    onTimeChanged: canvas.requestPaint()
    onProfileChanged: canvas.requestPaint()
    onCellChanged: canvas.requestPaint()
    onInkColorChanged: canvas.requestPaint()

    Canvas {
        id: canvas
        anchors.fill: parent
        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.fillStyle = picture.inkColor;

            const parts = [];
            let total = 0;
            const add = (glyph, pitch, dot, gap) => {
                if (!glyph) {
                    return;
                }
                parts.push({ glyph: glyph, x: total, pitch: pitch, dot: dot });
                total += (glyph[0].length - 1) * pitch + dot + gap;
            };
            const p = picture.profile;
            for (const ch of picture.time.text) {
                add(picture.digits[ch], p[0], p[1], ch === ":" ? p[0] + p[2] : p[2]);
            }
            for (const ch of picture.time.suffix) {
                add(Glyphs.ampmGlyphs[ch], Math.ceil(p[0] / 2), Math.ceil(p[1] / 2), Math.ceil(p[0] / 2));
            }

            const cell = Math.min(picture.cell, width / (total + 4));
            const tall = (picture.digits["0"].length - 1) * p[0] + p[1];
            const left = (width - total * cell) / 2;
            const bottom = (height + tall * cell) / 2;
            for (const part of parts) {
                for (let y = 0; y < part.glyph.length; ++y) {
                    for (let x = 0; x < part.glyph[y].length; ++x) {
                        if (part.glyph[y][x] === "1") {
                            const top = bottom - ((part.glyph.length - 1 - y) * part.pitch + part.dot) * cell;
                            ctx.fillRect(left + (part.x + x * part.pitch) * cell, top, part.dot * cell, part.dot * cell);
                        }
                    }
                }
            }
        }
    }
}
