.pragma library

var styles = ["Classic", "Flow", "Kilim"];

// Five yarns per dye set; a cell's family decides which one it gets.
var kilimDyes = ({
    "Madder": { "ground": "#3A1F1C", "yarns": ["#BFB095", "#A98248", "#54687F", "#75795A", "#A86A55"] },
    "Indigo": { "ground": "#1B2430", "yarns": ["#C2B79F", "#9A5145", "#B08A4E", "#6F7C63", "#6D8CA0"] },
    "Wool": { "ground": "#C9C1B1", "yarns": ["#5B483C", "#94503F", "#48596E", "#6C7257", "#A97C3F"] }
})

function normalizeStyle(style) {
    return styles.indexOf(style) >= 0 ? style : "Classic";
}

function dyeSet(dye) {
    return kilimDyes[dye] || kilimDyes["Madder"];
}

// Two plain colors for the things QML draws itself: clock, backdrop, evening dim.
function overlayColors(style, dye) {
    if (style === "Kilim") {
        const set = dyeSet(dye);
        return { "ground": set.ground, "ink": set.yarns[0] };
    }
    return { "ground": "#111A24", "ink": "#C3D3EE" };
}
