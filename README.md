# Konway

<p align="center">
  <img src="assets/konway-logo.svg" alt="Konway logo" width="220">
</p>

A lightweight Conway's Game of Life live wallpaper for KDE Plasma 6. The simulation runs on the GPU.

[demo.webm](https://github.com/user-attachments/assets/09198183-d5c2-430a-a4b2-1fdf05154a2e)

## Settings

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

- **GPU simulation:** the world lives in a texture and a shader computes each generation, so there is no per-cell CPU loop. It stays light even on older machines.
- **Adaptive auto-injection:** classic Life settles into a few static blinkers and still lifes. Konway reduces the grid to a small activity map on the GPU, finds the areas that have gone quiet, and responds there: growth seeds (R-pentomino, Acorn and other long-lived patterns) in empty areas, gliders drifting across empty space, small random soups, and gliders aimed at leftover clusters that have stopped changing. One slider sets how busy the screen is kept. The older timer-based injector is still available, and injection can be switched off for a strictly deterministic run.
- **Zen mode:** a relaxing profile with a slowly breathing tempo, long soft trails, gentle injections (mostly drifting gliders), and an optional evening dim on a schedule.
- **Profiles:** Zen, Balanced and Lively set speed, cell size and activity together.
- **Three looks:** Classic draws crisp cells in your colors. Flow lets colors drift across the screen, or gives each family of cells its own. Kilim weaves every cell as a knot in natural dyes.
- **48 palettes:** Catppuccin, Dracula, Nord, Gruvbox, Tokyo Night, Rose Pine, Kanagawa, One Dark, Solarized Dark, Game Boy, Commodore 64 and more, plus fully custom colors and three cell shapes.
- **Clock overlay:** 24-hour or 12-hour with optional AM/PM and leading zero, in seven sizes. Cells never grow into it, and it keeps ticking while the simulation is paused (can be turned off).
- **Rules without the jargon:** pick a ready-made rule or build one by clicking pictures, and read in plain words what it does. Codes work too: Life (`B3/S23`), HighLife (`B36/S23`), Day & Night (`B3678/S34678`), Seeds (`B2/S`) and others.
- **Mouse:** click places a glider, drag paints cells.
- **Comfort options:** fading phosphor-style trails, contrast and saturation limits, and a speed limiter.
- **Power:** pauses once windows cover most of the screen (90% by default), keeps the last frame visible while paused, and lowers detail automatically if the grid gets too dense.

## Settings tabs

A small world at the top of the window shows every change at real size before you press Apply.

| Tab | What it controls |
| --- | --- |
| Start | Profiles, new world, clock |
| Look | Look, palette and own colors, cell size and shape, trails |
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

## Changelog

### 0.2.1

- New settings window: a live preview, picture cards for profiles, looks and rules, and an explanation for every option. Saved settings carry over.
- New: rules are explained in pictures and plain words, and you can build your own.
- New looks: Flow and Kilim.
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
