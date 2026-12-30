#!/usr/bin/env python3
"""Runs contents/ui/main.qml outside Plasma and checks what it draws.

Needs PySide6 (6.6 or newer) and a display; Xvfb is enough:

    pip install PySide6
    xvfb-run -s "-screen 0 1280x1024x24" python3 tests/test_wallpaper.py

tests/mock stands in for the Plasma module. Each test starts a fresh process, so tests can
run side by side: name one or more to run only those.
"""

import os
import subprocess
import sys
import time
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CELL = 10
COLS, ROWS = 64, 48
ALIVE, DEAD = (255, 255, 255), (0, 0, 0)

# Plain colours and square cells make every cell readable from a screenshot.
READABLE = {
    "aliveColor": "#ffffff", "deadColor": "#000000", "backgroundColor": "#000000",
    "cellShape": "Square", "dyingFadeEnabled": False, "cellSize": CELL,
    "autoInject": False, "pauseWhenCovered": False, "tps": 20,
}


class Wallpaper:
    def __init__(self, **config):
        from PySide6.QtCore import QUrl
        from PySide6.QtGui import QGuiApplication
        from PySide6.QtQml import QQmlExpression, qmlContext
        from PySide6.QtQuick import QQuickView, QQuickWindow, QSGRendererInterface

        if os.environ.get("QT_QUICK_BACKEND") != "software":
            QQuickWindow.setGraphicsApi(QSGRendererInterface.GraphicsApi.OpenGL)
        self.app = QGuiApplication.instance() or QGuiApplication(sys.argv)
        self.config = {**READABLE, **config}
        self.view = QQuickView()
        self.view.engine().addImportPath(str(ROOT / "tests" / "mock"))
        self.warnings = []
        self.view.engine().warnings.connect(lambda found: self.warnings.extend(w.toString() for w in found))
        self.view.setResizeMode(QQuickView.ResizeMode.SizeRootObjectToView)
        self.view.resize(COLS * CELL, ROWS * CELL)
        self.view.setInitialProperties({"configuration": self.config})
        self.view.setSource(QUrl.fromLocalFile(str(ROOT / "contents/ui/main.qml")))
        assert not self.view.errors(), [e.toString() for e in self.view.errors()]
        self.root = self.view.rootObject()
        self._expression = lambda text: QQmlExpression(qmlContext(self.root), self.root, text)
        self.view.show()

    def js(self, text):
        expression = self._expression(text)
        value = expression.evaluate()
        assert not expression.hasError(), expression.error().toString()
        return value[0] if isinstance(value, tuple) else value

    def set(self, **changes):
        self.config = {**self.config, **changes}
        self.root.setProperty("configuration", self.config)

    def spin(self, seconds):
        end = time.monotonic() + seconds
        while time.monotonic() < end:
            self.app.processEvents()
            time.sleep(0.002)

    def wait(self, condition, timeout=10):
        end = time.monotonic() + timeout
        while not self.js(condition):
            assert time.monotonic() < end, f"timed out waiting for: {condition}"
            self.app.processEvents()
            time.sleep(0.001)

    def image(self):
        return self.view.grabWindow()

    def hold(self):
        """Stops the clockwork between generations, with the last one drawn."""
        self.js("stepTimer.stop()")
        self.wait("!framePending")

    def step(self):
        self.js("runOneStep()")
        self.wait("!framePending")

    def cells(self):
        image = self.image()
        scale = image.width() / (COLS * CELL)
        out = set()
        for y in range(ROWS):
            for x in range(COLS):
                colour = image.pixelColor(int((x + 0.5) * CELL * scale), int((y + 0.5) * CELL * scale))
                if max(colour.red(), colour.green(), colour.blue()) > 128:
                    out.add((x, y))
        return out


def evolve(cells, born=(3,), survive=(2, 3), wrap=True):
    counts = Counter()
    for x, y in cells:
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                nx, ny = x + dx, y + dy
                if wrap:
                    nx, ny = nx % COLS, ny % ROWS
                if (dx or dy) and 0 <= nx < COLS and 0 <= ny < ROWS:
                    counts[nx, ny] += 1
    # A survivor may have no neighbours at all, so look at living cells as well.
    return {c for c in set(counts) | cells if counts[c] in (survive if c in cells else born)}


def check_evolution(born, survive, wrap=True, generations=25, **config):
    world = Wallpaper(wrapEdges=wrap, **config)
    world.wait("simulationInitialized && stampApplied")
    world.hold()
    expected = world.cells()
    assert expected, "the world started empty"
    for generation in range(generations):
        world.step()
        expected = evolve(expected, born, survive, wrap)
        actual = world.cells()
        assert actual == expected, f"generation {generation}: {len(actual ^ expected)} cells differ"
    assert not world.warnings, world.warnings


def families_and_cells(world):
    """Living cells with their family, in a world whose cell colour is FAMILY_RED."""
    image = world.image()
    scale = image.width() / (COLS * CELL)
    out = {}
    for y in range(ROWS):
        for x in range(COLS):
            c = image.pixelColor(int((x + 0.5) * CELL * scale), int((y + 0.5) * CELL * scale))
            channels = [c.red(), c.green(), c.blue()]
            if max(channels) > 100:
                out[x, y] = channels.index(max(channels))
    return out


FAMILY_RED = "#ff8080"


def evolve_tracked(cells, home, age, born, survive, rest=0, span=0, families=False, kill=0, take=0, grown=1):
    """One generation of the rules in lib/rules.js. `cells` maps living cells to families,
    `home` has the last family of every spot, `age` the steps since its last change."""
    after, homes, ages = {}, dict(home), {}
    for x in range(COLS):
        for y in range(ROWS):
            spot = (x, y)
            around = [((x + dx) % COLS, (y + dy) % ROWS) for dx in (-1, 0, 1) for dy in (-1, 0, 1) if dx or dy]
            around = [c for c in around if c in cells]
            family = cells.get(spot, 0)
            if spot in cells:
                lives = len(around) in survive and not (span and age[spot] >= span)
                hunter = (family + 1) % 3
                hunters = sum(cells[c] == hunter and age[c] >= grown for c in around)
                if families and kill and hunters >= kill:
                    lives = False
                elif families and take and hunters >= take:
                    lives, family = True, hunter
            else:
                lives = len(around) in born and age[spot] >= rest
                if families and lives:
                    counts = [sum(cells[c] == k for c in around) for k in range(3)]
                    claims = {k for k in range(3) if counts[k] == max(counts)}
                    if not kill and counts.count(0) == 1:
                        claims = {k for k in range(3) if counts[k]}
                    if len(claims) == 1:
                        family, = claims
                    elif len(claims) == 2:
                        family, = {k for k in claims if (k - 1) % 3 in claims}
                    else:
                        family = home.get(spot)
            if lives:
                after[spot] = family
                homes[spot] = family
            same = lives == (spot in cells) and after.get(spot) == cells.get(spot)
            ages[spot] = age[spot] + 1 if same else 0
    return after, homes, ages


def check_tracked(code, generations, **rule):
    world = Wallpaper(ruleString=code, initialDensity=0.7, aliveColor=FAMILY_RED)
    world.wait("simulationInitialized")
    world.hold()
    # A fresh world, so that the age of every cell is known.
    world.js("resetSimulation('test')")
    world.js("discardStamp()")
    world.wait("!framePending")
    cells = families_and_cells(world)
    assert len(cells) > 100
    if rule.get("families"):
        assert set(cells.values()) == {0, 1, 2}, "a family is missing at the start"
    age = {(x, y): 0 if (x, y) in cells else 255 for x in range(COLS) for y in range(ROWS)}
    home = dict(cells)
    for generation in range(generations):
        world.step()
        cells, home, age = evolve_tracked(cells, home, age, **rule)
        actual = families_and_cells(world)
        # Three equal claims leave a spot to its last family. A picture cannot show which one
        # that is where no cell has lived yet.
        for spot in [c for c in cells if cells[c] is None and c in actual]:
            cells[spot] = home[spot] = actual[spot]
        wrong = [c for c in set(cells) | set(actual) if cells.get(c) != actual.get(c)]
        assert not wrong, f"{code}, generation {generation}: {len(wrong)} cells differ, first {wrong[0]}"
    assert not world.warnings, world.warnings


def test_resting_spots_and_old_age_are_exact():
    check_tracked("B2/S/C3", 25, born=(2,), survive=(), rest=1)
    check_tracked("B3/S1234/C6/L60", 70, born=(3,), survive=(1, 2, 3, 4), rest=4, span=60)


def test_rival_families_are_exact():
    check_tracked("B3/S023/F3/T1", 25, born=(3,), survive=(0, 2, 3), families=True, take=1)
    check_tracked("B35678/S012345678/C4/F3/E2/K10", 40, born=(3, 5, 6, 7, 8), survive=range(9), rest=2,
                  families=True, kill=2, grown=10)
    check_tracked("B3/S1234/C6/L60/F3", 70, born=(3,), survive=(1, 2, 3, 4), rest=4, span=60, families=True)


def test_families_survive_a_change_of_look():
    world = Wallpaper(ruleString="B35678/S012345678/C4/F3/E2/K10", initialDensity=0.7, aliveColor=FAMILY_RED)
    world.wait("generation > 30")
    world.hold()
    before = families_and_cells(world)
    assert set(before.values()) == {0, 1, 2}
    for look in ("Kilim", "Flow", "Classic"):
        world.set(visualStyle=look, smoothMotion=False)
        world.spin(0.3)
    assert families_and_cells(world) == before


def test_a_stamp_brings_its_own_family():
    world = Wallpaper(ruleString="B3/S012345678/F3/E2/K10", initialDensity=0.8, aliveColor=FAMILY_RED, cursorBrushSize=5)
    world.wait("generation > 20")
    world.hold()
    changed = 0
    for x in range(60, 600, 90):
        before = families_and_cells(world)
        world.js(f"paintStroke({x}, 240, {x}, 240)")
        world.wait("stampPainted")
        world.step()
        after = families_and_cells(world)
        changed += any(before.get((x // CELL + dx, 24 + dy), -1) not in (-1, after.get((x // CELL + dx, 24 + dy)))
                       for dx in range(-1, 2) for dy in range(-1, 2))
    assert changed, "painting on a full world changed no family"


def test_life_is_exact():
    check_evolution((3,), (2, 3))


def test_life_without_wrap_is_exact():
    check_evolution((3,), (2, 3), wrap=False)


def test_day_and_night_is_exact():
    check_evolution((3, 6, 7, 8), (3, 4, 6, 7, 8), ruleString="B3678/S34678", initialDensity=0.8)


def test_life_without_death_is_exact():
    check_evolution((3,), tuple(range(9)), ruleString="b3 / s012345678")


def test_life_with_lineage_is_exact():
    # Flow cells are bright in at least one channel; ground and trails are not. Kilim runs
    # on the same generations, but its yarns are too close to its trails to tell by colour.
    for source in ("Place", "Family"):
        check_evolution((3,), (2, 3), smoothMotion=False, visualStyle="Flow", flowColorSource=source)


def test_smooth_motion_comes_to_rest():
    world = Wallpaper(visualStyle="Flow", tps=3)
    world.wait("simulationInitialized && worldSettled")
    world.hold()
    world.step()
    assert world.js("livingSurface.phase") < 1
    world.wait("livingSurface.phase === 1", timeout=2)
    expected = world.cells()
    world.spin(0.3)
    frames = []
    world.view.frameSwapped.connect(lambda: frames.append(1))
    world.spin(0.5)
    assert world.cells() == expected
    assert len(frames) <= 1, f"{len(frames)} frames drawn at rest"


def test_look_changes_while_paused():
    world = Wallpaper(pauseWhenHidden=True)
    world.wait("worldSettled && !renderRunning")
    for look in ("Kilim", "Classic", "Flow", "no such look"):
        generation = int(world.js("generation"))
        world.set(visualStyle=look)
        if look != "Classic" or generation:
            world.wait(f"generation >= {generation + 12} && !renderRunning")
        world.spin(0.4)
        assert world.cells(), look
    # An unknown look falls back to Classic, whose cells are pure white on black here.
    image = world.image()
    colours = {image.pixelColor(x * CELL + 5, y * CELL + 5).name() for x in range(COLS) for y in range(ROWS)}
    assert colours <= {"#000000", "#e6e6e6", "#ffffff"}, colours
    assert not world.warnings, world.warnings


def test_families_keep_different_colours():
    world = Wallpaper(visualStyle="Classic", initialDensity=0.6)
    world.wait("worldSettled")
    world.set(visualStyle="Kilim", smoothMotion=False)
    world.wait("worldSettled")
    world.hold()
    image = world.image()
    colours = [image.pixelColor(x * CELL + 5, y * CELL + 5) for x in range(COLS) for y in range(ROWS)]
    hues = {c.hue() // 40 for c in colours if max(c.red(), c.green(), c.blue()) > 130}
    assert len(hues) >= 3, f"all cells share a yarn: {hues}"


def cell_colours(world):
    from PySide6.QtCore import Qt
    image = world.image().scaled(COLS, ROWS, mode=Qt.TransformationMode.SmoothTransformation)
    return [image.pixelColor(x, y) for x in range(COLS) for y in range(ROWS)]


def cell_middles(world):
    image = world.image()
    scale = image.width() / (COLS * CELL)
    return [image.pixelColor(int((x + 0.5) * CELL * scale), int((y + 0.5) * CELL * scale)) for x in range(COLS) for y in range(ROWS)]


def near(colour, code, tolerance):
    wanted = [int(code[i:i + 2], 16) for i in (1, 3, 5)]
    return all(abs(a - b) <= tolerance for a, b in zip((colour.red(), colour.green(), colour.blue()), wanted))


def test_rival_families_wear_the_chosen_colours_in_every_look():
    own = ["#ff2020", "#20ff20", "#2020ff"]
    world = Wallpaper(ruleString="B35678/S012345678/C4/F3/E2/K10", initialDensity=0.8, smoothMotion=False,
                      familyColors=",".join(own))
    world.wait("generation > 25")
    world.hold()
    for look in ("Classic", "Flow", "Kilim"):
        world.set(visualStyle=look)
        world.spin(0.3)
        middles = cell_middles(world)
        # Classic mixes in a tenth of the ground, and wool has light and shade.
        found = [sum(near(c, code, 90 if look == "Kilim" else 30) for c in middles) for code in own]
        assert min(found) > 60, f"{look}: {found}"
    assert not world.warnings, world.warnings


def test_own_flow_and_kilim_colours_are_drawn():
    flow = ["#300000", "#00ff00", "#00ff00", "#00ff00", "#00ff00"]
    for source in ("Place", "Family"):
        world = Wallpaper(visualStyle="Flow", flowPalette="Custom", flowColors=",".join(flow), smoothMotion=False,
                          flowColorSource=source, initialDensity=0.7)
        world.wait("generation > 5")
        world.hold()
        middles = cell_middles(world)
        lit = [c for c in middles if max(c.red(), c.green(), c.blue()) > 200]
        assert len(lit) > 30 and all(near(c, "#00ff00", 4) for c in lit), source
        assert sum(near(c, "#300000", 12) for c in middles) > 500, source
        world.view.close()
    world = Wallpaper(visualStyle="Kilim", kilimDye="Custom", kilimPattern="Plain", smoothMotion=False, initialDensity=0.7,
                      kilimColors="#004000" + ",#d020d0" * 5)
    world.wait("generation > 5")
    world.hold()
    colours = cell_colours(world)
    assert sum(near(c, "#d020d0", 60) for c in colours) > 30
    assert sum(near(c, "#004000", 30) for c in colours) > 500
    # Broken lists fall back to the first dye instead of drawing black.
    world.set(kilimColors="#004000,oops")
    world.spin(0.3)
    assert sum(near(c, "#5a1f1b", 30) for c in cell_colours(world)) > 500
    assert not world.warnings, world.warnings


def test_system_palette_follows_the_desktop():
    from PySide6.QtGui import QColor, QPalette

    def use(window, accent):
        palette = QPalette(QColor(window))
        palette.setColor(QPalette.ColorRole.Window, QColor(window))
        palette.setColor(QPalette.ColorRole.Highlight, QColor(accent))
        world.app.setPalette(palette)
        world.spin(0.3)
        return world.js("systemColors.list")

    world = Wallpaper(visualStyle="Kilim", kilimDye="System", kilimPattern="Plain", smoothMotion=False)
    world.wait("generation > 5")
    world.hold()
    for window, accent in (("#202326", "#3daee9"), ("#eff0f1", "#e93d58"), ("#202326", "#808080"), ("#eff0f1", "#e8cb2d")):
        codes = use(window, accent).split(",")
        assert codes[0].lower() == window
        channels = [[int(code[i:i + 2], 16) for i in (1, 3, 5)] for code in codes]

        def apart(a, b):
            return sum((p - q) ** 2 for p, q in zip(channels[a], channels[b])) ** 0.5

        # Rival families wear the first, third and fifth color.
        assert min(apart(1, 3), apart(3, 5), apart(5, 1)) > 60, (window, accent, codes)
        assert min(apart(0, k) for k in range(1, 6)) > 60, (window, accent, codes)
        assert sum(near(c, window, 30) for c in cell_colours(world)) > 500, (window, accent)
    assert not world.warnings, world.warnings


def test_kilim_blinkers_stay_on_the_cloth():
    from PySide6.QtCore import Qt

    def shown():
        # Averaged over each cell, because single wool fibres can be much lighter.
        image = world.image().scaled(COLS, ROWS, mode=Qt.TransformationMode.SmoothTransformation)
        out = {}
        for x in range(COLS):
            for y in range(ROWS):
                c = image.pixelColor(x, y)
                out[x, y] = max(c.red(), c.green(), c.blue())
        return out

    # Worlds start at random, and some have no room for a blinker of our own.
    for _ in range(12):
        world = Wallpaper(visualStyle="Kilim", initialDensity=0.05, cursorBrushSize=1)
        world.wait("simulationInitialized && stampApplied && worldSettled")
        world.hold()
        # A cell born in the last generation only shows once its transition is over.
        world.wait("livingSurface.phase === 1")
        seen = shown()
        quiet = [(x, y) for x in range(9, COLS - 9) for y in range(9, ROWS - 9)
                 if all(seen[x + dx, y + dy] < 130 for dx in range(-8, 9) for dy in range(-8, 9))]
        if quiet:
            break
        world.view.close()
    assert quiet, "no quiet place for a blinker"
    x, y = quiet[0]
    world.js(f"paintStroke({(x - 1) * CELL + 5}, {y * CELL + 5}, {(x + 1) * CELL + 5}, {y * CELL + 5})")
    world.wait("stampPainted")
    for _ in range(3):
        world.step()
        world.wait("livingSurface.phase === 1")
    cross = [(x, y), (x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)]
    for _ in range(6):
        world.step()
        for _ in range(4):
            now = shown()
            assert min(now[c] for c in cross) > 130, [now[c] for c in cross]
            world.spin(0.05)


def test_kilim_is_woven_from_the_wool_photograph():
    world = Wallpaper(visualStyle="Kilim", kilimDye="Madder", initialDensity=0.05)
    world.wait("simulationInitialized && stampApplied && worldSettled")
    world.hold()

    def ground():
        image = world.image()
        reds = [image.pixelColor(x, y).red() for x in range(0, COLS * CELL, 3) for y in range(0, ROWS * CELL, 3)
                if max(image.pixelColor(x, y).green(), image.pixelColor(x, y).blue()) < 50]
        mean = sum(reds) / len(reds)
        return mean, (sum((r - mean) ** 2 for r in reds) / len(reds)) ** 0.5

    for again in range(2):
        mean, spread = ground()
        # Without the photograph the ground is flat, or nearly black.
        assert 78 < mean < 102, (again, mean)
        assert spread > 5, (again, spread)
        world.set(visualStyle="Classic")
        world.spin(0.3)
        world.set(visualStyle="Kilim")
        world.wait("livingSurface.phase === 1")
        world.spin(0.5)


def test_kilim_patterns_differ_and_unknown_ones_fall_back():
    from PySide6.QtCore import QSize

    world = Wallpaper(visualStyle="Kilim", initialDensity=0.05)
    world.wait("simulationInitialized && stampApplied && worldSettled")
    world.hold()
    world.wait("livingSurface.phase === 1")
    names = world.js("Looks.kilimPatterns.join()").split(",")
    drawn = {}
    for name in names + ["Gone"]:
        world.set(kilimPattern=name)
        world.spin(0.3)
        image = world.image().scaled(QSize(COLS, ROWS))
        drawn[name] = bytes(image.pixelColor(x, y).red() for y in range(ROWS) for x in range(COLS))
    assert drawn["Gone"] == drawn["Diamond"]
    assert len({drawn[name] for name in names}) == len(names), "two patterns look the same"


def test_kilim_dancers_lean_away_from_the_middle():
    from PySide6.QtCore import QSize, Qt

    # Nothing lives under this rule for long, so only the cloth is left.
    world = Wallpaper(visualStyle="Kilim", kilimPattern="Dancers", ruleString="B8/S8", initialDensity=0.0)
    world.wait("simulationInitialized && stampApplied && worldSettled")
    world.spin(3)
    # The mean of each cell, because single threads of the wool vary a lot.
    image = world.image().scaled(QSize(COLS, ROWS), mode=Qt.SmoothTransformation)

    def hair(center, lean):
        return sum(image.pixelColor(COLS // 2 + center + lean * i, ROWS // 2 + 8).red() for i in (3, 4, 5)) / 3

    for center, lean in ((-14, -1), (14, 1)):
        assert hair(center, lean) > hair(center, -lean) + 10, (center, hair(center, lean), hair(center, -lean))


def test_startup_draws_a_world_at_every_intensity():
    for intensity, low, high in ((0.05, 0.005, 0.12), (0.5, 0.04, 0.20), (0.8, 0.3, 0.9)):
        world = Wallpaper(initialDensity=intensity)
        world.wait("simulationInitialized")
        world.hold()
        share = len(world.cells()) / (COLS * ROWS)
        assert low <= share <= high, (intensity, share)
        world.view.close()


def test_startup_gun_fires():
    world = Wallpaper(initialDensity=0.05)
    gun = "patternById['gosperglidergun']"
    world.wait("simulationInitialized && stampApplied")
    world.js("discardStamp()")
    world.hold()
    ok = world.js(f"placePattern(loadPatternCells({gun}), true, false, 1, 60)")
    assert ok
    world.wait("stampPainted")
    world.step()
    start = world.cells()
    assert len(start) == 36, len(start)
    expected = start
    for _ in range(60):
        world.step()
        expected = evolve(expected)
        assert world.cells() == expected
    assert len(expected) == 46, f"two gliders should have left the gun: {len(expected)}"


def test_paused_world_stays_visible():
    # The test window is never the active application, so this pauses as soon as it may.
    world = Wallpaper(pauseWhenHidden=True)
    world.wait("simulationInitialized && worldSettled")
    world.spin(0.3)
    assert not world.js("renderRunning")
    generation = world.js("generation")
    before = world.cells()
    assert before, "a paused world must not be blank"
    world.spin(1)
    assert world.js("generation") == generation and world.cells() == before
    world.set(pauseWhenHidden=False)
    world.wait(f"generation > {int(generation)} + 3")


def test_settings_apply_while_paused():
    world = Wallpaper(pauseWhenHidden=True)
    world.wait("worldSettled && !renderRunning")
    world.set(cellSize=20)
    world.wait("simGridWidth === 32 && worldSettled && !renderRunning")
    assert world.js("generation") >= 12


def test_coverage_threshold():
    world = Wallpaper(pauseWhenCovered=True, pauseCoverPercent=40)
    world.wait("worldSettled")
    world.js("coveredFraction = 0.05")
    world.spin(0.1)
    assert world.js("renderRunning"), "a small window must not pause the world"
    world.js("coveredFraction = 0.40")
    world.spin(0.1)
    assert not world.js("renderRunning")
    assert world.cells()


def test_nothing_piles_up_while_no_frames_are_drawn():
    for style in ("Adaptive", "Classic"):
        world = Wallpaper(autoInject=True, injectionStyle=style, injectIntervalMs=500, liveliness=1.0)
        world.wait("generation > 5 && stampApplied")
        # What Wayland does while the screen is off or locked: no frame is ever reported.
        world.js("windowEvents.enabled = false")
        world.wait("frameStalled")
        generation = world.js("generation")
        queued = world.js("stampCanvas.pendingCells.length")
        failures = world.js("tileProbeFailureStreak")
        world.spin(4)
        assert world.js("generation") == generation, style
        assert world.js("stampCanvas.pendingCells.length") == queued, style
        assert world.js("tileProbeFailureStreak") <= failures + 1, style
        world.js("windowEvents.enabled = true")
        world.wait(f"!frameStalled && generation > {int(generation)} + 5")
        world.view.close()


def test_locked_screen_pauses_the_world():
    world = Wallpaper()
    world.wait("worldSettled && lockLoader.item !== null")
    world.js("lockLoader.item.dbusActiveChanged(true)")
    world.spin(0.1)
    assert not world.js("renderRunning")
    generation = world.js("generation")
    world.spin(0.5)
    assert world.js("generation") == generation and world.cells()
    world.js("lockLoader.item.dbusActiveChanged(false)")
    world.wait(f"generation > {int(generation)} + 3")


def test_second_click_does_not_repeat_the_first():
    world = Wallpaper(initialDensity=0.05)
    world.wait("simulationInitialized && stampApplied")
    assert world.js("stampGliderAtScreen(150, 150)")
    assert world.js("stampCanvas.pendingCells.length") == 5
    assert world.js("stampGliderAtScreen(350, 150)")
    assert world.js("stampCanvas.pendingCells.length") == 10, "both clicks wait for the same generation"
    world.wait("stampApplied")
    assert world.js("stampGliderAtScreen(450, 250)")
    assert world.js("stampCanvas.pendingCells.length") == 5


def test_quick_drag_leaves_no_gaps():
    world = Wallpaper(cursorBrushSize=1)
    world.wait("simulationInitialized && stampApplied")
    world.js("paintStroke(5, 5, 305, 5)")
    assert world.js("stampCanvas.pendingCells.length") == 31


def test_drag_draws_while_it_is_still_moving():
    world = Wallpaper(cursorBrushSize=1, ruleString="B/S012345678", initialDensity=0)
    world.wait("simulationInitialized && stampApplied && worldSettled")
    world.hold()
    world.js("paintStroke(105, 205, 155, 205)")
    world.wait("stampPainted")
    # The pointer moves on just before the next generation, and again before it is drawn.
    world.js("paintStroke(205, 205, 255, 205)")
    world.js("runOneStep()")
    world.js("paintStroke(305, 205, 355, 205)")
    world.wait("!framePending")
    assert world.cells() >= {(x, 20) for x in range(10, 16)}, "the first cells still wait"
    world.wait("stampPainted")
    world.step()
    assert world.cells() >= {(x + i, 20) for x in (10, 20, 30) for i in range(6)}


class Desktop(Wallpaper):
    """The wallpaper below a desktop, stacked as Plasma does it, and driven by real input.

    `keeps_presses` is Plasma 6.8.3 and newer: the desktop accepts the left press itself.
    """

    def __init__(self, keeps_presses, **config):
        from PySide6.QtCore import QObject, QPoint, QSizeF, QUrl, Qt
        from PySide6.QtQml import QQmlComponent
        from PySide6.QtQuick import QQuickItem

        super().__init__(ruleString="B/S012345678", initialDensity=0, cursorBrushSize=1, **config)
        self.QPoint, self.Qt = QPoint, Qt

        class Layout(QQuickItem):
            presses = 0

            def mousePressEvent(self, event):
                self.presses += 1
                event.setAccepted(keeps_presses)

        content = self.view.contentItem()
        self.root.setZ(-1000)
        self.layout = Layout(content)
        self.layout.setSize(QSizeF(COLS * CELL, ROWS * CELL))
        self.layout.setAcceptedMouseButtons(Qt.MouseButton.LeftButton)
        component = QQmlComponent(self.view.engine())
        # A widget at 400,300, icons at 0,400, and at 0,200 icons as Folder View has them:
        # not a MouseArea, but a type of Plasma's own.
        component.setData(b"""
            import QtQuick
            Item {
                property int widgetClicks: 0
                property int iconClicks: 0
                anchors.fill: parent
                Item {
                    property var applet: ({})
                    x: 400; y: 300; width: 100; height: 100
                    Rectangle { anchors.fill: parent }
                    TapHandler { onTapped: widgetClicks += 1 }
                }
                MouseArea { x: 0; y: 400; width: 100; height: 80; onClicked: iconClicks += 1 }
                Item {
                    property int acceptedButtons: Qt.LeftButton
                    x: 0; y: 200; width: 100; height: 80
                }
                MouseArea { x: 200; y: 400; width: 100; height: 80; acceptedButtons: Qt.RightButton }
            }""", QUrl())
        self.items = component.create()
        assert self.items, component.errorString()
        self.items.setParentItem(self.layout)
        QObject.setParent(self.items, self.layout)
        self.wait("simulationInitialized && stampApplied && worldSettled")
        self.before = self.cells()

    def drag(self, start, *stops, release=True):
        from PySide6.QtTest import QTest
        left, none = self.Qt.MouseButton.LeftButton, self.Qt.KeyboardModifier.NoModifier
        QTest.mousePress(self.view, left, none, self.QPoint(*start))
        for stop in stops:
            self.spin(0.02)
            QTest.mouseMove(self.view, self.QPoint(*stop))
        self.spin(0.02)
        if release:
            QTest.mouseRelease(self.view, left, none, self.QPoint(*(stops or [start])[-1]))
        self.spin(0.05)

    def drawn(self):
        self.wait("stampApplied && !framePending")
        return self.cells() - self.before

    def drew(self, expected):
        """Exactly these cells, apart from those that were alive before."""
        return self.drawn() == expected - self.before


def test_mouse_draws_whether_or_not_the_desktop_keeps_the_press():
    for keeps_presses in (False, True):
        world = Desktop(keeps_presses)
        world.drag((305, 105), (355, 105), (355, 155))
        line = {(x, 10) for x in range(30, 36)} | {(35, y) for y in range(10, 16)}
        assert world.drew(line), (keeps_presses, world.drawn() ^ line)
        world.drag((505, 105))
        assert world.drew(line | {(50, 10)}), (keeps_presses, world.drawn() ^ line)
        assert world.layout.presses == 2, f"the desktop saw {world.layout.presses} presses"
        world.view.close()


def test_widgets_and_icons_keep_their_presses():
    world = Desktop(True)
    world.drag((450, 350))
    world.drag((450, 350), (300, 350), (250, 250))
    world.drag((50, 440))
    world.drag((50, 440), (150, 440), (250, 250))
    world.drag((50, 240), (150, 240), (250, 250))
    assert world.items.property("widgetClicks") == 1 and world.items.property("iconClicks") >= 1
    assert not world.drawn(), world.drawn()
    world.drag((250, 440))
    assert world.drew({(25, 44)}), "an item that only takes right clicks is no obstacle"


def test_drawing_can_be_switched_off():
    world = Desktop(True, cursorDrawEnabled=False)
    world.drag((305, 105), (355, 105))
    assert not world.drawn()


def test_touch_draws_too():
    from PySide6.QtTest import QTest
    world = Desktop(True)
    screen = QTest.createTouchDevice()
    at = lambda x, y: world.QPoint(x, y)
    QTest.touchEvent(world.view, screen).press(0, at(305, 105)).commit()
    for x in (320, 340, 355):
        world.spin(0.02)
        QTest.touchEvent(world.view, screen).move(0, at(x, 105)).commit()
    QTest.touchEvent(world.view, screen).release(0, at(355, 105)).commit()
    world.spin(0.05)
    assert world.drew({(x, 10) for x in range(30, 36)}), world.drawn()


def test_clicks_release_gliders_only_where_they_fly():
    for rule, cells in (("B3/S23", 5), ("B36/S23", 5), ("B3678/S34678", 1),
                        ("B3/S23/F3", 5), ("B2/S/C3", 1), ("B3/S023/F3/T1", 5), ("B3/S23/L60", 5)):
        world = Wallpaper(ruleString=rule, cursorBrushSize=1)
        world.wait("simulationInitialized && stampApplied")
        world.js("stampClickAt(200, 200)")
        assert world.js("stampCanvas.pendingCells.length") == cells, rule
        world.view.close()


CLOCK = {"clockMode": "Hybrid Local Time", "clockScale": 0.55, "initialDensity": 0.3}


def clock_cells(world):
    """What the clock should show in its area now, and where that area is."""
    # Read as text: the engine hands out arrays as wrapped values.
    import json
    area = json.loads(world.js("JSON.stringify(clockOnScreen)"))
    area["ink"] = {(area["x"] + i % area["w"], area["y"] + i // area["w"])
                   for i, role in enumerate(area["face"]["roles"]) if role >= 8}
    return area


def in_clock(world, cells):
    x, y, w, h = (int(world.js("clockRegion" + side)) for side in "XYWH")
    return {c for c in cells if x <= c[0] < x + w and y <= c[1] < y + h}


def test_clock_is_drawn_from_whole_cells():
    # A bright cell of the clock is as wide as any living cell, and nothing else is bright.
    for look in ("Classic", "Flow"):
        world = Wallpaper(visualStyle=look, smoothMotion=False, **CLOCK)
        world.wait("worldSettled && clockTurnProgress === 1 && clockArea")
        world.hold()
        world.spin(0.2)
        ink = clock_cells(world)["ink"]
        assert len(ink) > 40 and in_clock(world, world.cells()) == ink, look
        assert not world.warnings, world.warnings
        world.view.close()


def test_clock_area_is_kept_free():
    world = Wallpaper(**CLOCK)
    world.wait("simulationInitialized && clockRegionValid")
    x, y = int(world.js("clockRegionX")), int(world.js("clockRegionY"))
    assert not world.js(f"filterStampCells([{{x:{x},y:{y}}}]).length")
    assert world.js("filterStampCells([{x:1,y:1}]).length") == 1


def test_clock_changes_to_the_next_time():
    show = "showClockFace(ClockFace.faceFor('{}', '', cfgClockScale, false, simGridWidth, simGridHeight), false)"
    world = Wallpaper(**CLOCK)
    world.wait("worldSettled && clockTurnProgress === 1 && clockArea")
    world.hold()
    world.js("clockTimer.stop()")
    for time_shown in ("23:59", "0:00", "10:47"):
        world.js(show.format(time_shown))
        world.wait("clockTurnProgress > 0.4")
        # What is on screen follows the cells on their way, a frame or two behind.
        world.js("clockTurnAnimation.stop()")
        world.spin(0.2)
        walking = clock_cells(world)["ink"]
        assert in_clock(world, world.cells()) == walking, f"on the way to {time_shown}"
        world.js("clockTurnAnimation.start()")
        world.wait("clockTurnProgress === 1")
        assert walking != clock_cells(world)["ink"], "the change should be gradual"
        world.spin(0.2)
        assert in_clock(world, world.cells()) == clock_cells(world)["ink"], time_shown


def test_clock_keeps_time_while_paused():
    world = Wallpaper(pauseWhenHidden=True, **CLOCK)
    world.wait("worldSettled && !renderRunning && clockArea")
    generation = world.js("generation")
    world.js("[clockLastMinuteToken = -1, clockTimer.interval = 50]")
    world.wait("clockLastMinuteToken !== -1")
    world.spin(0.3)
    assert world.js("generation") == generation and world.js("clockTurnProgress") == 1
    assert in_clock(world, world.cells()) == clock_cells(world)["ink"]
    world.set(clockWhilePaused=False)
    world.spin(0.3)
    assert not in_clock(world, world.cells())


def test_clock_keeps_its_color_among_families():
    # The spots below the digits still belong to families, whose colors must not show.
    world = Wallpaper(ruleString="B3/S1234/C6/L60/F3", dyingFadeEnabled=True,
                      **{**CLOCK, "aliveColor": FAMILY_RED})
    world.wait("worldSettled && clockTurnProgress === 1 && clockArea")
    world.hold()
    world.spin(0.2)
    ink = clock_cells(world)["ink"]
    shown = families_and_cells(world)
    assert {c: 0 for c in ink} == {c: shown[c] for c in in_clock(world, shown)}
    assert set(shown.values()) == {0, 1, 2}, "the world around the clock lost a family"
    assert not world.warnings, world.warnings


def test_clock_is_readable_on_large_and_small_cells():
    # Its cells are then a part of a living cell, or several of them.
    for cell in (4, 24, 40):
        for look in ("Classic", "Flow"):
            world = Wallpaper(visualStyle=look, smoothMotion=False, **{**CLOCK, "cellSize": cell})
            world.wait("worldSettled && clockTurnProgress === 1 && clockArea")
            world.hold()
            world.spin(0.2)
            area = clock_cells(world)
            assert area["pitch"] > 1 if cell < 10 else area["pitch"] < 1
            wide, high = (area["pitch"] * COLS * CELL / world.js("simGridWidth"),
                          area["pitch"] * ROWS * CELL / world.js("simGridHeight"))
            image = world.image()
            scale = image.width() / (COLS * CELL)
            lit = set()
            for y in range(area["y"], area["y"] + area["h"]):
                for x in range(area["x"], area["x"] + area["w"]):
                    c = image.pixelColor(int((x + 0.5) * wide * scale), int((y + 0.5) * high * scale))
                    if max(c.red(), c.green(), c.blue()) > 128:
                        lit.add((x, y))
            assert lit == area["ink"], (look, cell, len(lit ^ area["ink"]))
            assert not world.warnings, world.warnings
            world.view.close()


def test_families_change_over_smoothly():
    # Ram's Horns leaves no spot empty, so every change is one from family to family. In
    # Tribes living cells change over as well.
    from PySide6.QtCore import Qt

    def shown():
        image = world.image().scaled(COLS, ROWS, mode=Qt.TransformationMode.SmoothTransformation)
        colours = [image.pixelColor(x, y) for x in range(COLS) for y in range(ROWS)]
        return [(c.red(), c.green(), c.blue()) for c in colours]

    def differing(a, b):
        return sum(max(abs(p - q) for p, q in zip(*pair)) > 30 for pair in zip(a, b))

    horns, tribes = "B35678/S012345678/C4/F3/E2/K10", "B3/S023/F3/T1"
    own = "#ff2020,#20ff20,#2020ff"
    for look, rule, colours in (("Kilim", horns, ""), ("Flow", horns, ""), ("Kilim", tribes, ""), ("Flow", tribes, ""),
                                ("Kilim", horns, own), ("Flow", tribes, own)):
        world = Wallpaper(visualStyle=look, ruleString=rule, familyColors=colours, initialDensity=0.7)
        world.wait("simulationInitialized")
        world.hold()
        for _ in range(80):
            world.step()
        jumps = changes = 0
        for _ in range(6):
            world.js("livingSurface.phase = 1")
            before = shown()
            world.step()
            world.js("livingSurface.phase = 0")
            start = shown()
            world.js("livingSurface.phase = 1")
            jumps += differing(before, start)
            changes += differing(before, shown())
        assert changes > 50 and jumps < changes * 0.05, f"{look}, {rule}, {colours}: {jumps} of {changes} changes jump"
        assert not world.warnings, world.warnings
        world.view.close()


def test_kilim_weaves_the_clock():
    # The digits get the wool relief of the cells around them instead of one flat colour.
    world = Wallpaper(visualStyle="Kilim", smoothMotion=False, **CLOCK)
    world.wait("worldSettled && clockTurnProgress === 1 && clockArea")
    world.hold()
    world.spin(0.2)
    image = world.image()
    area = clock_cells(world)
    scale = image.width() / (COLS * CELL)
    shades = [image.pixelColor(int((x * CELL + dx) * scale), int((y * CELL + dy) * scale)).lightness()
              for x, y in area["ink"] for dx in (3, 5, 7) for dy in (3, 5, 7)]
    assert len(set(shades)) > 30, f"only {len(set(shades))} shades"
    assert sum(shades) / len(shades) > 150, "the digits should be pale yarn"
    assert not world.warnings, world.warnings


def test_clock_is_readable_among_own_colours():
    from PySide6.QtCore import Qt

    own = {"ruleString": "B3/S023/F3/T1", "familyColors": "#ff2020,#20ff20,#2020ff", "smoothMotion": False}
    dark = "#301010,#401818,#381414,#ff8800,#401818,#301010"
    for look, colours in (("Flow", {"flowPalette": "Custom", "flowColors": "#200808,#ffb0b0,#ffd0a0,#ffb0e0,#ffe0b0"}),
                          ("Kilim", {"kilimDye": "Custom", "kilimColors": dark}),
                          ("Kilim", {"kilimDye": "Custom", "kilimColors": dark, "familyColors": "", "ruleString": "B3/S23"})):
        world = Wallpaper(visualStyle=look, **{**CLOCK, **own, **colours})
        world.wait("worldSettled && clockTurnProgress === 1 && clockArea")
        world.hold()
        world.spin(0.2)
        area = clock_cells(world)
        image = world.image().scaled(COLS, ROWS, mode=Qt.TransformationMode.SmoothTransformation)

        def light(cells):
            colours = [image.pixelColor(x, y) for x, y in cells]
            return sum(0.2126 * c.redF() + 0.7152 * c.greenF() + 0.0722 * c.blueF() for c in colours) / len(colours)

        # The spots right beside the digits, which are the plain field.
        roles, w = area["face"]["roles"], area["w"]
        field = {(area["x"] + i % w, area["y"] + i // w) for i, role in enumerate(roles) if role in (1, 7)}
        assert abs(light(area["ink"]) - light(field)) > 0.2, (look, colours, light(area["ink"]), light(field))
        assert not world.warnings, world.warnings
        world.view.close()


def test_a_paused_world_can_still_start_over():
    world = Wallpaper(pauseWhenHidden=True)
    world.wait("worldSettled && !renderRunning && !framePending")
    # A generation of the old world, just before the reset, must not count as the new one.
    assert world.js("[requestReset('test'), runOneStep(), renderRunning][2]")
    world.wait("!pendingResetRequested && generation < 12")
    world.wait("worldSettled && !renderRunning")


def test_no_categories_means_none():
    world = Wallpaper(enabledCategories="", autoInject=True, injectionStyle="Classic")
    world.wait("simulationInitialized")
    assert world.js("parseEnabledCategories().length") == 0
    assert not world.js("injectRescuePattern()") and not world.js("seedStartupGun()")


def test_classic_only_uses_allowed_categories():
    world = Wallpaper(enabledCategories="still_lifes", autoInject=True, injectionStyle="Classic")
    world.wait("simulationInitialized")
    assert not world.js("injectRescuePattern()")
    for _ in range(50):
        assert world.js("pickPatternCandidate('Mixed').category") == "still_lifes"


def test_activity_map_matches_the_world():
    for style in ("Adaptive", "Classic"):
        world = Wallpaper(autoInject=True, injectionStyle=style, tps=5)
        world.wait("activityState && activityState.probes >= 2")
        assert world.js("tileProbeHealthy") and world.js("activityState.occEma") > 0.05, style
        world.view.close()


def test_saved_requests_are_not_replayed():
    world = Wallpaper(previewSeedRequest="1700000000000", previewPatternId="glider", reseedRequest="old")
    world.wait("generation > 5")
    assert world.js("lastPreviewSeedRequest") == "1700000000000"
    generation = world.js("generation")
    world.spin(0.5)
    assert world.js("generation") > generation, "the world must not restart"
    world.set(reseedRequest="new")
    world.wait("generation < 5")


def test_slow_pace_needs_no_other_setting():
    world = Wallpaper(tps=20, slowPace=True, slowStepSeconds=2.5)
    world.wait("simulationInitialized")
    assert abs(world.js("effectiveTps") - 0.4) < 1e-6
    assert world.js("stepTimer.interval") == 2500
    generation = world.js("generation")
    world.spin(5.2)
    assert 1 <= world.js("generation") - generation <= 3
    world.set(slowPace=False)
    assert world.js("effectiveTps") == 20


def count_timers(world, seconds):
    """How often each timer of the wallpaper fires, by its id."""
    from PySide6.QtCore import QObject
    from PySide6.QtQml import qmlContext
    fired, listening = Counter(), []
    for timer in world.root.findChildren(QObject):
        if timer.metaObject().className() == "QQmlTimer":
            name = qmlContext(timer).nameForObject(timer) or "unnamed"
            timer.triggered.connect(lambda name=name: fired.update([name]))
            listening.append(timer)
    assert listening
    world.spin(seconds)
    return fired


def test_checks_share_the_wake_up_of_a_generation():
    world = Wallpaper(tps=4, autoInject=True, injectionStyle="Adaptive", chillMode=True, chillBreathing=0.0,
                      chillDimEnabled=True, **CLOCK)
    world.wait("activityState && activityState.probes >= 2 && clockTurnProgress === 1")
    generation, probes = world.js("generation"), world.js("activityState.probes")
    world.js("clockLastMinuteToken = -1")
    fired = count_timers(world, 3)
    assert set(fired) <= {"stepTimer", "clockTurnAnimation"}, fired
    assert abs(fired["stepTimer"] - 12) <= 1, fired
    assert abs(world.js("generation") - generation - 12) <= 1
    assert 3 <= world.js("activityState.probes") - probes <= 6
    assert world.js("clockLastMinuteToken") >= 0
    assert not world.warnings, world.warnings


def test_a_shorter_injection_interval_applies_at_once():
    world = Wallpaper(tps=4, autoInject=True, injectionStyle="Classic", injectIntervalMs=120000)
    world.wait("worldSettled")
    assert world.js("injectWait") > 60000
    world.set(injectIntervalMs=500)
    world.spin(0.6)
    assert world.js("injectWait") <= 500


def test_evening_dimming_starts_and_ends():
    from datetime import datetime, timedelta
    now = datetime.now()
    # Long past both ramps, whatever the time.
    hours = {"chillDimStart": (now - timedelta(hours=6)).hour, "chillDimEnd": (now + timedelta(hours=6)).hour}
    world = Wallpaper(slowPace=True, slowStepSeconds=10.0, chillMode=True, chillDimEnabled=True,
                      chillDimLevel=0.5, **hours)
    world.wait("chillDimOverlay.opacity === 0.5", timeout=3)
    world.set(chillDimEnabled=False)
    world.spin(0.3)
    assert 0 < world.js("chillDimOverlay.opacity") < 0.5 and world.js("chillDimOverlay.visible")
    world.wait("!chillDimOverlay.visible", timeout=3)


def test_a_late_frame_costs_no_generation():
    world = Wallpaper(tps=5)
    world.wait("worldSettled && !framePending")
    world.js("windowEvents.enabled = false")
    world.wait("stepOverdue")
    generation = world.js("generation")
    world.js("windowEvents.enabled = true")
    world.js("root.Window.window.update()")
    world.wait(f"generation === {int(generation)} + 1", timeout=0.15)


def test_nothing_wakes_up_while_paused():
    world = Wallpaper(pauseWhenHidden=True, autoInject=True, chillMode=True)
    world.wait("worldSettled && !renderRunning && !framePending")
    world.spin(1)
    assert not count_timers(world, 2)


def test_time_is_right_when_the_screen_comes_back():
    world = Wallpaper(tps=3, **CLOCK)
    world.wait("worldSettled && clockTurnProgress === 1")
    world.js("windowEvents.enabled = false")
    world.wait("frameStalled")
    world.js("clockLastMinuteToken = -1")
    world.wait("clockLastMinuteToken >= 0", timeout=3)
    assert world.js("clockTurnProgress") == 1


def test_slow_worlds_keep_the_minute():
    world = Wallpaper(slowPace=True, slowStepSeconds=10.0, **CLOCK)
    world.wait("simulationInitialized && !framePending")
    assert world.js("clockTimer.running") and 0 < world.js("clockTimer.interval") <= 10000
    world.set(slowPace=False)
    assert not world.js("clockTimer.running")


def test_software_rendering_explains_itself():
    world = Wallpaper()
    world.spin(1)
    assert world.js("graphicsSupported") is False and not world.js("renderRunning")
    image = world.image()
    colours = {image.pixel(x, y) for x in range(0, image.width(), 2) for y in range(0, image.height(), 2)}
    assert len(colours) > 5, "the notice should be drawn"


def main():
    tests = {k[5:]: v for k, v in globals().items() if k.startswith("test_")}
    names = sys.argv[1:]
    if len(names) == 1 and os.environ.get("KONWAY_TEST_CHILD"):
        tests[names[0]]()
        return 0
    failed = []
    for name in names or tests:
        env = dict(os.environ, KONWAY_TEST_CHILD="1", LIBGL_ALWAYS_SOFTWARE="1")
        if name.startswith("software"):
            env["QT_QUICK_BACKEND"] = "software"
        try:
            run = subprocess.run([sys.executable, __file__, name], env=env, capture_output=True, text=True, timeout=60)
            ok, output = run.returncode == 0, run.stdout + run.stderr
        except subprocess.TimeoutExpired:
            ok, output = False, "timed out"
        print(("ok   " if ok else "FAIL ") + name, flush=True)
        if not ok:
            failed.append(name)
            print("     " + "\n     ".join(output.strip().splitlines()[-8:]))
    print(f"{len(failed)} failed" if failed else "all passed")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
