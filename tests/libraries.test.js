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

const rules = load("contents/ui/lib/rules.js", ["parseRule", "LIFE"]);
const startup = load("contents/ui/lib/startup.js", ["coverageFromIntensity"]);
const coverage = load("contents/ui/lib/coverage.js", ["coveredFraction"]);
const activity = load("contents/ui/lib/activityMap.js", ["createState", "ingest", "decide"]);
const presets = load("contents/ui/lib/presets.js", ["defaults", "practicalPresets", "practicalPresetOrder"]);
const patterns = load("contents/patterns/patternData.js", ["patternIndex", "patternCellsById"]);

test("rules: common forms mean the same", () => {
    for (const text of ["B3/S23", "b3/s32", " B3 / S23 ", "23/3"]) {
        assert.deepStrictEqual(rules.parseRule(text), { valid: true, born: 8, survive: 12, normalized: "B3/S23" }, text);
    }
    assert.strictEqual(rules.parseRule("B2/S").survive, 0);
    assert.strictEqual(rules.parseRule("B3/S012345678").survive, 511);
});

test("rules: invalid text falls back to Life and says so", () => {
    for (const text of ["", "/", "B3", "B9/S23", "hello", null, undefined]) {
        const rule = rules.parseRule(text);
        assert.strictEqual(rule.valid, false, String(text));
        assert.strictEqual(rule.normalized, rules.LIFE);
        assert.deepStrictEqual([rule.born, rule.survive], [8, 12]);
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

test("package metadata is publishable", () => {
    const meta = JSON.parse(read("metadata.json"));
    assert.strictEqual(meta.KPlugin.License, "GPL-3.0-or-later");
    assert.ok(!meta.KPlugin.Website.includes("invalid"));
    assert.ok(read("LICENSE").includes("GNU GENERAL PUBLIC LICENSE"));
});

process.exitCode = failed ? 1 : 0;
console.log(failed ? failed + " failed" : "all passed");
