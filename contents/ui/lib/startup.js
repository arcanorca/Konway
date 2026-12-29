.pragma library

// Maps the "Seed intensity" setting (0.05..1.0) to the share of cells alive at startup.
// Up to 0.5 it rises gently to 5%; from there it climbs to a completely full grid.
function coverageFromIntensity(intensity) {
    var v = Number(intensity);
    if (!isFinite(v)) {
        return 0.05;
    }
    v = Math.max(0.05, Math.min(1.0, v));
    if (v <= 0.5) {
        return 0.10 * v;
    }
    return 0.05 + 0.95 * Math.pow((v - 0.5) / 0.5, 2.25);
}
