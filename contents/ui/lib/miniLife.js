.pragma library

// Small CPU version of the world: thumbnails and the "what does this rule do" check in the
// settings window, and whether a rule carries gliders. No QML types, so node can test it.
// A world is { w, h, cells } with one byte per cell; edges always connect.

function createWorld(w, h) {
    return { w: w, h: h, cells: new Uint8Array(w * h) };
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
    }
}

function stamp(world, points, left, top) {
    for (let i = 0; i < points.length; ++i) {
        const x = (((points[i].x + left) % world.w) + world.w) % world.w;
        const y = (((points[i].y + top) % world.h) + world.h) % world.h;
        world.cells[y * world.w + x] = 1;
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
            world.cells[y * world.w + x] = random() < 0.05 + 0.55 * x / world.w ? 1 : 0;
        }
    }
}

// Advances one generation. Returns the living cells and how many cells changed.
function step(world, bornMask, surviveMask) {
    const w = world.w;
    const h = world.h;
    const cells = world.cells;
    const next = new Uint8Array(cells.length);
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
            const now = cells[row + x];
            const then = ((now ? surviveMask : bornMask) >> n) & 1;
            next[row + x] = then;
            alive += then;
            changed += then !== now ? 1 : 0;
        }
    }
    world.cells = next;
    return { alive: alive, changed: changed };
}

// Plays a random world and says what became of it:
// "empty", "flicker", "full", "still", "calm" or "busy".
function judgeRule(bornMask, surviveMask) {
    const world = createWorld(48, 32);
    const total = world.cells.length;
    sprinkleGradient(world, 7);
    const settle = 120;
    const watch = 12;
    let alive = 0;
    let changed = 0;
    for (let i = 0; i < settle + watch; ++i) {
        const result = step(world, bornMask, surviveMask);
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
function carriesGlider(bornMask, surviveMask) {
    const glider = [{ x: 1, y: 0 }, { x: 2, y: 1 }, { x: 0, y: 2 }, { x: 1, y: 2 }, { x: 2, y: 2 }];
    const world = createWorld(12, 12);
    const expected = createWorld(12, 12);
    stamp(world, glider, 4, 4);
    stamp(expected, glider, 5, 5);
    for (let i = 0; i < 4; ++i) {
        step(world, bornMask, surviveMask);
    }
    return world.cells.every((cell, i) => cell === expected.cells[i]);
}
