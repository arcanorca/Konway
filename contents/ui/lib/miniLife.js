.pragma library

// Small CPU version of the world: thumbnails and the "what does this rule do" check in the
// settings window, and whether a rule carries gliders. No QML types, so node can test it.
// A world is { w, h, cells, age, family } with one byte per cell; edges always connect.
// `age` counts the steps since a cell was born, joined its family or died. It and `family`
// only matter to rules that say so, see rules.js.

function createWorld(w, h) {
    const world = { w: w, h: h, cells: new Uint8Array(w * h), age: new Uint8Array(w * h), family: new Uint8Array(w * h) };
    world.age.fill(255);
    return world;
}

// Gives every spot a family, in patches a few cells wide.
function settleFamilies(world, seed) {
    const random = randomSource(seed + 5);
    const patch = 7;
    const columns = Math.ceil(world.w / patch);
    const homes = Array.from({ length: columns * Math.ceil(world.h / patch) }, () => Math.floor(random() * 3));
    for (let i = 0; i < world.family.length; ++i) {
        world.family[i] = homes[Math.floor(Math.floor(i / world.w) / patch) * columns + Math.floor((i % world.w) / patch)];
    }
}

// Repeatable random numbers, so that a thumbnail looks the same every time.
function randomSource(seed) {
    let state = (Math.floor(seed) % 2147483646) + 1;
    return function () {
        state = (state * 48271) % 2147483647;
        return state / 2147483647;
    };
}

function sprinkle(world, density, seed) {
    const random = randomSource(seed);
    for (let i = 0; i < world.cells.length; ++i) {
        world.cells[i] = random() < density ? 1 : 0;
        world.age[i] = world.cells[i] ? 0 : 255;
    }
    settleFamilies(world, seed);
}

function stamp(world, points, left, top) {
    for (let i = 0; i < points.length; ++i) {
        const x = (((points[i].x + left) % world.w) + world.w) % world.w;
        const y = (((points[i].y + top) % world.h) + world.h) % world.h;
        world.cells[y * world.w + x] = 1;
        world.age[y * world.w + x] = 0;
    }
}

function stampCentered(world, points) {
    let right = 0;
    let bottom = 0;
    for (let i = 0; i < points.length; ++i) {
        right = Math.max(right, points[i].x + 1);
        bottom = Math.max(bottom, points[i].y + 1);
    }
    stamp(world, points, Math.floor((world.w - right) / 2), Math.floor((world.h - bottom) / 2));
}

// From nearly empty on the left to crowded on the right. Some rules only take hold
// where cells are sparse, others only where they are dense.
function sprinkleGradient(world, seed) {
    const random = randomSource(seed);
    for (let y = 0; y < world.h; ++y) {
        for (let x = 0; x < world.w; ++x) {
            const i = y * world.w + x;
            world.cells[i] = random() < 0.05 + 0.55 * x / world.w ? 1 : 0;
            world.age[i] = world.cells[i] ? 0 : 255;
        }
    }
    settleFamilies(world, seed);
}

// The family of a new cell with this many neighbors of each, as in life_step.frag.
function familyOfNewborn(counts, rule, before) {
    const most = Math.max(counts[0], counts[1], counts[2]);
    const present = counts.filter(count => count > 0).length;
    const claims = !rule.killAt && present === 2 ? counts.map(count => count > 0) : counts.map(count => count === most);
    for (let k = 0; k < 3; ++k) {
        // Of two claims, that of the hunters counts.
        if (claims[k] && !claims[(k + 1) % 3]) {
            return k;
        }
    }
    return before;
}

// Advances one generation. Returns the living cells and how many cells changed.
function step(world, rule) {
    const w = world.w;
    const h = world.h;
    const cells = world.cells;
    const age = world.age;
    const family = world.family;
    const next = new Uint8Array(cells.length);
    const nextFamily = rule.families ? new Uint8Array(family) : family;
    const around = [0, 0, 0, 0, 0, 0, 0, 0];
    const counts = [0, 0, 0];
    let alive = 0;
    let changed = 0;
    for (let y = 0; y < h; ++y) {
        const row = y * w;
        const up = (y === 0 ? h - 1 : y - 1) * w;
        const down = (y === h - 1 ? 0 : y + 1) * w;
        for (let x = 0; x < w; ++x) {
            const left = x === 0 ? w - 1 : x - 1;
            const right = x === w - 1 ? 0 : x + 1;
            const n = cells[up + left] + cells[up + x] + cells[up + right]
                + cells[row + left] + cells[row + right]
                + cells[down + left] + cells[down + x] + cells[down + right];
            const i = row + x;
            const now = cells[i];
            let then = ((now ? rule.survive : rule.born) >> n) & 1;
            if (rule.tracked) {
                if (now ? rule.span > 0 && age[i] >= rule.span : age[i] < rule.rest) {
                    then = 0;
                }
                if (rule.families && (now || then)) {
                    around[0] = up + left;
                    around[1] = up + x;
                    around[2] = up + right;
                    around[3] = row + left;
                    around[4] = row + right;
                    around[5] = down + left;
                    around[6] = down + x;
                    around[7] = down + right;
                    counts.fill(0);
                    let hunters = 0;
                    const hunter = (family[i] + 1) % 3;
                    for (let k = 0; k < 8; ++k) {
                        const other = around[k];
                        if (cells[other]) {
                            counts[family[other]] += 1;
                            hunters += family[other] === hunter && age[other] >= rule.grown ? 1 : 0;
                        }
                    }
                    if (!now) {
                        nextFamily[i] = familyOfNewborn(counts, rule, family[i]);
                    } else if (rule.killAt && hunters >= rule.killAt) {
                        then = 0;
                    } else if (rule.takeAt && hunters >= rule.takeAt) {
                        then = 1;
                        nextFamily[i] = hunter;
                    }
                }
            }
            next[i] = then;
            alive += then;
            changed += then !== now ? 1 : 0;
        }
    }
    if (rule.tracked) {
        for (let i = 0; i < next.length; ++i) {
            const same = next[i] === cells[i] && (!next[i] || nextFamily[i] === family[i]);
            age[i] = same ? Math.min(255, age[i] + 1) : 0;
        }
    }
    world.cells = next;
    world.family = nextFamily;
    return { alive: alive, changed: changed };
}

// Plays a random world and says what became of it:
// "empty", "flicker", "full", "still", "calm" or "busy".
function judgeRule(rule) {
    const world = createWorld(48, 32);
    const total = world.cells.length;
    sprinkleGradient(world, 7);
    const settle = 120;
    const watch = 12;
    let alive = 0;
    let changed = 0;
    for (let i = 0; i < settle + watch; ++i) {
        const result = step(world, rule);
        if (i >= settle) {
            alive += result.alive;
            changed += result.changed;
        }
    }
    alive /= total * watch;
    changed /= total * watch;
    if (alive < 0.002) {
        return "empty";
    }
    if (changed > 0.25) {
        return "flicker";
    }
    // Few changes in each step can still remake the world: look again after 60 steps, where
    // almost everything that only blinks is back at the same point.
    const cells = world.cells;
    const family = world.family;
    for (let i = 0; i < 60; ++i) {
        step(world, rule);
    }
    const moved = cells.filter((cell, i) => cell !== world.cells[i] || (cell && family[i] !== world.family[i])).length / total;
    if (moved > 0.1) {
        return "busy";
    }
    if (alive > 0.9) {
        return "full";
    }
    if (changed < 0.004) {
        return "still";
    }
    return changed < 0.03 ? "calm" : "busy";
}

// Whether Life's glider travels under this rule: after four generations it has to be the same
// five cells, one step further along the diagonal.
function carriesGlider(rule) {
    const glider = [{ x: 1, y: 0 }, { x: 2, y: 1 }, { x: 0, y: 2 }, { x: 1, y: 2 }, { x: 2, y: 2 }];
    const world = createWorld(12, 12);
    const expected = createWorld(12, 12);
    stamp(world, glider, 4, 4);
    stamp(expected, glider, 5, 5);
    for (let i = 0; i < 4; ++i) {
        step(world, rule);
    }
    return world.cells.every((cell, i) => cell === expected.cells[i]);
}
