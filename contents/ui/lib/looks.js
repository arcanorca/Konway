.pragma library

var styles = ["Classic", "Flow", "Kilim"];

// Palettes of Flow and Kilim: the ground and five colors. Kilim uses them as its yarns, Flow
// as lights that follow each other across the screen, without the fourth. The first, third and
// fifth are the most different ones, because rival families wear them.
var palettes = ({
    "Aurora": { "ground": "#111A24", "colors": ["#FDB26E", "#A9D87A", "#5FDDE0", "#FF9DB8", "#D7B3FE"] },
    "Ember": { "ground": "#1C1014", "colors": ["#FFD08A", "#FF9E6B", "#F2727F", "#E05A4F", "#C98BD9"] },
    "Lagoon": { "ground": "#0B1A24", "colors": ["#7FE3C4", "#5CCBE0", "#7C9CF5", "#3E9FB8", "#F0DDA0"] },
    "Meadow": { "ground": "#10190F", "colors": ["#CFE88A", "#8FD98F", "#5FC4B4", "#F2E08C", "#F5B06A"] },
    "Moonlight": { "ground": "#14161E", "colors": ["#E6ECF7", "#B8C7E6", "#7F97C9", "#A9B4CC", "#C4A0E0"] },
    "Madder": { "ground": "#5A1F1B", "colors": ["#E8D9B5", "#E0A23C", "#4A7DB0", "#7BA36A", "#EA8A62"] },
    "Indigo": { "ground": "#17304F", "colors": ["#EDE2C8", "#D9553F", "#E6AC42", "#74AD80", "#74B6DC"] },
    "Wool": { "ground": "#E8DEC8", "colors": ["#5C3B2B", "#BC4230", "#2F5F94", "#5F8F50", "#D4912C"] },
    "Walnut": { "ground": "#4A3222", "colors": ["#EAD9B5", "#C2553A", "#6E9DB8", "#8E9A58", "#E0A54A"] },
    "Saffron": { "ground": "#C48A2E", "colors": ["#FFF1D0", "#3F5A32", "#1F3F5C", "#5A2F4A", "#8E2F22"] },
    "Olive": { "ground": "#4B5030", "colors": ["#F0E4C0", "#9FB56A", "#C4573C", "#7FB0B5", "#E3A93F"] },
    "Turquoise": { "ground": "#1F5A5C", "colors": ["#F2E6CC", "#E58A5A", "#E3B04B", "#8CC7BC", "#C9485B"] },
    "Catppuccin": { "ground": "#1E1E2E", "colors": ["#89B4FA", "#CBA6F7", "#A6E3A1", "#F9E2AF", "#F38BA8"] },
    "Cyberpunk": { "ground": "#090622", "colors": ["#FCEE0A", "#00FF99", "#00FFFF", "#FFCC00", "#FF003C"] },
    "Dracula": { "ground": "#282A36", "colors": ["#FF79C6", "#BD93F9", "#50FA7B", "#FF5555", "#F1FA8C"] },
    "Dreamcast": { "ground": "#1F2440", "colors": ["#E8792A", "#FFB96D", "#61E0FF", "#FF6B6B", "#5AFF91"] },
    "Everforest": { "ground": "#2D353B", "colors": ["#DBBC7F", "#A7C080", "#E67E80", "#83C092", "#7FBBB3"] },
    "Gruvbox": { "ground": "#282828", "colors": ["#FABD2F", "#B8BB26", "#FB4934", "#8EC07C", "#83A598"] },
    "Kanagawa": { "ground": "#1F1F28", "colors": ["#7E9CD8", "#957FB2", "#76946A", "#C0A36E", "#C34043"] },
    "Material Ocean": { "ground": "#0F111A", "colors": ["#82AAFF", "#C792EA", "#C3E88D", "#FFCB6B", "#F07178"] },
    "Night Owl": { "ground": "#011627", "colors": ["#82AAFF", "#C792EA", "#22DA6E", "#FFCB8B", "#EF5350"] },
    "Nord": { "ground": "#2E3440", "colors": ["#88C0D0", "#81A1C1", "#EBCB8B", "#A3BE8C", "#BF616A"] },
    "PlayStation 3": { "ground": "#050B1E", "colors": ["#3D9BFF", "#9FD4FF", "#FF5A5A", "#5BE0A0", "#FFFFFF"] },
    "Rose Pine": { "ground": "#191724", "colors": ["#EBBCBA", "#C4A7E7", "#9CCFD8", "#F6C177", "#EB6F92"] },
    "Solarized Dark": { "ground": "#002B36", "colors": ["#268BD2", "#2AA198", "#859900", "#B58900", "#DC322F"] },
    "Sweet": { "ground": "#181B28", "colors": ["#00D3A7", "#00F7D2", "#71F79F", "#FF5C78", "#FF8A3D"] },
    "Synthwave 84": { "ground": "#262335", "colors": ["#FF7EDB", "#72F1B8", "#36F9F6", "#FE4450", "#FEDA33"] },
    "Tokyo Night": { "ground": "#1A1B26", "colors": ["#7AA2F7", "#BB9AF7", "#9ECE6A", "#E0AF68", "#F7768E"] },
    "Zenburn": { "ground": "#3F3F3F", "colors": ["#8CD0D3", "#C0BED0", "#F0DFAF", "#7F9F7F", "#CC9393"] }
});

// Each look offers what suits it: Flow clear lights on a dark ground, Kilim the muted colors of
// dyed wool on a ground that still shows the woven pattern. Those made for the look come first,
// the others are from the themes of SunReactor.
var flowPalettes = ["Aurora", "Ember", "Lagoon", "Meadow", "Moonlight", "Catppuccin", "Cyberpunk", "Dracula", "Dreamcast", "Material Ocean", "Night Owl", "Nord", "PlayStation 3", "Rose Pine", "Sweet", "Synthwave 84", "Tokyo Night"];
var kilimDyes = ["Madder", "Indigo", "Wool", "Walnut", "Saffron", "Olive", "Turquoise", "Everforest", "Gruvbox", "Kanagawa", "Nord", "Solarized Dark", "Zenburn"];

// Name of the palette that follows the colors of the system, see systemColors().
var SYSTEM = "System";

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

// `dye` is a name or a list of colors, as chosen() returns it. So is `palette` below.
function dyeSet(dye) {
    const list = colorList(dye, 6);
    const set = palettes[dye] || palettes["Madder"];
    return list ? { "ground": list[0], "yarns": list.slice(1) } : { "ground": set.ground, "yarns": set.colors };
}

function lightsOf(ground, colors) {
    return { "ground": ground, "lights": [colors[0], colors[1], colors[2], colors[4]] };
}

// Null for Aurora, because the shaders go through all hues for it.
function flowSet(palette) {
    const own = colorList(palette, 5);
    if (own) {
        return { "ground": own[0], "lights": own.slice(1) };
    }
    const list = colorList(palette, 6);
    if (list) {
        return lightsOf(list[0], list.slice(1));
    }
    const set = palette === "Aurora" ? null : palettes[palette];
    return set ? lightsOf(set.ground, set.colors) : null;
}

// Aurora in a few colors, for pictures and as a start for own colors.
var aurora = lightsOf(palettes["Aurora"].ground, palettes["Aurora"].colors);

// What to draw with: a name, or a list of colors for the user's own and those of the system.
function chosen(name, own, system) {
    return name === CUSTOM ? own : (name === SYSTEM ? system : name);
}

// A palette from the colors of the desktop, as a list: its window color, its accent and four
// colors that go with it. A grey accent gives greys.
function systemColors(window, accent) {
    const dark = lumaOf(window.r, window.g, window.b) < 0.5;
    const grey = accent.hslHue < 0 || accent.hslSaturation < 0.1;
    const tone = (turn, saturation, light, plain) => grey ? Qt.hsla(0, 0, plain, 1)
        : Qt.hsla((accent.hslHue + turn + 1) % 1, saturation, light, 1);
    const strong = Math.max(0.35, accent.hslSaturation);
    const soft = strong * 0.8;
    const own = Math.max(dark ? 0.5 : 0.3, Math.min(dark ? 0.8 : 0.5, accent.hslLightness));
    return joinColors([window].concat(dark
        ? [tone(0, strong, own, 0.62), tone(0.07, soft, 0.72, 0.5), tone(0.4, soft, 0.66, 0.95), tone(0, soft * 0.6, 0.85, 0.75), tone(-0.27, soft, 0.68, 0.38)]
        : [tone(0, strong, own, 0.42), tone(0.07, soft, 0.42, 0.52), tone(0.4, soft, 0.36, 0.1), tone(0, soft * 0.6, 0.26, 0.3), tone(-0.27, soft, 0.4, 0.66)]));
}

function patternFile(pattern) {
    if (pattern === "Plain") {
        return "";
    }
    const known = kilimPatterns.indexOf(pattern) >= 0 ? pattern : "Diamond";
    return "motif-" + known.toLowerCase() + ".png";
}

// The dancers lean away from the middle of the screen, as on the original.
function patternMirrored(pattern) {
    return pattern === "Dancers";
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
