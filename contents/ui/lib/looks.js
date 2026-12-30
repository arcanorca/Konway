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
