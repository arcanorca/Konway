.pragma library

// Parsing of rule codes. Kept free of QML types so it can be tested with node.
//
// Accepted: "B3/S23" (any case, spaces allowed, digits in any order) and the older
// survival/birth form "23/3". More parts may follow, in any order:
//   C6   states, as in the Generations family of rules: a dead cell leaves its spot empty
//        for C - 2 further steps. "B2/S/C3", "B2/S/3" and "/2/3" are Brian's Brain.
//   L60  no cell lives longer than 60 steps.
//   F3   three families in a circle, each hunted by the next. New cells join the family of
//        most of their neighbors. Where two families meet they join the hunters, unless E
//        is given.
//   E2   a cell dies when it has 2 or more hunters as neighbors.
//   T1   a cell joins the hunters when it has 1 or more of them as neighbors.
//   K10  with E or T: hunters count only after 10 steps in their family. 1 if left out.
// An invalid rule reports valid: false and falls back to Life.

var LIFE = "B3/S23";

function digitsToMask(digits) {
    var mask = 0;
    for (var i = 0; i < digits.length; ++i) {
        mask |= 1 << Number(digits[i]);
    }
    return mask;
}

function maskToDigits(mask) {
    var out = "";
    for (var n = 0; n <= 8; ++n) {
        if (mask & (1 << n)) {
            out += n;
        }
    }
    return out;
}

// The parts after birth and survival, or null when they make no sense.
function parseParts(parts) {
    // The step shader counts the steps of a cell in 8 bits, a few of which mean other things.
    var limits = { C: [2, 100], L: [1, 250], F: [3, 3], E: [1, 8], T: [1, 8], K: [1, 250] };
    var found = {};
    for (var i = 0; i < parts.length; ++i) {
        var match = /^([CLFETK]?)(\d{1,3})$/.exec(parts[i]);
        var letter = match ? match[1] || "C" : "";
        var value = match ? Number(match[2]) : 0;
        if (!match || found[letter] || value < limits[letter][0] || value > limits[letter][1]) {
            return null;
        }
        found[letter] = value;
    }
    var attacks = (found.E ? 1 : 0) + (found.T ? 1 : 0);
    if (attacks > 1 || (attacks && !found.F) || (found.K && !attacks)) {
        return null;
    }
    return found;
}

function format(rule) {
    return "B" + maskToDigits(rule.born) + "/S" + maskToDigits(rule.survive)
        + (rule.rest ? "/C" + (rule.rest + 2) : "")
        + (rule.span ? "/L" + rule.span : "")
        + (rule.families ? "/F3" : "")
        + (rule.families && rule.killAt ? "/E" + rule.killAt : "")
        + (rule.families && rule.takeAt ? "/T" + rule.takeAt : "")
        + (rule.families && (rule.killAt || rule.takeAt) && rule.grown > 1 ? "/K" + rule.grown : "");
}

// A copy of `rule` with some of its fields replaced.
function changed(rule, fields) {
    return format(Object.assign({}, rule, fields));
}

function parseRule(text) {
    var compact = String(text === undefined || text === null ? "" : text).toUpperCase().replace(/\s+/g, "");
    var parts = compact.split("/");
    var born = null;
    var survive = null;

    if (/^B[0-8]*\/S[0-8]*(\/|$)/.test(compact)) {
        born = digitsToMask(parts[0].slice(1));
        survive = digitsToMask(parts[1].slice(1));
    } else if (/^[0-8]*\/[0-8]*(\/|$)/.test(compact) && compact.length > 1) {
        survive = digitsToMask(parts[0]);
        born = digitsToMask(parts[1]);
    }
    var extra = parseParts(parts.slice(2));
    var valid = born !== null && extra !== null;
    if (!valid) {
        born = 8;
        survive = 12;
        extra = {};
    }

    var rule = {
        valid: valid,
        born: born,
        survive: survive,
        rest: (extra.C || 2) - 2,
        span: extra.L || 0,
        families: !!extra.F,
        killAt: extra.E || 0,
        takeAt: extra.T || 0,
        grown: extra.K || 1
    };
    // Whether the rule needs to know the age or the family of a cell.
    rule.tracked = rule.rest > 0 || rule.span > 0 || rule.families;
    rule.normalized = format(rule);
    return rule;
}

// The same for the shaders: life_step.frag ...
function aging(rule) {
    return Qt.vector2d(rule.rest, rule.span);
}

function families(rule) {
    return Qt.vector4d(rule.families ? 1 : 0, rule.killAt, rule.takeAt, rule.grown);
}

// ... and visualize.frag. A spot that has to rest shows it with a trail.
function drawing(rule, fadeTicks) {
    return Qt.vector2d(rule.families ? 1 : 0, rule.tracked ? Math.max(fadeTicks, rule.rest > 0 ? rule.rest + 4 : 0) : 0);
}
