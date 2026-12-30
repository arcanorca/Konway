.pragma library

// The clock as a drawing made of cells: every look then draws these cells the way it draws
// its living ones. Nothing here knows about pixels or colours.

// What a cell of the clock is. Digits count up from DIGIT, so each can have its own family.
var FIELD = 1;      // quiet cell between the digits
var LINE = 2;       // Kilim border: the plain lines
var TOOTH = 3;      // Kilim border: the teeth
var GAP = 4;        // Kilim border: between the teeth
var KNOT = 5;       // Kilim border: the corners
var NEAR = 6;       // touches a digit
var AROUND = 7;     // two cells away from a digit
var DIGIT = 8;
var COLON = 14;
var SUFFIX = 15;

// One entry per size in the settings. Height, width and stroke of a digit, in cells.
var sizes = [
    { scale: 0.35, h: 5, w: 3, t: 1, gap: 1 },
    { scale: 0.55, h: 7, w: 5, t: 1, gap: 1 },
    { scale: 0.75, h: 10, w: 7, t: 2, gap: 2 },
    { scale: 1.00, h: 14, w: 9, t: 2, gap: 2 },
    { scale: 1.35, h: 19, w: 12, t: 3, gap: 3 },
    { scale: 1.75, h: 24, w: 15, t: 4, gap: 3 },
    { scale: 2.00, h: 28, w: 18, t: 4, gap: 4 }
];

// The three smallest sizes are drawn by hand; the others are built from strokes.
var smallDigits = ({
    "5": {
        "0": ["111", "101", "101", "101", "111"],
        "1": ["010", "110", "010", "010", "111"],
        "2": ["111", "001", "111", "100", "111"],
        "3": ["111", "001", "111", "001", "111"],
        "4": ["101", "101", "111", "001", "001"],
        "5": ["111", "100", "111", "001", "111"],
        "6": ["111", "100", "111", "101", "111"],
        "7": ["111", "001", "001", "001", "001"],
        "8": ["111", "101", "111", "101", "111"],
        "9": ["111", "101", "111", "001", "111"]
    },
    "7": {
        "0": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
        "1": ["00100", "01100", "00100", "00100", "00100", "00100", "01110"],
        "2": ["01110", "10001", "00001", "00010", "00100", "01000", "11111"],
        "3": ["11110", "00001", "00001", "01110", "00001", "00001", "11110"],
        "4": ["00010", "00110", "01010", "10010", "11111", "00010", "00010"],
        "5": ["11111", "10000", "11110", "00001", "00001", "10001", "01110"],
        "6": ["00110", "01000", "10000", "11110", "10001", "10001", "01110"],
        "7": ["11111", "00001", "00010", "00100", "01000", "01000", "01000"],
        "8": ["01110", "10001", "10001", "01110", "10001", "10001", "01110"],
        "9": ["01110", "10001", "10001", "01111", "00001", "00010", "11100"]
    },
    "10": {
        "0": ["0111110", "1111111", "1100011", "1100011", "1100011", "1100011", "1100011", "1100011", "1111111", "0111110"],
        "1": ["0011000", "0111000", "1111000", "0011000", "0011000", "0011000", "0011000", "0011000", "1111110", "1111110"],
        "2": ["0111110", "1111111", "1100011", "0000011", "0000111", "0001110", "0011100", "0111000", "1111111", "1111111"],
        "3": ["0111110", "1111111", "1100011", "0000011", "0011110", "0011110", "0000011", "1100011", "1111111", "0111110"],
        "4": ["0000110", "0001110", "0011110", "0110110", "1100110", "1100110", "1111111", "1111111", "0000110", "0000110"],
        "5": ["1111111", "1111111", "1100000", "1111110", "1111111", "0000011", "0000011", "1100011", "1111111", "0111110"],
        "6": ["0111110", "1111111", "1100000", "1100000", "1111110", "1111111", "1100011", "1100011", "1111111", "0111110"],
        "7": ["1111111", "1111111", "0000011", "0000110", "0000110", "0001100", "0001100", "0011000", "0011000", "0011000"],
        "8": ["0111110", "1111111", "1100011", "1100011", "0111110", "0111110", "1100011", "1100011", "1111111", "0111110"],
        "9": ["0111110", "1111111", "1100011", "1100011", "1111111", "0111111", "0000011", "0000011", "1111111", "0111110"]
    }
});

var letters = ({
    "A": ["010", "101", "111", "101", "101"],
    "P": ["111", "101", "111", "100", "100"],
    "M": ["10001", "11011", "10101", "10001", "10001"]
});

function sizeIndex(scale) {
    var value = Number(scale);
    var best = 3;
    for (var i = 0; i < sizes.length; ++i) {
        if (Math.abs(value - sizes[i].scale) < Math.abs(value - sizes[best].scale)) {
            best = i;
        }
    }
    return best;
}

// A box whose corners are cut in single steps, the only slant a loom or a grid can make.
function inBox(x, y, left, top, w, h, cut) {
    var dx = Math.min(x - left, left + w - 1 - x);
    var dy = Math.min(y - top, top + h - 1 - y);
    return dx >= 0 && dy >= 0 && dx + dy >= cut;
}

function inRing(x, y, top, w, h, t) {
    return inBox(x, y, 0, top, w, h, t) && !inBox(x, y, t, top + t, w - 2 * t, h - 2 * t, Math.floor(t / 2));
}

function inDigit(ch, x, y, w, h, t) {
    if (ch === "9") {
        return inDigit("6", w - 1 - x, h - 1 - y, w, h, t);
    }
    // The middle bar sits just above the centre, so the lower half is the larger one.
    var mid = Math.floor((h - t) / 2);
    var upper = inRing(x, y, 0, w, mid + t, t);
    var lower = inRing(x, y, mid, w, h - mid, t);
    // Where an open curve ends.
    var lip = t + Math.floor(t / 2) + 1;
    var stem;
    switch (ch) {
    case "0":
        return inRing(x, y, 0, w, h, t);
    case "1":
        stem = Math.floor((w - t) / 2);
        return (x >= stem && x < stem + t)
            || (x < stem && y >= stem - x && y < stem - x + t && x >= stem - t)
            || (y >= h - t && x >= stem - t && x < stem + 2 * t);
    case "2":
        if (y < mid) {
            return upper && (x >= w / 2 || y < lip);
        }
        if (y >= h - t) {
            return true;
        }
        stem = Math.round((h - t - 1 - y) * (w - t) / Math.max(1, h - t - 1 - mid));
        return x >= stem && x < stem + t;
    case "3":
        return (upper && (x >= w / 2 || y < lip) && !(y >= mid && x < t))
            || (lower && (x >= w / 2 || y >= h - lip) && !(y < mid + t && x < t));
    case "4":
        stem = w - t - Math.max(1, Math.floor(t / 2));
        return (x >= stem && x < stem + t)
            || (y >= h - 2 * t - Math.floor(h / 10) && y < h - t - Math.floor(h / 10))
            || (y < h - t - Math.floor(h / 10) && x < stem
                && Math.abs(x - stem * (1 - y / Math.max(1, h - 2 * t - Math.floor(h / 10)))) < t * 0.75);
    case "5":
        return y < t || (x < t && y < mid + t)
            || (lower && (x >= w / 2 || y >= h - lip || y < mid + t));
    case "6":
        return (inRing(x, y, 0, w, h, t) && (x < w / 2 || y < lip)) || lower;
    case "7":
        stem = Math.round((h - 1 - y) * (w - t - Math.floor(w / 4)) / Math.max(1, h - 1 - t)) + Math.floor(w / 4);
        return y < t || (x >= stem && x < stem + t && x < w);
    default:
        return upper || lower;
    }
}

function digitRows(ch, size) {
    var small = smallDigits[String(size.h)];
    if (small) {
        return small[ch] || small["0"];
    }
    var rows = [];
    for (var y = 0; y < size.h; ++y) {
        var row = "";
        for (var x = 0; x < size.w; ++x) {
            row += inDigit(ch, x, y, size.w, size.h, size.t) ? "1" : "0";
        }
        rows.push(row);
    }
    return rows;
}

function enlarge(rows, times) {
    var out = [];
    for (var y = 0; y < rows.length * times; ++y) {
        var row = "";
        for (var x = 0; x < rows[0].length * times; ++x) {
            row += rows[Math.floor(y / times)][Math.floor(x / times)];
        }
        out.push(row);
    }
    return out;
}

// Two square dots, or two little diamonds once there is room for them.
function colonRows(size) {
    var dot = size.t < 3 ? size.t : size.t + 1 - size.t % 2;
    var reach = (dot - 1) / 2;
    var first = Math.floor(size.h * 0.3 - reach);
    var rows = [];
    for (var y = 0; y < size.h; ++y) {
        var row = "";
        for (var x = 0; x < dot; ++x) {
            var line = y < size.h / 2 ? y - first : size.h - 1 - first - y;
            var inside = line >= 0 && line < dot
                && (size.t < 3 || Math.abs(x - reach) + Math.abs(line - reach) <= reach);
            row += inside ? "1" : "0";
        }
        rows.push(row);
    }
    return rows;
}

function layout(text, suffix, size) {
    var parts = [];
    var x = 0;
    var digits = 0;
    for (var i = 0; i < text.length; ++i) {
        var colon = text[i] === ":";
        var rows = colon ? colonRows(size) : digitRows(text[i], size);
        if (i > 0) {
            x += size.gap;
        }
        parts.push({ x: x, y: 0, rows: rows, role: colon ? COLON : DIGIT + Math.min(5, digits) });
        x += rows[0].length;
        digits += colon ? 0 : 1;
    }
    var times = size.h < 24 ? 1 : 2;
    for (var j = 0; j < (suffix || "").length; ++j) {
        var letter = letters[suffix[j]];
        if (letter) {
            letter = enlarge(letter, times);
            x += j === 0 ? 2 * size.gap : times;
            parts.push({ x: x, y: size.h - letter.length, rows: letter, role: SUFFIX });
            x += letter[0].length;
        }
    }
    return { w: x, h: size.h, parts: parts };
}

// Border of the woven panel: a line, a row of teeth, a line. `teeth` is their height.
function borderRole(x, y, w, h, teeth) {
    var dx = Math.min(x, w - 1 - x);
    var dy = Math.min(y, h - 1 - y);
    var depth = Math.min(dx, dy);
    if (depth >= teeth + 2) {
        return 0;
    }
    if (depth === 0 || depth === teeth + 1) {
        return LINE;
    }
    if (dx <= teeth && dy <= teeth) {
        // Corners: a diamond, or a full block where there is no room for one.
        var c = (teeth + 1) / 2;
        return teeth < 3 || Math.abs(dx - c) + Math.abs(dy - c) <= c - 1 ? KNOT : GAP;
    }
    // Counted from the middle of each side, so both halves mirror each other.
    var along = dy < dx ? Math.abs(x - (w - 1) / 2) : Math.abs(y - (h - 1) / 2);
    var step = along % (2 * teeth);
    return Math.min(step, 2 * teeth - step) <= teeth - depth ? TOOTH : GAP;
}

// The whole clock: a w by h block of roles, one per cell, 0 where the world shows through.
function build(text, suffix, index, woven) {
    var size = sizes[index];
    var face = layout(text, suffix, size);
    var teeth = !woven || size.h < 10 ? 0 : (size.h < 19 ? 2 : 3);
    var border = woven ? (teeth ? teeth + 2 : 1) : 0;
    var margin = border + (size.h < 10 ? 2 : (size.h < 19 ? 3 : 4));
    var w = face.w + 2 * margin;
    var h = face.h + 2 * margin;
    if (teeth) {
        // An odd number of cells has a middle one, where the border starts.
        w += 1 - w % 2;
        h += 1 - h % 2;
    }
    var left = Math.floor((w - face.w) / 2);
    var top = Math.floor((h - face.h) / 2);

    var roles = [];
    for (var i = 0; i < w * h; ++i) {
        roles.push(FIELD);
    }
    var ink = [];
    face.parts.forEach(function (part) {
        part.rows.forEach(function (row, py) {
            for (var px = 0; px < row.length; ++px) {
                if (row[px] === "1") {
                    ink.push({ x: left + part.x + px, y: top + part.y + py, role: part.role });
                }
            }
        });
    });
    [2, 1].forEach(function (reach) {
        ink.forEach(function (cell) {
            for (var dy = -reach; dy <= reach; ++dy) {
                for (var dx = -reach; dx <= reach; ++dx) {
                    if (Math.abs(dx) + Math.abs(dy) <= reach + 1) {
                        roles[(cell.y + dy) * w + cell.x + dx] = reach > 1 ? AROUND : NEAR;
                    }
                }
            }
        });
    });
    ink.forEach(function (cell) {
        roles[cell.y * w + cell.x] = cell.role;
    });
    if (border) {
        for (var y = 0; y < h; ++y) {
            for (var x = 0; x < w; ++x) {
                var role = teeth ? borderRole(x, y, w, h, teeth)
                    : (Math.min(x, y, w - 1 - x, h - 1 - y) === 0 ? ((x + y) % 2 ? TOOTH : LINE) : 0);
                if (role) {
                    roles[y * w + x] = role;
                }
            }
        }
    }
    return { w: w, h: h, roles: roles };
}

// The clock in the chosen size, or in the largest one that leaves the world some room.
// Null when not even the smallest fits.
function faceFor(text, suffix, scale, woven, gridW, gridH) {
    if (!text) {
        return null;
    }
    for (var i = sizeIndex(scale); i >= 0; --i) {
        var face = build(text, suffix, i, woven);
        if (face.w + 2 < gridW && face.h + 2 < gridH) {
            return face;
        }
    }
    return null;
}

// Where a face goes: the middle of the world.
function placed(face, gridW, gridH) {
    return face ? {
        x: Math.floor((gridW - face.w) / 2), y: Math.floor((gridH - face.h) / 2),
        w: face.w, h: face.h, face: face
    } : null;
}
