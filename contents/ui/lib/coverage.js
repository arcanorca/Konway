.pragma library

// Share (0..1) of `screen` covered by the union of `windows`. Overlaps count once and
// parts outside the screen are ignored. Rectangles are { x, y, width, height }.
function coveredFraction(windows, screen) {
    if (!screen || !(screen.width > 0) || !(screen.height > 0)) {
        return 0;
    }

    var rects = [];
    for (var i = 0; i < windows.length; ++i) {
        var w = windows[i];
        var x0 = Math.max(w.x, screen.x);
        var y0 = Math.max(w.y, screen.y);
        var x1 = Math.min(w.x + w.width, screen.x + screen.width);
        var y1 = Math.min(w.y + w.height, screen.y + screen.height);
        if (x1 > x0 && y1 > y0) {
            rects.push({ x0: x0, y0: y0, x1: x1, y1: y1 });
        }
    }

    // Sweep over the vertical strips between window edges.
    var edges = [];
    rects.forEach(function (r) { edges.push(r.x0, r.x1); });
    edges.sort(function (a, b) { return a - b; });

    var area = 0;
    for (var e = 0; e + 1 < edges.length; ++e) {
        var left = edges[e];
        var right = edges[e + 1];
        if (right <= left) {
            continue;
        }
        var spans = rects.filter(function (r) { return r.x0 <= left && r.x1 >= right; });
        spans.sort(function (a, b) { return a.y0 - b.y0; });
        var reached = -Infinity;
        for (var s = 0; s < spans.length; ++s) {
            var from = Math.max(spans[s].y0, reached);
            if (spans[s].y1 > from) {
                area += (right - left) * (spans[s].y1 - from);
                reached = spans[s].y1;
            }
        }
    }
    return area / (screen.width * screen.height);
}
