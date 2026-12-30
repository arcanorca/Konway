# Konway

<p align="center">
  <img src="assets/konway-logo.svg" alt="Konway logo" width="220">
</p>

Conway's Game of Life as a live wallpaper for KDE Plasma 6. The simulation runs on the GPU, and the code is free software (GPL-3.0-or-later).

<p align="center">
  <img src="assets/demo.gif" alt="Konway on a Plasma desktop, switching between Classic palettes, Flow and the Kilim dyes" width="800">
</p>

Life has four short rules and no goal. A few cells can settle into a still shape within seconds, or keep a whole screen busy for an hour. Konway puts that on your desktop, and gently adds new cells when the screen goes quiet.

All pictures here were recorded in a Plasma 6.6 session. In the recordings of the looks, the cells are a little larger than the default.

## Looks

### Classic

Crisp cells as squares, dots or stones on a grid. Pick one of 48 palettes or your own three colors.

<table>
  <tr>
    <td width="33%" align="center"><img src="assets/themes/classic-calm-dark.gif" alt="Calm Dark, the default"><br><sub>Calm Dark, the default</sub></td>
    <td width="33%" align="center"><img src="assets/themes/classic-paper-light.gif" alt="Paper Light"><br><sub>Paper Light</sub></td>
    <td width="33%" align="center"><img src="assets/themes/classic-synthwave-84.gif" alt="Synthwave 84"><br><sub>Synthwave 84</sub></td>
  </tr>
  <tr>
    <td width="33%" align="center"><img src="assets/themes/classic-amiga.gif" alt="Amiga"><br><sub>Amiga</sub></td>
    <td width="33%" align="center"><img src="assets/themes/classic-gruvbox.gif" alt="Gruvbox"><br><sub>Gruvbox</sub></td>
    <td width="33%" align="center"><img src="assets/themes/classic-nintendo-wii.gif" alt="Nintendo Wii"><br><sub>Nintendo Wii</sub></td>
  </tr>
</table>

### Flow

Soft cells on a dark ground, with trails that fade slowly. Pick one of 17 palettes, the colors of your system or your own, which reach the cells in one of two ways.

<table>
  <tr>
    <td width="50%" align="center"><img src="assets/themes/flow-place.gif" alt="Flow, colored by place"><br><sub><b>Place:</b> cells take the color of where they are</sub></td>
    <td width="50%" align="center"><img src="assets/themes/flow-family.gif" alt="Flow, colored by family"><br><sub><b>Family:</b> cells inherit the color of their parents</sub></td>
  </tr>
</table>

### Kilim

Every cell is a knot of wool, colored by its family. Pick one of 13 dyes, from madder and indigo to walnut and saffron. **System** follows the color scheme and accent of your desktop, and with **Custom** you choose the ground and the five yarns yourself.

<table>
  <tr>
    <td width="33%" align="center"><img src="assets/themes/kilim-madder.gif" alt="Madder"><br><sub>Madder</sub></td>
    <td width="33%" align="center"><img src="assets/themes/kilim-indigo.gif" alt="Indigo"><br><sub>Indigo</sub></td>
    <td width="33%" align="center"><img src="assets/themes/kilim-wool.gif" alt="Wool"><br><sub>Wool</sub></td>
  </tr>
</table>

The ground carries one of eight patterns, taken from an Anatolian kilim and a Cretan blanket, or stays plain. It keeps still while the cells live on top of it.

<table>
  <tr>
    <td width="25%" align="center"><img src="assets/themes/pattern-diamonds.jpg" alt="Diamonds"><br><sub>Diamonds</sub></td>
    <td width="25%" align="center"><img src="assets/themes/pattern-combs.jpg" alt="Combs"><br><sub>Combs</sub></td>
    <td width="25%" align="center"><img src="assets/themes/pattern-hooks.jpg" alt="Hooks"><br><sub>Hooks</sub></td>
    <td width="25%" align="center"><img src="assets/themes/pattern-branches.jpg" alt="Branches"><br><sub>Branches</sub></td>
  </tr>
  <tr>
    <td width="25%" align="center"><img src="assets/themes/pattern-hexagons.jpg" alt="Hexagons"><br><sub>Hexagons</sub></td>
    <td width="25%" align="center"><img src="assets/themes/pattern-crosses.jpg" alt="Crosses"><br><sub>Crosses</sub></td>
    <td width="25%" align="center"><img src="assets/themes/pattern-dancers.jpg" alt="Dancers"><br><sub>Dancers</sub></td>
    <td width="25%" align="center"><img src="assets/themes/pattern-stars.jpg" alt="Stars"><br><sub>Stars</sub></td>
  </tr>
</table>

## Draw on it

Click to place a glider, drag to paint cells. A touchscreen works too. Under rules that would tear a glider apart, a click paints a dot.

<p align="center">
  <img src="assets/drawing.gif" alt="Painting a line of cells with the mouse and watching it come alive" width="800">
</p>

This needs the desktop layout **Desktop**. In **Folder View**, Plasma's default, the desktop icons take the mouse clicks. You can switch at the top of the wallpaper settings.

## Read the time

An optional clock is made of the same cells as the world around it: woven with its own border in Kilim, points of light in Flow, plain cells in Classic. Life flows around it and never covers it. You choose its size on its own: it stays the same on small and on large cells.

<p align="center">
  <img src="assets/kilim_clock.jpg" alt="The clock woven into a Kilim desktop" width="49%">
  <img src="assets/flow_clock.jpg" alt="The clock in the middle of a Flow desktop" width="49%">
</p>

## Settings

A small world at the top of the window shows every change at real size before you press Apply.

<p align="center">
  <img src="assets/settings.gif" alt="Choosing a look and a Kilim pattern in the settings window" width="800">
</p>

<table>
  <tr>
    <td width="50%" align="center"><img src="assets/settings_general.png" width="400"><br><small><b>Start</b></small><br><sub>Three profiles, a new world, and the clock.</sub></td>
    <td width="50%" align="center"><img src="assets/settings_appearance.png" width="400"><br><small><b>Look</b></small><br><sub>Classic, Flow or Kilim, their colors and cell size.</sub></td>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="assets/settings_rules.png" width="400"><br><small><b>Rules</b></small><br><sub>Nine ready-made rules, explained in pictures.</sub></td>
    <td width="50%" align="center"><img src="assets/settings_life.png" width="400"><br><small><b>Life</b></small><br><sub>Speed, how new life arrives, mouse drawing and edges.</sub></td>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="assets/settings_custom_rule.png" width="400"><br><small><b>Your own rule</b></small><br><sub>Choose the numbers, add old age, rest or rival families, and read what the rule does.</sub></td>
    <td width="50%" align="center"><img src="assets/settings_power.png" width="400"><br><small><b>Power</b></small><br><sub>Pause once windows cover the share of the screen you choose.</sub></td>
  </tr>
</table>

## Rules

Conway's Life is the default. Six more rules are made for a wallpaper: they keep going on their own, and no part of the screen freezes. In the last three, families of different colors compete. Each hunts one family and is hunted by the other. Their colors fit the look, unless you choose your own.

<table>
  <tr>
    <td width="33%" align="center"><img src="assets/rules/maze.gif" alt="Endless Maze"><br><sub><b>Endless Maze:</b> old walls crumble, new ones grow</sub></td>
    <td width="33%" align="center"><img src="assets/rules/comets.gif" alt="Comets"><br><sub><b>Comets:</b> bright heads with a tail</sub></td>
    <td width="33%" align="center"><img src="assets/rules/waves.gif" alt="Waves"><br><sub><b>Waves:</b> they roll, collide and start again</sub></td>
  </tr>
  <tr>
    <td width="33%" align="center"><img src="assets/rules/mazes.gif" alt="Rival Mazes"><br><sub><b>Rival Mazes:</b> three families fight for ground</sub></td>
    <td width="33%" align="center"><img src="assets/rules/tribes.gif" alt="Tribes"><br><sub><b>Tribes:</b> restless families on the hunt</sub></td>
    <td width="33%" align="center"><img src="assets/rules/horns.gif" alt="Ram's Horns"><br><sub><b>Ram's Horns:</b> an endless chase, here as a kilim</sub></td>
  </tr>
</table>

A rule code can go beyond birth and survival: `/C6` lets a spot rest after a death, `/L60` ends a life after 60 steps, and `/F3` brings the three families. Endless Maze is `B3/S1234/C6/L60`.

## Features

- **Never stands still.** Left alone, Life settles into a few blinking leftovers. Konway notices where the screen has gone quiet and sends something new there: a glider, a growth seed or a handful of random cells. One slider sets how much, and you can turn it off.
- **Runs on the graphics card.** A shader computes every step, so there is no per-cell work on the CPU.
- **Knows when to rest.** It pauses once windows cover most of the screen, 90% by default, and while the screen is locked. The last frame stays visible.
- **Your own rules.** Pick a ready-made one, or build your own by clicking pictures and read in plain words what it does. Codes such as `B36/S23` work too.
- **Rules that never settle.** Mazes that keep redrawing themselves, comets, waves, and three families that hunt each other in a circle.
- **Zen mode.** A slower, breathing tempo, long soft trails, gentle new life and an optional evening dim.
- **Easy on the eyes.** Fading trails, and a switch that reduces contrast and flicker.
- **65 languages.** The settings follow your system, or the language you choose.

## Settings tabs

| Tab | What it controls |
| --- | --- |
| Start | Profiles, new world, clock, language |
| Look | Look, palettes, dyes and own colors, Kilim pattern, cell size and shape, trails |
| Rules | When cells are born, stay alive and die, old age, rest after a death, rival families and their colors |
| Life | Speed, also slower than one step per second, new life and which patterns may appear, mouse, edges, cells at the start, pattern library |
| Comfort | Zen mode, evening dim, reduced contrast and flicker |
| Power | Pausing, and fine-tuning under advanced settings |

**Show advanced settings** reveals rarely needed options. It appears on the tabs that have some: Rules, Life and Power.

The settings speak all 65 languages Plasma 6.6 is available in, and follow the language of your system. **Start > Language** picks another one for Konway alone. Most translations have not been checked by a native speaker yet; corrections to the files in `po/` are welcome.

## Requirements

- KDE Plasma 6 (Qt 6.6 or newer), on Wayland or X11. Plasma 5 is not supported.
- Hardware-accelerated graphics (OpenGL or Vulkan). With software rendering Konway shows a notice instead of the simulation.

## Install

**KDE Store:** Desktop and Wallpaper → Get New Plugins → search `Konway`.

**From source:**

```bash
git clone https://github.com/arcanorca/Konway.git
cd Konway
./tools/deploy_local.sh
```

**From a package:**

```bash
# First install
kpackagetool6 --type Plasma/Wallpaper --install com.github.arcanorca.konway-<version>.kpackage.tar.gz
# Update an existing install
kpackagetool6 --type Plasma/Wallpaper --upgrade com.github.arcanorca.konway-<version>.kpackage.tar.gz
```

If Plasma shows the old version, restart it:

```bash
kquitapp6 plasmashell && kstart plasmashell
```

## Development

- Rebuild shaders: `./tools/build_shaders.sh`
- Rebuild the pattern index after editing `.rle` files: `./tools/build_patterns_index.py`
- Build install packages into `dist/`: `./tools/build_kpackage.sh`
- Check the adaptive injector without Plasma: `node tools/simulate_injection.js`
- Update the translations (needs gettext and python3): `./tools/build_translations.sh`
- Test the libraries and settings: `node tests/libraries.test.js`
- Test what the wallpaper draws (needs `pip install PySide6`): `xvfb-run -s "-screen 0 1280x1024x24" python3 tests/test_wallpaper.py`

## Contributing

Bug reports, ideas and patches are welcome in the [issues](https://github.com/arcanorca/Konway/issues). Three things help most right now:

- **Translations.** Correct a file in `po/`, even a single line.
- **Reports from real hardware.** This release was tested on Plasma 6.6 and 6.3 under X11 with software OpenGL. How it runs on your graphics card or under Wayland is useful to know, also when it simply works.
- **Patterns.** Add an `.rle` file under `contents/patterns/rle/` and rebuild the index.

## Changelog

### 0.4.0

- Fixed: drawing with the mouse did nothing on Plasma 6.8.3 and newer. It no longer depends on which clicks the desktop passes on to the wallpaper.
- Fixed: cells could appear late, or get lost, while the mouse was still moving.
- Fixed: a paused wallpaper could miss a change of rule or cell size until it ran again.
- Drawing works on touchscreens ([#5](https://github.com/arcanorca/Konway/issues/5)).
- The clock is drawn with the cells of each look: woven into the cloth in Kilim, points of light in Flow. Its digits are redrawn in all seven sizes. When the time changes, the cells of the old digits walk to their places in the new ones.
- Life comes right up to the clock, without an empty strip around it.
- The clock keeps its size, and stays readable, whatever the cell size: large cells no longer make it large or hide it.
- Fixed: on screens scaled by 125% or 150% the clock was garbled, and drawing by mouse or touch missed cells.
- Fixed: once Ram's Horns had filled the screen, colors snapped from one family to the next. They now change smoothly in Kilim and Flow, also in Tribes and Rival Mazes.
- Fixed: on some graphics cards, colors without any red, green or blue turned cells black in Kilim.
- Fixed: very large cells were squeezed flat on smaller screens.
- New rules that never come to rest: Restless Life, Endless Maze, Comets, Waves, and three with rival families, Rival Mazes, Tribes and Ram's Horns. Day & Night, Maze, Lace and Sparks left the cards, because they fill up and freeze or flicker strongly. Their codes still work.
- Own colors everywhere, by color dialog or hex code: custom palettes for Kilim and Flow, and a color for each rival family in every look.
- Speeds down to one step in ten seconds, beside the normal speed on the Life tab. They replace “Slow it down further”, which needed reduced contrast; if you used it, set the slow speed again.
- Reduced contrast starts at 50% with 90% color strength, and the contrast goes down to 0.
- 17 palettes for Flow and 13 for Kilim, picked for each look and partly based on the themes of [SunReactor](https://github.com/arcanorca/SunReactor), and one that follows the colors of the system.
- Clearer settings: every look has its colors in one place, own colors open only when chosen, the Rules tab comes before Life and starts with the ready-made rules, and the switch for advanced settings appears only where it does something.

### 0.3.0

- New looks: Flow and Kilim. Kilim comes in three dyes and with eight ground patterns.
- New settings window with a live preview you can resize or hide. Saved settings carry over.
- Rules are explained in pictures and plain words, and you can build your own.
- The settings speak 65 languages, following the system or chosen by hand.
- Pauses once windows cover a chosen share of the screen (90% by default), while the screen is locked, and on Wayland while power saving has turned it off.
- Fixed: the wallpaper went blank as soon as any window had focus. "Pause when inactive" is now off by default.
- Fixed: Classic injection ignored disabled categories and kept sending the same spaceship ([#4](https://github.com/arcanorca/Konway/issues/4)), and filled the log with errors ([#3](https://github.com/arcanorca/Konway/issues/3)).
- Fixed: gaps in quick mouse drags, a broken startup glider gun, and a short freeze at high seed intensity.
- Fixed: choosing a profile switched Safe mode off, and turning every pattern category off turned them all back on.
- A notice explains when Plasma is using software rendering.

### 0.2.0

- New Adaptive injector (Classic stays selectable).
- New Zen mode; profiles are now Zen, Balanced, Lively.
- 12-hour clock with AM/PM; clock keeps ticking while paused.
- 48 palettes with a larger picker.
- Redesigned settings that work in small windows.
- Pause when inactive is on by default; speed is capped at 20.

### 0.1.1

- Adjustable fade length (1 to 8 ticks), clock polish, new clock sizes, settings cleanup.

## License

GPL-3.0-or-later. Built with KDE Plasma 6, Qt 6 (QML/JS), GLSL.

The wool in the Kilim look is a CC0 photograph from the Cooper Hewitt, Smithsonian Design Museum, and its ground patterns follow an Anatolian kilim and a Cretan blanket in the Cleveland Museum of Art ([credits](contents/textures/CREDITS.md)).

<p align="center">
  <i>Dedicated to the memory of John Horton Conway.</i>
</p>
