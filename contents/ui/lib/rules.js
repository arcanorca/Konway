.pragma library

// Parsing of Life-like rule strings. Kept free of QML types so it can be tested with node.
//
// Accepted: "B3/S23" (any case, spaces allowed, digits in any order) and the older
// survival/birth form "23/3". An invalid rule reports valid: false and falls back to Life.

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

function parseRule(text) {
    var compact = String(text === undefined || text === null ? "" : text).toUpperCase().replace(/\s+/g, "");
    var born = null;
    var survive = null;

    var bs = /^B([0-8]*)\/S([0-8]*)$/.exec(compact);
    var sb = /^([0-8]*)\/([0-8]*)$/.exec(compact);
    if (bs) {
        born = digitsToMask(bs[1]);
        survive = digitsToMask(bs[2]);
    } else if (sb && compact.length > 1) {
        survive = digitsToMask(sb[1]);
        born = digitsToMask(sb[2]);
    }

    if (born === null) {
        return { valid: false, born: 8, survive: 12, normalized: LIFE };
    }
    return {
        valid: true,
        born: born,
        survive: survive,
        normalized: "B" + maskToDigits(born) + "/S" + maskToDigits(survive)
    };
}
