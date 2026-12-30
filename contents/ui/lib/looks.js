.pragma library

var styles = ["Classic", "Flow", "Kilim"];

// Palettes of Flow and Kilim: the ground and five colors. Kilim uses them as its yarns, Flow
// as lights that follow each other across the screen, without the fourth. The first, third and
// fifth are the most different ones, because rival families wear them.
// The first eight were made for the two looks; the others come from the themes of SunReactor.
var palettes = ({
    "Aurora": { "ground": "#111A24", "colors": ["#FDB26E", "#A9D87A", "#5FDDE0", "#FF9DB8", "#D7B3FE"] },
    "Ember": { "ground": "#1C1014", "colors": ["#FFD08A", "#FF9E6B", "#F2727F", "#E05A4F", "#C98BD9"] },
    "Lagoon": { "ground": "#0B1A24", "colors": ["#7FE3C4", "#5CCBE0", "#7C9CF5", "#3E9FB8", "#F0DDA0"] },
    "Meadow": { "ground": "#10190F", "colors": ["#CFE88A", "#8FD98F", "#5FC4B4", "#F2E08C", "#F5B06A"] },
    "Moonlight": { "ground": "#14161E", "colors": ["#E6ECF7", "#B8C7E6", "#7F97C9", "#A9B4CC", "#C4A0E0"] },
    "Madder": { "ground": "#5A1F1B", "colors": ["#E8D9B5", "#E0A23C", "#4A7DB0", "#7BA36A", "#EA8A62"] },
    "Indigo": { "ground": "#17304F", "colors": ["#EDE2C8", "#D9553F", "#E6AC42", "#74AD80", "#74B6DC"] },
    "Wool": { "ground": "#E8DEC8", "colors": ["#5C3B2B", "#BC4230", "#2F5F94", "#5F8F50", "#D4912C"] },
    "Adwaita": { "ground": "#222226", "colors": ["#3584E4", "#81D0FF", "#78E9AB", "#FF938C", "#FFC252"] },
    "Ayu Dark": { "ground": "#0F1419", "colors": ["#FFB454", "#F07178", "#36A3D9", "#E6E1CF", "#91B55C"] },
    "Braun": { "ground": "#161616", "colors": ["#FF5500", "#F0B01E", "#248A3D", "#D97706", "#F2F2F0"] },
    "Breeze": { "ground": "#202326", "colors": ["#3DAEE9", "#B47CCC", "#27AE60", "#DA4453", "#F67400"] },
    "Catppuccin": { "ground": "#1E1E2E", "colors": ["#89B4FA", "#CBA6F7", "#A6E3A1", "#F9E2AF", "#F38BA8"] },
    "Classic Macintosh": { "ground": "#121212", "colors": ["#009DDC", "#61BB46", "#963D97", "#E03A3E", "#FDB827"] },
    "Cyberpunk": { "ground": "#090622", "colors": ["#FCEE0A", "#00FF99", "#00FFFF", "#FFCC00", "#FF003C"] },
    "Dracula": { "ground": "#282A36", "colors": ["#FF79C6", "#BD93F9", "#50FA7B", "#FF5555", "#F1FA8C"] },
    "Dreamcast": { "ground": "#1F2440", "colors": ["#E8792A", "#FFB96D", "#61E0FF", "#FF6B6B", "#5AFF91"] },
    "Everforest": { "ground": "#2D353B", "colors": ["#DBBC7F", "#A7C080", "#E67E80", "#83C092", "#7FBBB3"] },
    "Fluent": { "ground": "#202020", "colors": ["#60CDFF", "#99EBFF", "#FCE100", "#6CCB5F", "#FF99A4"] },
    "Grayscale": { "ground": "#141414", "colors": ["#FFFFFF", "#C8C8C8", "#B4B4B4", "#E6E6E6", "#646464"] },
    "Gruvbox": { "ground": "#282828", "colors": ["#FABD2F", "#B8BB26", "#FB4934", "#8EC07C", "#83A598"] },
    "Hacker Green": { "ground": "#000000", "colors": ["#00FF00", "#00C800", "#C8FF00", "#33FF00", "#FF3232"] },
    "Kanagawa": { "ground": "#1F1F28", "colors": ["#7E9CD8", "#957FB2", "#76946A", "#C0A36E", "#C34043"] },
    "macOS": { "ground": "#1E1E1E", "colors": ["#0A84FF", "#BF5AF2", "#30D158", "#FF453A", "#FFD60A"] },
    "Material 3": { "ground": "#141218", "colors": ["#D0BCFF", "#EFB8C8", "#9CD67D", "#E6E0E9", "#F2C04C"] },
    "Material Ocean": { "ground": "#0F111A", "colors": ["#82AAFF", "#C792EA", "#C3E88D", "#FFCB6B", "#F07178"] },
    "Monokai": { "ground": "#272822", "colors": ["#A6E22E", "#FD971F", "#66D9EF", "#F8F8F2", "#F92672"] },
    "Night Owl": { "ground": "#011627", "colors": ["#82AAFF", "#C792EA", "#22DA6E", "#FFCB8B", "#EF5350"] },
    "Nintendo DS": { "ground": "#EEF1F5", "colors": ["#2F6FDB", "#F2B01E", "#F08A24", "#E04545", "#43B05C"] },
    "Nintendo Wii": { "ground": "#F3F6F9", "colors": ["#00A9E0", "#8BD1EC", "#5BC236", "#F7B500", "#E5484D"] },
    "Nord": { "ground": "#2E3440", "colors": ["#88C0D0", "#81A1C1", "#EBCB8B", "#A3BE8C", "#BF616A"] },
    "Nothing": { "ground": "#000000", "colors": ["#D71921", "#E6E6E6", "#B3B3B3", "#FFFFFF", "#F5C400"] },
    "One Dark": { "ground": "#282C34", "colors": ["#61AFEF", "#E5C07B", "#C678DD", "#E06C75", "#98C379"] },
    "Oxygen": { "ground": "#262423", "colors": ["#F79F52", "#E0B23C", "#FFD9BE", "#FF8A80", "#5CC97A"] },
    "Phosphor Blue": { "ground": "#000000", "colors": ["#00FFFF", "#00C8FF", "#C8FF00", "#00FF96", "#FF3232"] },
    "PlayStation 3": { "ground": "#050B1E", "colors": ["#3D9BFF", "#9FD4FF", "#FF5A5A", "#5BE0A0", "#FFFFFF"] },
    "Rose Pine": { "ground": "#191724", "colors": ["#EBBCBA", "#C4A7E7", "#9CCFD8", "#F6C177", "#EB6F92"] },
    "Solarized Dark": { "ground": "#002B36", "colors": ["#268BD2", "#2AA198", "#859900", "#B58900", "#DC322F"] },
    "Sweet": { "ground": "#181B28", "colors": ["#00D3A7", "#00F7D2", "#71F79F", "#FF5C78", "#FF8A3D"] },
    "Synthwave 84": { "ground": "#262335", "colors": ["#FF7EDB", "#72F1B8", "#36F9F6", "#FE4450", "#FEDA33"] },
    "ThinkPad": { "ground": "#121212", "colors": ["#E42022", "#F1C21B", "#4589FF", "#FA4D56", "#42BE65"] },
    "Tokyo Night": { "ground": "#1A1B26", "colors": ["#7AA2F7", "#BB9AF7", "#9ECE6A", "#E0AF68", "#F7768E"] },
    "Windows XP": { "ground": "#ECE9D8", "colors": ["#245EDB", "#E8A317", "#3C9A2C", "#000000", "#CC2200"] },
    "Yaru": { "ground": "#2C2C2C", "colors": ["#E95420", "#FF8A5C", "#3EC455", "#F99B11", "#F7F7F7"] },
    "Zenburn": { "ground": "#3F3F3F", "colors": ["#8CD0D3", "#C0BED0", "#F0DFAF", "#7F9F7F", "#CC9393"] }
});
var flowPalettes = ["Aurora", "Ember", "Lagoon", "Meadow", "Moonlight"];
var kilimDyes = ["Madder", "Indigo", "Wool"];

// All palettes, those made for the look first.
function paletteNames(style) {
    const first = style === "Kilim" ? kilimDyes.concat(flowPalettes) : flowPalettes.concat(kilimDyes);
    return first.concat(Object.keys(palettes).filter(name => first.indexOf(name) < 0));
}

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
