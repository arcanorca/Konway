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

Soft cells on a dark ground, with trails that fade slowly. The colors come from one of two places.

<table>
  <tr>
    <td width="50%" align="center"><img src="assets/themes/flow-place.gif" alt="Flow, colored by place"><br><sub><b>Place:</b> cells take the color of where they are</sub></td>
    <td width="50%" align="center"><img src="assets/themes/flow-family.gif" alt="Flow, colored by family"><br><sub><b>Family:</b> cells inherit the color of their parents</sub></td>
  </tr>
</table>

### Kilim

Every cell is a knot of wool, colored by its family. There are three natural dyes.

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

Click to place a glider, drag to paint cells.

<p align="center">
  <img src="assets/drawing.gif" alt="Painting a line of cells with the mouse and watching it come alive" width="800">
</p>

This needs the desktop layout **Desktop**. In **Folder View**, Plasma's default, the desktop icons take the mouse clicks. You can switch at the top of the wallpaper settings.

## Read the time

An optional clock is drawn from cells. Life flows around it and never covers it.

<p align="center">
  <img src="assets/flow_clock.jpg" alt="The clock in the middle of a Flow desktop" width="800">
</p>

## Settings

A small world at the top of the window shows every change at real size before you press Apply.

<p align="center">
  <img src="assets/settings.gif" alt="Choosing a look and a Kilim pattern in the settings window" width="800">
</p>

<table>
  <tr>
    <td width="50%" align="center"><img src="assets/settings_general.png" width="400"><br><small><b>Start</b></small><br><sub>Three profiles, a new world, and the clock.</sub></td>
    <td width="50%" align="center"><img src="assets/settings_appearance.png" width="400"><br><small><b>Look</b></small><br><sub>Classic, Flow or Kilim, 48 palettes and cell size.</sub></td>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="assets/settings_life.png" width="400"><br><small><b>Life</b></small><br><sub>Speed, how new life arrives, mouse drawing and edges.</sub></td>
    <td width="50%" align="center"><img src="assets/settings_rules.png" width="400"><br><small><b>Rules</b></small><br><sub>Six ready-made rules, explained in pictures.</sub></td>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="assets/settings_custom_rule.png" width="400"><br><small><b>Your own rule</b></small><br><sub>Switch the numbers on and off and read what the rule does.</sub></td>
    <td width="50%" align="center"><img src="assets/settings_power.png" width="400"><br><small><b>Power</b></small><br><sub>Pause once windows cover the share of the screen you choose.</sub></td>
  </tr>
</table>

## Features

- **GPU simulation:** the world lives in a texture and a shader computes each generation, so there is no per-cell CPU loop.
- **Adaptive auto-injection:** classic Life settles into a few static blinkers and still lifes. Konway reduces the grid to a small activity map on the GPU, finds the areas that have gone quiet, and responds there: growth seeds (R-pentomino, Acorn and other long-lived patterns) in empty areas, gliders drifting across empty space, small random soups, and gliders aimed at leftover clusters that have stopped changing. One slider sets how busy the screen is kept. The older timer-based injector is still available, and injection can be switched off for a strictly deterministic run.
- **Zen mode:** a relaxing profile with a slowly breathing tempo, long soft trails, gentle injections (mostly drifting gliders), and an optional evening dim on a schedule.
- **Profiles:** Zen, Balanced and Lively set speed, cell size and activity together.
- **48 palettes:** Catppuccin, Dracula, Nord, Gruvbox, Tokyo Night, Rose Pine, Kanagawa, One Dark, Solarized Dark, Game Boy, Commodore 64 and more, plus fully custom colors and three cell shapes.
- **Clock overlay:** 24-hour or 12-hour with optional AM/PM and leading zero, in seven sizes. Cells never grow into it, and it keeps ticking while the simulation is paused (can be turned off).
- **Rules without the jargon:** pick a ready-made rule or build one by clicking pictures, and read in plain words what it does. Codes work too: Life (`B3/S23`), HighLife (`B36/S23`), Day & Night (`B3678/S34678`), Seeds (`B2/S`) and others.
- **Comfort options:** fading phosphor-style trails, contrast and saturation limits, and a speed limiter.
- **Power:** pauses once windows cover most of the screen (90% by default), keeps the last frame visible while paused, and lowers detail automatically if the grid gets too dense.

## Settings tabs

| Tab | What it controls |
| --- | --- |
| Start | Profiles, new world, clock, language |
| Look | Look, Kilim dye and pattern, palette and own colors, cell size and shape, trails |
| Life | Speed, new life and which patterns may appear, mouse, edges, cells at the start, pattern library |
| Rules | When cells are born, stay alive and die |
| Comfort | Zen mode, evening dim, reduced contrast and flicker |
| Power | Pausing, and fine-tuning under advanced settings |

**Show advanced settings** reveals rarely needed options.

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

### 0.3.0

- New settings window: a live preview you can resize or hide, picture cards for profiles, looks and rules, and an explanation for every option. Saved settings carry over.
- New: rules are explained in pictures and plain words, and you can build your own.
- New looks: Flow and Kilim. Kilim comes in three dyes and with eight ground patterns.
- New: the settings in 65 languages, following the system or chosen by hand.
- Fixed: scrolling through the settings changed sliders on the way.
- Fixed: the wallpaper went blank as soon as any window had focus, however small. A paused world now keeps its last frame, and "Pause when inactive" is off by default.
- New: pauses only once windows cover a chosen share of that screen (90% by default). Overlapping windows count once; a maximized window counts as the whole screen.
- Fixed: Classic injection never measured the screen, ignored disabled categories and kept sending the same spaceship ([#4](https://github.com/arcanorca/Konway/issues/4)), and filled the log with `grabToImage` errors ([#3](https://github.com/arcanorca/Konway/issues/3)).
- Fixed: turning every pattern category off turned them all back on.
- Fixed: a second click could stamp the first glider again, and quick drags left gaps.
- Fixed: the startup glider gun was damaged before it could fire, and the first seconds stood still.
- Fixed: high seed intensity froze the desktop for a moment.
- Fixed: choosing a profile silently switched Safe mode off.
- Fixed: the last pattern preview was replayed at every login.
- The rule arithmetic no longer depends on how a graphics card rounds, and the world restarts if the graphics context is lost.
- The install command in this README now also works on a first install.
- A notice explains when Plasma is using software rendering.
- Konway stops while the screen is locked, on both Wayland and X11, and while power saving has turned the screen off on Wayland.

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
