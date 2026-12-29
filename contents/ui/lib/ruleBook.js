.pragma library

// Ready-made rules shown as cards. `density` seeds the thumbnail so that each rule
// shows its typical behaviour.
var presets = [
    { id: "life", rule: "B3/S23", density: 0.24 },
    { id: "highlife", rule: "B36/S23", density: 0.24 },
    { id: "daynight", rule: "B3678/S34678", density: 0.48 },
    { id: "maze", rule: "B3/S12345", density: 0.06 },
    { id: "lace", rule: "B3/S012345678", density: 0.06 },
    { id: "seeds", rule: "B2/S", density: 0.02 }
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
