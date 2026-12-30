.pragma library

var styles = ["Classic", "Flow", "Kilim"];

// Five yarns per dye set; a cell's family decides which one it gets.
var kilimDyes = ({
    "Madder": { "ground": "#5A1F1B", "yarns": ["#E8D9B5", "#E0A23C", "#4A7DB0", "#7BA36A", "#EA8A62"] },
    "Indigo": { "ground": "#17304F", "yarns": ["#EDE2C8", "#D9553F", "#E6AC42", "#74AD80", "#74B6DC"] },
    "Wool": { "ground": "#E8DEC8", "yarns": ["#5C3B2B", "#BC4230", "#2F5F94", "#5F8F50", "#D4912C"] }
})

// Ground patterns of Kilim, drawn in tools/motifs. "Plain" has none.
var kilimPatterns = ["Diamond", "Comb", "Hook", "Branch", "Hexagon", "Cross", "Dancers", "Star", "Plain"];

function normalizeStyle(style) {
    return styles.indexOf(style) >= 0 ? style : "Classic";
}

function dyeSet(dye) {
    return kilimDyes[dye] || kilimDyes["Madder"];
}

function patternFile(pattern) {
    if (pattern === "Plain") {
        return "";
    }
    const known = kilimPatterns.indexOf(pattern) >= 0 ? pattern : "Diamond";
    return "motif-" + known.toLowerCase() + ".png";
}

// Two plain colors for the things QML draws itself: backdrop, evening dim, little pictures.
function overlayColors(style, dye) {
    if (style === "Kilim") {
        const set = dyeSet(dye);
        return { "ground": set.ground, "ink": set.yarns[0] };
    }
    return { "ground": "#111A24", "ink": "#C3D3EE" };
}

function lumaOf(r, g, b) {
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

// The colors of three rival families, for pictures drawn by QML. The shaders have their own:
// familyColor() in visualize.frag, kinColor() in flow.frag and yarnColor() in kilim.frag.
function familyColors(style, dye, alive, dead) {
    if (style === "Kilim") {
        const yarns = dyeSet(dye).yarns;
        return [yarns[0], yarns[2], yarns[4]];
    }
    if (style === "Flow") {
        return ["#FDB26E", "#58E1CB", "#D7B3FE"];
    }
    const luma = lumaOf(alive.r, alive.g, alive.b);
    const chroma = Math.max(Math.abs(alive.r - luma), Math.abs(alive.g - luma), Math.abs(alive.b - luma));
    const t = Math.max(0, Math.min(1, (chroma - 0.02) / 0.18));
    const vivid = t * t * (3 - 2 * t);
    return [[alive.r, alive.g, alive.b], [alive.b, alive.r, alive.g], [alive.g, alive.b, alive.r]].map((turned, k) => {
        const turnedLuma = Math.max(lumaOf(turned[0], turned[1], turned[2]), 0.001);
        const even = turned.map(v => turnedLuma > luma ? v * luma / turnedLuma
            : v + (1 - v) * (luma - turnedLuma) / Math.max(1 - turnedLuma, 0.001));
        const deep = [[alive.r, dead.r], [alive.g, dead.g], [alive.b, dead.b]].map(pair => pair[0] + (pair[1] - pair[0]) * k * 0.3);
        const mixed = even.map((v, i) => deep[i] + (v - deep[i]) * vivid);
        return Qt.rgba(mixed[0], mixed[1], mixed[2], 1);
    });
}
