#!/usr/bin/env node
// Checks the plain JavaScript libraries, the settings defaults and the pattern data.
//   node tests/libraries.test.js

const assert = require("assert");
const fs = require("fs");
const path = require("path");

const root = path.join(__dirname, "..");
const read = (file) => fs.readFileSync(path.join(root, file), "utf8");
function load(file, names) {
    return new Function(read(file).replace(".pragma library", "") + "\nreturn {" + names.join(",") + "};")();
}

let failed = 0;
function test(name, body) {
    try {
        body();
        console.log("ok   " + name);
    } catch (error) {
        failed += 1;
        console.log("FAIL " + name + "\n     " + error.message.split("\n").join("\n     "));
    }
}

const rules = load("contents/ui/lib/rules.js", ["parseRule", "changed", "LIFE"]);
const startup = load("contents/ui/lib/startup.js", ["coverageFromIntensity"]);
const coverage = load("contents/ui/lib/coverage.js", ["coveredFraction"]);
const activity = load("contents/ui/lib/activityMap.js", ["createState", "ingest", "decide"]);
const miniLife = load("contents/ui/lib/miniLife.js", ["createWorld", "sprinkle", "stamp", "step", "judgeRule", "carriesGlider"]);
const ruleBook = load("contents/ui/lib/ruleBook.js", ["presets", "presetFor"]);
const presets = load("contents/ui/lib/presets.js", ["defaults", "practicalPresets", "practicalPresetOrder"]);
const languages = load("contents/ui/lib/languages.js", ["list", "rightToLeft", "codeFor", "systemLanguage"]);
const clock = load("contents/ui/lib/clockFace.js", ["sizes", "digitRows", "build", "faceFor", "choices", "covered", "around", "placed", "walk", "onTheWay", "LINE", "TOOTH", "GAP", "KNOT"]);
const looks = load("contents/ui/lib/looks.js", ["hexCode", "colorList", "joinColors", "dyeSet", "flowSet", "chosen", "familyColors", "palettes", "flowPalettes", "kilimDyes"]);
const patterns = load("contents/patterns/patternData.js", ["patternIndex", "patternCellsById"]);

test("rules: common forms mean the same", () => {
    for (const text of ["B3/S23", "b3/s32", " B3 / S23 ", "23/3"]) {
        assert.deepStrictEqual(rules.parseRule(text), {
            valid: true, born: 8, survive: 12, rest: 0, span: 0, families: false, killAt: 0, takeAt: 0, grown: 1,
            tracked: false, normalized: "B3/S23"
        }, text);
    }
    assert.strictEqual(rules.parseRule("B2/S").survive, 0);
    assert.strictEqual(rules.parseRule("B3/S012345678").survive, 511);
});

test("rules: resting spots, old age and families", () => {
    const horns = rules.parseRule("b35678 / s012345678 / k10 / f3 / e2 / c4");
    assert.strictEqual(horns.normalized, "B35678/S012345678/C4/F3/E2/K10");
    assert.deepStrictEqual([horns.rest, horns.span, horns.families, horns.killAt, horns.takeAt, horns.grown, horns.tracked], [2, 0, true, 2, 0, 10, true]);
    for (const text of ["B2/S/C3", "B2/S/3", "/2/3"]) {
        assert.strictEqual(rules.parseRule(text).normalized, "B2/S/C3", text);
    }
    assert.strictEqual(rules.parseRule("B3/S23/C2/L0").valid, false);
    assert.strictEqual(rules.parseRule("B3/S23/C2").normalized, "B3/S23");
    assert.strictEqual(rules.changed(horns, { families: false }), "B35678/S012345678/C4");
    assert.strictEqual(rules.changed(horns, { born: 8, rest: 0, span: 40 }), "B3/S012345678/L40/F3/E2/K10");
});

test("rules: invalid text falls back to Life and says so", () => {
    for (const text of ["", "/", "B3", "B9/S23", "B3/S23/", "B3/S23/X2", "B3/S23/C2/C3", "B3/S23/F2", "B3/S23/E2", "B3/S23/F3/K2", "B3/S23/F3/E2/T1", "B3/S23/L999", "hello", null, undefined]) {
        const rule = rules.parseRule(text);
        assert.strictEqual(rule.valid, false, String(text));
        assert.strictEqual(rule.normalized, rules.LIFE);
        assert.deepStrictEqual([rule.born, rule.survive], [8, 12]);
    }
});

test("looks: own colors are read, tidied and never half used", () => {
    for (const text of ["#ff8800", "FF8800", " #f80 ", "f80"]) {
        assert.strictEqual(looks.hexCode(text), "#FF8800", text);
    }
    for (const text of ["", "#", "#ff88", "#gg8800", "red", "#ff880000", null, undefined]) {
        assert.strictEqual(looks.hexCode(text), "", String(text));
    }
    const six = "#000001,#000002,#000003,#000004,#000005,#000006";
    assert.strictEqual(looks.joinColors(looks.colorList(six, 6)), six);
    assert.strictEqual(looks.colorList(six, 5), null);
    assert.strictEqual(looks.colorList("#000001,red,#000003", 3), null);
    assert.deepStrictEqual(looks.dyeSet(looks.chosen("Custom", six)), { ground: "#000001", yarns: six.split(",").slice(1) });
    assert.strictEqual(looks.dyeSet(looks.chosen("Indigo", six)).yarns, looks.palettes.Indigo.colors);
    assert.strictEqual(looks.dyeSet(looks.chosen("System", "", six)).ground, "#000001");
    assert.deepStrictEqual(looks.flowSet(looks.chosen("System", "", six)).lights, ["#000002", "#000003", "#000004", "#000006"]);
    assert.strictEqual(looks.dyeSet(looks.chosen("Custom", "broken")).yarns, looks.palettes.Madder.colors);
    assert.deepStrictEqual(looks.flowSet("#000001,#000002,#000003,#000004,#000005"), { ground: "#000001", lights: ["#000002", "#000003", "#000004", "#000005"] });
    for (const palette of ["Aurora", "", "no such palette"]) {
        assert.strictEqual(looks.flowSet(palette), null);
    }
    for (const style of ["Classic", "Flow", "Kilim"]) {
        assert.deepStrictEqual(looks.familyColors("#000001,#000002,#000003", style, "Madder", "Aurora", null, null), ["#000001", "#000002", "#000003"]);
    }
    // Rival families must be easy to tell apart in every ready-made palette.
    const names = Object.keys(looks.palettes);
    assert.deepStrictEqual([...new Set([...looks.flowPalettes, ...looks.kilimDyes])].sort(), names.slice().sort());
    for (const palette of names) {
        const { ground, colors } = looks.palettes[palette];
        assert.deepStrictEqual(looks.colorList([ground, ...colors].join(","), 6), [ground, ...colors], palette);
        const channels = looks.familyColors("", "Flow", "Madder", palette, null, null).map((code) => [1, 3, 5].map((i) => parseInt(code.slice(i, i + 2), 16)));
        for (const [a, b] of [[0, 1], [1, 2], [2, 0]]) {
            assert.ok(Math.hypot(...channels[a].map((v, i) => v - channels[b][i])) > 60, palette + ": families " + a + " and " + b);
        }
    }
});

test("startup coverage rises from 0.5% to 100%", () => {
    assert.ok(Math.abs(startup.coverageFromIntensity(0.05) - 0.005) < 1e-9);
    assert.ok(Math.abs(startup.coverageFromIntensity(0.5) - 0.05) < 1e-9);
    assert.strictEqual(startup.coverageFromIntensity(1), 1);
    assert.strictEqual(startup.coverageFromIntensity("x"), 0.05);
    for (let v = 0.1; v <= 1; v += 0.05) {
        assert.ok(startup.coverageFromIntensity(v) > startup.coverageFromIntensity(v - 0.05));
    }
});

test("thumbnail world follows the rule cell by cell", () => {
    for (const code of ["B3/S23", "B36/S23", "B3678/S34678", "B2/S", "B3/S012345678"]) {
        const rule = rules.parseRule(code);
        const { born, survive } = rule;
        const world = miniLife.createWorld(19, 13);
        miniLife.sprinkle(world, 0.35, 5);
        for (let generation = 0; generation < 20; ++generation) {
            const before = world.cells;
            const expected = Array.from(before, (now, i) => {
                let n = 0;
                for (const dy of [-1, 0, 1]) {
                    for (const dx of [-1, 0, 1]) {
                        const x = (i % 19 + dx + 19) % 19;
                        const y = (Math.floor(i / 19) + dy + 13) % 13;
                        n += (dx || dy) ? before[y * 19 + x] : 0;
                    }
                }
                return ((now ? survive : born) >> n) & 1;
            });
            const result = miniLife.step(world, rule);
            assert.deepStrictEqual(Array.from(world.cells), expected, code);
            assert.strictEqual(result.alive, expected.reduce((a, b) => a + b, 0));
            assert.strictEqual(result.changed, expected.filter((cell, i) => cell !== before[i]).length);
        }
    }
});

test("rules: every card is a valid rule and behaves as its text says", () => {
    // Comets thin out in a world as small as this one.
    const expected = { life: "busy", highlife: "busy", restless: "busy", maze: "busy", comets: "calm", waves: "busy", mazes: "busy", tribes: "busy", horns: "busy" };
    for (const preset of ruleBook.presets) {
        const rule = rules.parseRule(preset.rule);
        assert.strictEqual(rule.normalized, preset.rule);
        assert.strictEqual(ruleBook.presetFor(rule.normalized), preset.id);
        assert.strictEqual(miniLife.judgeRule(rule), expected[preset.id], preset.id);
    }
    assert.strictEqual(ruleBook.presetFor("B1/S1"), "");
    const verdict = (code) => miniLife.judgeRule(rules.parseRule(code));
    assert.strictEqual(verdict("B/S"), "empty");
    assert.strictEqual(verdict("B0/S"), "flicker");
    for (const code of ["B3/S12345", "B3/S012345678", "B3678/S34678"]) {
        assert.strictEqual(verdict(code), "still", code);
    }
});

test("rules: the cards that promise it never come to rest", () => {
    for (const preset of ruleBook.presets.slice(2)) {
        const rule = rules.parseRule(preset.rule);
        const world = miniLife.createWorld(128, 72);
        miniLife.sprinkle(world, 0.12, 3);
        for (let i = 0; i < 1500; ++i) {
            miniLife.step(world, rule);
        }
        // Tiles of 8 x 8 cells in which nothing happens for 60 steps.
        const busy = new Set();
        for (let i = 0; i < 60; ++i) {
            const { cells, family } = world;
            miniLife.step(world, rule);
            world.cells.forEach((cell, k) => {
                if (cell !== cells[k] || (cell && family[k] !== world.family[k])) {
                    busy.add(Math.floor(k / 128 / 8) * 16 + Math.floor(k % 128 / 8));
                }
            });
        }
        assert.ok(busy.size > 144 * 0.75, preset.id + ": only " + busy.size + " of 144 tiles move");
        if (rule.families) {
            const share = [0, 0, 0];
            world.cells.forEach((cell, k) => { share[world.family[k]] += cell; });
            assert.ok(Math.min(...share) > 0.05 * (share[0] + share[1] + share[2]), preset.id + ": " + share);
        }
    }
});

test("settings window knows every setting", () => {
    const window = read("contents/ui/config.qml");
    const saved = Array.from(read("contents/config/main.xml").matchAll(/<entry name="(\w+)"/g), (m) => m[1]);
    const declared = Array.from(window.matchAll(/property \w+ cfg_(\w+)/g), (m) => m[1]);
    const unused = ["stepsPerFrame"];
    assert.deepStrictEqual(saved.filter((key) => !declared.includes(key)), unused);
    assert.deepStrictEqual(declared.filter((key) => !saved.includes(key)), []);
    // "Reset" has to reach everything except the profile name and the one-off requests.
    const reset = Array.from(window.matchAll(/keys: \[([^\]]*)\]/g), (m) => JSON.parse("[" + m[1] + "]")).flat();
    assert.deepStrictEqual(saved.filter((key) => !reset.includes(key)).sort(), ["preset", "previewSeedRequest", "previewSize", ...unused].sort());
});

// The catalogs are QML; their texts are plain JSON between the parentheses.
function readCatalog(code) {
    const source = read("contents/ui/l10n/" + code.replace("@", "_") + ".qml");
    return {
        texts: JSON.parse(source.slice(source.indexOf("texts: (") + 8, source.lastIndexOf(")"))),
        plural: new Function("n", source.match(/function plural\(n\) \{(.*)\}/)[1])
    };
}

test("every language covers every text, with its numbers", () => {
    const quoted = '("(?:[^"\\\\]|\\\\.)*")';
    const used = new Map();
    for (const folder of ["contents/ui", "contents/ui/components"]) {
        for (const file of fs.readdirSync(path.join(root, folder)).filter((name) => name.endsWith(".qml"))) {
            const source = read(path.join(folder, file));
            assert.ok(!/\bi18n[dcp]*\([^)]/.test(source), file + " uses KDE's i18n()");
            for (const [, kind, first, second] of source.matchAll(new RegExp("L10n\\.tr(c?|p|In)\\((?:root\\.cfgString\\([^)]*\\), )?" + quoted + "(?:, " + quoted + ")?", "g"))) {
                const text = JSON.parse(first);
                used.set(kind === "c" ? text + "\u0004" + JSON.parse(second) : text, kind === "p");
            }
        }
    }
    assert.ok(used.size > 240, String(used.size));

    const numbers = (text) => (text.split("\u0004").pop().match(/%[1-9]/g) || []).sort().join();
    const codes = languages.list.map((entry) => entry.code).filter((code) => code !== "en");
    assert.deepStrictEqual(fs.readdirSync(path.join(root, "contents/ui/l10n")).sort(), codes.map((code) => code.replace("@", "_") + ".qml").sort());
    for (const code of codes) {
        const catalog = readCatalog(code);
        assert.strictEqual(Object.keys(catalog.texts).length, used.size, code);
        for (const [key, counted] of used) {
            const text = catalog.texts[key];
            assert.ok(text && text.length > 0, code + ": " + key);
            for (const form of counted ? text : [text]) {
                assert.strictEqual(numbers(form), numbers(key), code + ": " + key);
            }
            for (let n = 0; counted && n < 130; ++n) {
                assert.ok(text[catalog.plural(n)], code + ": form for " + n);
            }
        }
    }
});

test("Konway follows the system language", () => {
    const cases = [
        ["tr-TR", "tr"], ["de-AT", "de"], ["pt-Latn-BR", "pt_BR"], ["pt-PT", "pt"], ["pt-AO", "pt"], ["en-GB", "en_GB"], ["en-US", "en"],
        ["zh-Hant-TW", "zh_TW"], ["zh-HK", "zh_TW"], ["zh-CN", "zh_CN"], ["zh", "zh_CN"], ["ca-valencia", "ca@valencia"], ["ca-ES", "ca"],
        ["sr-latin", "sr@latin"], ["sr-Latn-RS", "sr@latin"], ["sr-Cyrl-RS", "sr"], ["sr-ijekavian", "sr@ijekavian"],
        ["sr-ijekavianlatin", "sr@ijekavianlatin"], ["tok-Latn-001", "tok"], ["ar-Arab-EG", "ar"], ["no", "nb"], ["C", ""], ["xx-YY", ""]
    ];
    for (const [tag, code] of cases) {
        assert.strictEqual(languages.codeFor(tag), code, tag);
    }
    assert.strictEqual(languages.systemLanguage(["cy-GB", "fr-FR", "en-US"]), "fr");
    assert.strictEqual(languages.systemLanguage(["C"]), "en");
    assert.strictEqual(new Set(languages.list.map((entry) => entry.code)).size, languages.list.length);
});

test("the description for translators is the one in metadata.json", () => {
    const plugin = JSON.parse(read("metadata.json")).KPlugin;
    assert.ok(read("po/metadata.js").includes(JSON.stringify(plugin.Description)));
    assert.ok(plugin["Description[tr]"]);
});

test("window coverage matches a pixel count", () => {
    const screen = { x: 100, y: 50, width: 60, height: 40 };
    let seed = 7;
    const rnd = (n) => { seed = (seed * 1103515245 + 12345) % 2147483648; return Math.floor(seed / 2147483648 * n); };
    for (let round = 0; round < 200; ++round) {
        const windows = [];
        for (let i = rnd(6); i > 0; --i) {
            windows.push({ x: 80 + rnd(90), y: 30 + rnd(70), width: rnd(50), height: rnd(40) });
        }
        let hit = 0;
        for (let y = screen.y; y < screen.y + screen.height; ++y) {
            for (let x = screen.x; x < screen.x + screen.width; ++x) {
                hit += windows.some((w) => x >= w.x && x < w.x + w.width && y >= w.y && y < w.y + w.height) ? 1 : 0;
            }
        }
        assert.ok(Math.abs(coverage.coveredFraction(windows, screen) - hit / 2400) < 1e-9, JSON.stringify(windows));
    }
    assert.strictEqual(coverage.coveredFraction([screen], { x: 0, y: 0, width: 0, height: 0 }), 0);
});

test("clock: ten different digits in every size, each filling its box", () => {
    for (const size of clock.sizes) {
        const drawn = [..."0123456789"].map((ch) => clock.digitRows(ch, size));
        assert.strictEqual(new Set(drawn.map(String)).size, 10, "size " + size.scale);
        for (const rows of drawn) {
            assert.strictEqual(rows.length, size.h);
            assert.ok(rows.every((row) => row.length === size.w));
            assert.ok(rows[0].includes("1") && rows[size.h - 1].includes("1"));
        }
    }
});

test("clock: the woven border is unbroken and mirrored", () => {
    const border = [clock.LINE, clock.TOOTH, clock.GAP, clock.KNOT];
    for (let index = 0; index < clock.sizes.length; ++index) {
        for (const time of [["9:41", ""], ["10:08", "PM"]]) {
            const { w, h, roles } = clock.build(time[0], time[1], index, true);
            assert.strictEqual(roles.length, w * h);
            for (let i = 0; i < roles.length; ++i) {
                const x = i % w;
                const y = Math.floor(i / w);
                const edge = x === 0 || y === 0 || x === w - 1 || y === h - 1;
                assert.ok(!edge || border.includes(roles[i]));
                if (border.includes(roles[i]) && index > 1) {
                    assert.strictEqual(roles[y * w + w - 1 - x], roles[i]);
                    assert.strictEqual(roles[(h - 1 - y) * w + x], roles[i]);
                }
            }
        }
    }
});

test("clock: takes a smaller size where the chosen one does not fit", () => {
    const large = clock.faceFor("12:34", "", 2, true, 192, 108);
    const small = clock.faceFor("12:34", "", 2, true, 64, 36);
    assert.ok(small.w < large.w && small.w < 64 && small.h < 36);
    // Finer cells than usual before no clock at all.
    assert.strictEqual(clock.faceFor("12:34", "", 2, true, 20, 12).pitch, 1 / 2);
    assert.strictEqual(clock.faceFor("12:34", "", 2, true, 8, 6), null);
});

test("clock: every size stays about as large whatever the size of the cells", () => {
    for (let cell = 2; cell <= 64; ++cell) {
        let last = 0;
        clock.choices(cell).forEach(({ index, pitch }, wanted) => {
            const height = clock.sizes[index].h * cell * pitch;
            const ratio = height / (clock.sizes[wanted].h * 10);
            assert.ok(ratio > 0.75 && ratio < 1.33, `cell ${cell}, size ${wanted}: ${height} px`);
            assert.ok(height > last * 1.05, `cell ${cell}, size ${wanted} is no larger than the one before`);
            assert.ok(cell * pitch >= 5, `cell ${cell}, size ${wanted}: too fine to read`);
            last = height;
        });
    }
    clock.choices(10).forEach((choice, wanted) => {
        assert.strictEqual(choice.index, wanted);
        assert.strictEqual(choice.pitch, 1);
    });
});

test("clock: the cells of one time walk to the next without jumps", () => {
    const at = (time, suffix, scale, woven) =>
        clock.placed(clock.faceFor(time, suffix, scale, woven, 192, 108, 10), 192, 108);
    const ink = (area) => new Set(area.face.roles.flatMap((role, i) =>
        role >= 8 ? [(area.x + i % area.w) + "," + (area.y + Math.floor(i / area.w))] : []));
    for (const { scale } of clock.sizes) {
        for (const [from, to, suffix] of [["12:34", "12:35", ""], ["9:59", "10:00", ""], ["12:59", "1:00", "PM"], ["23:59", "0:00", ""]]) {
            const [before, after] = [at(from, suffix, scale, true), at(to, suffix, scale, true)];
            const plan = clock.walk(before, after);
            assert.deepStrictEqual(ink(clock.onTheWay(plan, 0)), ink(before));
            assert.deepStrictEqual(ink(clock.onTheWay(plan, 1)), ink(after));
            assert.deepStrictEqual(clock.onTheWay(plan, 1).face.roles, after.face.roles);
            let last = ink(before);
            for (let t = 0.02; t <= 1; t += 0.02) {
                const now = ink(clock.onTheWay(plan, t));
                // Every cell has one near it a moment earlier: none appears out of nothing.
                for (const cell of now) {
                    const [x, y] = cell.split(",").map(Number);
                    const near = [...last].some((other) => {
                        const [ox, oy] = other.split(",").map(Number);
                        return Math.max(Math.abs(x - ox), Math.abs(y - oy)) <= 4;
                    });
                    assert.ok(near, `${from} to ${to}, size ${scale}, ${t}: a cell jumps to ${cell}`);
                }
                last = now;
            }
        }
    }
    assert.strictEqual(clock.walk(null, at("1:00", "", 1, true)), null);
    assert.strictEqual(clock.walk(at("1:00", "", 1, false), at("1:01", "", 1, true)), null);
});

test("clock: strokes of the large digits have no loose ends", () => {
    // A cell with a single neighbor along the grid sticks out of its stroke.
    for (const size of clock.sizes.slice(3)) {
        for (const ch of "0123456789") {
            const rows = clock.digitRows(ch, size);
            const on = (x, y) => (rows[y] || "")[x] === "1" ? 1 : 0;
            rows.forEach((row, y) => [...row].forEach((_, x) => {
                if (on(x, y)) {
                    assert.ok(on(x - 1, y) + on(x + 1, y) + on(x, y - 1) + on(x, y + 1) >= 2, `${ch} at ${x},${y} of size ${size.h}`);
                }
            }));
        }
    }
});

test("clock: the area kept free covers all of it, and little more", () => {
    for (const cell of [2, 7, 10, 24, 40, 64]) {
        const [w, h] = [Math.floor(1920 / cell), Math.floor(1080 / cell)];
        for (const { scale } of clock.sizes) {
            const face = clock.faceFor("12:34", "PM", scale, true, w, h, cell);
            const area = clock.placed(face, w, h);
            const free = clock.covered(area, false);
            assert.ok(free.x >= 0 && free.y >= 0 && free.x + free.w <= w && free.y + free.h <= h);
            assert.ok(free.x <= area.x * area.pitch + 0.01 && free.y <= area.y * area.pitch + 0.01);
            assert.ok(free.w * cell - area.w * area.pitch * cell < 2 * cell + 0.1);
            // Life reaches under a woven border, but never as far as the digits.
            const under = clock.covered(area, true);
            assert.ok(under.x >= area.x * area.pitch - 0.01 && under.y >= area.y * area.pitch - 0.01);
            assert.ok((under.x - area.x * area.pitch) < 1 && (under.y - area.y * area.pitch) < 1);
        }
    }
});

test("adaptive injector respects the allowed categories", () => {
    const kindsFor = (allow) => {
        const state = activity.createState(20, 12);
        const empty = new Float32Array(240);
        for (let i = 0; i < 4; ++i) activity.ingest(state, empty, empty, i);
        const seen = { kinds: new Set(), sizes: new Set() };
        for (let t = 0; t < 400; ++t) {
            const action = activity.decide(state, Object.assign({
                nowSec: 1000 + t * 200, liveliness: 1, chill: false, gridW: 160, gridH: 96,
                wrap: true, lifeRule: true, clock: null
            }, allow), Math.random);
            if (action) {
                seen.kinds.add(action.kind);
                if (action.kind === "drift") seen.sizes.add(action.cells.length);
            }
        }
        return seen;
    };
    const all = kindsFor({ allowGliders: true, allowSpaceships: true, allowGrowth: true });
    assert.deepStrictEqual([...all.sizes].sort(), [5, 9]);
    assert.deepStrictEqual([...kindsFor({ allowGliders: true, allowSpaceships: false, allowGrowth: false }).sizes], [5]);
    assert.deepStrictEqual([...kindsFor({ allowGliders: false, allowSpaceships: true, allowGrowth: false }).sizes], [9]);
    assert.deepStrictEqual([...kindsFor({ allowGliders: false, allowSpaceships: false, allowGrowth: false }).kinds], ["soup"]);
});

test("defaults in presets.js match main.xml", () => {
    const xml = read("contents/config/main.xml");
    const entries = {};
    for (const m of xml.matchAll(/<entry name="(\w+)" type="(\w+)">[\s\S]*?<default>([\s\S]*?)<\/default>/g)) {
        entries[m[1]] = { type: m[2], value: m[3] };
    }
    for (const [key, value] of Object.entries(presets.defaults)) {
        assert.ok(entries[key], key + " is missing from main.xml");
        const type = entries[key].type;
        const stored = type === "Bool" ? entries[key].value === "true"
            : type === "Int" || type === "Double" ? Number(entries[key].value) : entries[key].value;
        assert.strictEqual(stored, value, key);
    }
});

test("every setting main.qml reads exists in main.xml", () => {
    const xml = read("contents/config/main.xml");
    for (const m of read("contents/ui/main.qml").matchAll(/cfg(?:Bool|Int|Real|String|StringOrEmpty|Color)\("(\w+)"/g)) {
        assert.ok(xml.includes('<entry name="' + m[1] + '"'), m[1]);
    }
});

test("profiles leave safety and pause settings alone", () => {
    for (const name of presets.practicalPresetOrder) {
        for (const key of Object.keys(presets.practicalPresets[name])) {
            assert.ok(!/^(photosensitive|safe|pause)/.test(key), name + "." + key);
        }
    }
});

test("pattern data is complete and uses normalized rules", () => {
    const list = patterns.patternIndex.patterns;
    assert.ok(list.length >= 70);
    for (const p of list) {
        const data = patterns.patternCellsById[p.id];
        assert.ok(data && data.cells.length > 0, p.id);
        assert.strictEqual(rules.parseRule(p.rule).normalized, p.rule, p.id);
        for (const c of data.cells) {
            assert.ok(c.x >= 0 && c.y >= 0 && c.x < p.bboxW && c.y < p.bboxH, p.id);
        }
    }
});

// Rounding can leave a mix of colors just below 0. AMD GPUs then draw black, software does not.
test("shaders never take the root of a mix that may be negative", () => {
    const folder = path.join(root, "contents/shaders");
    for (const name of fs.readdirSync(folder).filter(n => /\.(frag|vert)$/.test(n))) {
        assert.ok(!/(sqrt|pow)\(\s*mix\(/.test(read("contents/shaders/" + name)), name);
    }
});

test("package metadata is publishable", () => {
    const meta = JSON.parse(read("metadata.json"));
    assert.strictEqual(meta.KPlugin.License, "GPL-3.0-or-later");
    assert.ok(!meta.KPlugin.Website.includes("invalid"));
    assert.ok(read("LICENSE").includes("GNU GENERAL PUBLIC LICENSE"));
});

process.exitCode = failed ? 1 : 0;
console.log(failed ? failed + " failed" : "all passed");
