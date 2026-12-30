.pragma library

var styles = ["Classic", "Flow", "Kilim"];

// Five yarns per dye set; a cell's family decides which one it gets.
var kilimDyes = ({
    "Madder": { "ground": "#5A1F1B", "yarns": ["#E8D9B5", "#E0A23C", "#4A7DB0", "#7BA36A", "#EA8A62"] },
    "Indigo": { "ground": "#17304F", "yarns": ["#EDE2C8", "#D9553F", "#E6AC42", "#74AD80", "#74B6DC"] },
    "Wool": { "ground": "#E8DEC8", "yarns": ["#5C3B2B", "#BC4230", "#2F5F94", "#5F8F50", "#D4912C"] }
})

// The lights of Flow: four colors that follow each other across the screen, and the ground.
// Aurora has none, because the shaders go through all hues for it.
var flowPalettes = ({
    "Aurora": null,
    "Ember": { "ground": "#1C1014", "lights": ["#FFD08A", "#FF9E6B", "#F2727F", "#C98BD9"] },
    "Lagoon": { "ground": "#0B1A24", "lights": ["#7FE3C4", "#5CCBE0", "#7C9CF5", "#F0DDA0"] },
    "Meadow": { "ground": "#10190F", "lights": ["#CFE88A", "#8FD98F", "#5FC4B4", "#F5B06A"] },
    "Moonlight": { "ground": "#14161E", "lights": ["#E6ECF7", "#B8C7E6", "#7F97C9", "#C4A0E0"] }
});
// Aurora in a few colors, for pictures and as a start for own colors.
var aurora = { "ground": "#111A24", "lights": ["#FDB26E", "#A9D87A", "#5FDDE0", "#D7B3FE"] };

// Name of the dye or palette whose colors are the user's own. They are saved as a list,
// ground first: "#RRGGBB,#RRGGBB,...".
var CUSTOM = "Custom";

// "#RRGGBB" for a hex code with three or six digits, with or without the #. Otherwise "".
function hexCode(text) {
    const match = /^\s*#?([0-9a-f]{3}|[0-9a-f]{6})\s*$/i.exec(String(text));
    if (!match) {
        return "";
    }
    const digits = match[1].length === 3 ? match[1].replace(/./g, "$&$&") : match[1];
    return "#" + digits.toUpperCase();
}

// The colors in a saved list, or null when it does not hold exactly `count` of them.
function colorList(text, count) {
    const codes = String(text || "").split(",").map(hexCode);
    return codes.length === count && codes.indexOf("") < 0 ? codes : null;
}

function joinColors(colors) {
    return colors.map(color => hexCode(color)).join(",");
}

// Ground patterns of Kilim, drawn in tools/motifs. "Plain" has none.
var kilimPatterns = ["Diamond", "Comb", "Hook", "Branch", "Hexagon", "Cross", "Dancers", "Star", "Plain"];

function normalizeStyle(style) {
    return styles.indexOf(style) >= 0 ? style : "Classic";
}

// `dye` is a name or a list of own colors, as chosen() returns it. So is `palette` below.
function dyeSet(dye) {
    const own = colorList(dye, 6);
    return own ? { "ground": own[0], "yarns": own.slice(1) } : (kilimDyes[dye] || kilimDyes["Madder"]);
}

// Null for Aurora.
function flowSet(palette) {
    const own = colorList(palette, 5);
    return own ? { "ground": own[0], "lights": own.slice(1) } : (flowPalettes[palette] || null);
}

// What to draw with: the name, or the user's own colors where those are chosen.
function chosen(name, own) {
    return name === CUSTOM ? own : name;
}

function patternFile(pattern) {
    if (pattern === "Plain") {
        return "";
    }
    const known = kilimPatterns.indexOf(pattern) >= 0 ? pattern : "Diamond";
    return "motif-" + known.toLowerCase() + ".png";
}

// Two plain colors for the things QML draws itself: backdrop, evening dim, little pictures.
function overlayColors(style, dye, palette) {
    if (style === "Kilim") {
        const set = dyeSet(dye);
        return { "ground": set.ground, "ink": set.yarns[0] };
    }
    const set = flowSet(palette);
    return set ? { "ground": set.ground, "ink": set.lights[0] } : { "ground": aurora.ground, "ink": "#C3D3EE" };
}

function lumaOf(r, g, b) {
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

// The colors of three rival families: `own` when it lists three, otherwise colors that fit
// the look. In Classic these are the cell color and the two a third of the way around the
// color circle from it, equally light. Greys have no such colors, so they differ in depth.
function familyColors(own, style, dye, palette, alive, dead) {
    const list = colorList(own, 3);
    if (list) {
        return list;
    }
    if (style === "Kilim") {
        const yarns = dyeSet(dye).yarns;
        return [yarns[0], yarns[2], yarns[4]];
    }
    if (style === "Flow") {
        const set = flowSet(palette);
        // Neighbors among the lights are alike, so the second is left out.
        return set ? [set.lights[0], set.lights[2], set.lights[3]] : ["#FDB26E", "#58E1CB", "#D7B3FE"];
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
