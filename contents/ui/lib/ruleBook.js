.pragma library

// Ready-made rules shown as cards, in rows of three. The thumbnail is `columns` wide,
// starts from `density` and `seed`, and is run ahead by `warmup`, so that each rule
// shows its typical behaviour at once.
//
// Except for the first two, which live on the new cells Konway adds, every rule here was
// chosen because it goes on by itself: 12000 generations on 192 x 108 cells with connected
// edges and nothing added leave no part of the screen at rest.
var presets = [
    { id: "life", rule: "B3/S23", density: 0.24, warmup: 0, columns: 36, seed: 11 },
    { id: "highlife", rule: "B36/S23", density: 0.24, warmup: 0, columns: 36, seed: 11 },
    { id: "restless", rule: "B3/S023", density: 0.24, warmup: 20, columns: 36, seed: 11 },
    { id: "maze", rule: "B3/S1234/C6/L60", density: 0.12, warmup: 45, columns: 72, seed: 35 },
    { id: "comets", rule: "B2/S/C3", density: 0.12, warmup: 20, columns: 72, seed: 4 },
    { id: "waves", rule: "B2345/S0356/C8", density: 0.12, warmup: 30, columns: 72, seed: 25 },
    { id: "mazes", rule: "B3/S1234/C6/L60/F3", density: 0.12, warmup: 45, columns: 72, seed: 45 },
    { id: "tribes", rule: "B3/S023/F3/T1", density: 0.24, warmup: 20, columns: 72, seed: 41 },
    { id: "horns", rule: "B35678/S012345678/C4/F3/E2/K10", density: 0.30, warmup: 60, columns: 72, seed: 28 }
];

// Id of the ready-made rule with this normalized code, or "".
function presetFor(rule) {
    for (let i = 0; i < presets.length; ++i) {
        if (presets[i].rule === rule) {
            return presets[i].id;
        }
    }
    return "";
}
