# Mouse drawing on Plasma 6.8.4 Wayland — investigation notes (2026-12-30)

Status: **fixed in the repository**, in `contents/ui/components/DesktopPointer.qml`. The sections below the line are the original notes; the local patch they describe was not used.

## What changed in Plasma

plasma-desktop 6.8.3 added `focusPolicy: Qt.StrongFocus` to the `AppletsLayout` in the desktop containment's `main.qml`, so that a click on the desktop takes the focus away from widgets. `AppletsLayout::mousePressEvent()` still ignores the press, but Qt accepts any press that gave an item focus: `QQuickItemPrivate::deliverPointerEvent()` ends with `if (focusAccepted) event->accept();`. The layout therefore becomes the exclusive grabber and the wallpaper below it gets nothing. This answers the question about `setAccepted(false)` below. The line is also on Plasma's master branch, and [KDE's forum](https://discuss.kde.org/t/did-plasma-desktop-6-8-3-intentionally-stop-passing-mouse-clicks-to-wallpaper-plugins-in-desktop-layout/52046) calls the effect on wallpapers an accident.

## Why handlers on the wallpaper are not enough

- `TapHandler` and `PointHandler` refuse a press that already has an exclusive grabber (`QQuickSinglePointHandler::wantsPointerEvent()`). That is why the single click never arrived.
- `DragHandler` does see it, but then takes the grab away from whoever has it. With default permissions that includes widgets.

## The fix

An invisible item lies on top of the containment and holds a `PointHandler`. Being on top, it sees each press before anyone can grab it; being a `PointHandler`, it accepts nothing, so the desktop behaves as if it were not there. It leaves a press alone when it lands on a widget, on desktop icons, or while the desktop is being edited. Whatever it does not recognise counts as empty desktop, so an unknown change in Plasma leaves drawing on rather than off.

Checked with xdotool in `plasmoidviewer`, which loads the real desktop containment, on Plasma 6.8.4 (Qt 6.12.1), 6.6.6 and 6.5.6, under X11 with software OpenGL. Not checked: a full Plasma session under Wayland. `tests/test_wallpaper.py` now sends real mouse and touch events through a desktop that keeps the press and one that does not.

---

## Environment (MEASURED)

- OS / session: Arch Linux / CachyOS, Wayland (`WAYLAND_DISPLAY=wayland-1`)
- Desktop: `plasma-desktop 6.8.4-1.1`, `plasma-workspace 6.8.4-1.1`, `libplasma 6.8.4-1.1`, `qt6-declarative 6.12.1-1.1`
- Active containment: `id=88 screen=0 plugin=org.kde.desktopcontainment wallpaper=com.github.arcanorca.konway widgets=` (`eDP-1`, `1600x1000`, `locked=false`, `immut=false`)
- Input hardware: `SYNA8018:00 06CB:CE67 Touchpad` + `TPPS/2 Elan TrackPoint` (no touchscreen)
- Active Konway settings: `visualStyle=Flow`, `cellSize=15`, `tps=4`, `maxFps=30`, `ruleString=B3678/S34678`, `clockMode=Hybrid Local Time`, `clockScale=0.35`, `chillMode=true`; `cursorDrawEnabled`, `cursorBrushSize`, `pauseWhenCovered`, `pauseWhenHidden` all unset (using `main.qml` defaults: `true`, `2`, `true`, `false`).
- Note: `README.md` (`4ec3bf4`) documents prior testing on Plasma 6.6 / 6.3 under X11 only.

## Eliminated hypotheses (MEASURED)

- Not Folder View: active screen 0 uses `org.kde.desktopcontainment` with no widgets (`org.kde.plasma.folder` is only on inactive `screen=1`, `id=68`).
- Not a config toggle: `cursorDrawEnabled` evaluates to `true` (`seedMouseArea ready size=1600x1000 enabled=true visible=true`).
- Not a containment action conflict: `[ActionPlugins][0]` and `[ActionPlugins][1]` only bind `RightButton;NoModifier=org.kde.contextmenu`.
- Not a shader stamp bug: `life_step.frag` computes `max(alive * (1.0 - step(0.5, stamp.b)), step(0.5, stamp.r))`, which yields `1.0` for `#ffffff` and `0.0` for `#0000ff`.
- Not a repo/install mismatch: `diff -rq` showed no differences under `contents/` before diagnostics.
- No Konway/Canvas/Shader errors in `journalctl --user -b 0 -u plasma-plasmashell.service`.
- Wallpaper still receives hover: `seedMouseArea.containsMouse` and `HoverHandler.hovered` both flipped `true`.

## Root cause

Two layers interact:

### 1. Plasma 6.8.4 / Qt 6.12.1 event routing (MEASURED)

- `/usr/lib/libPlasmaQuick.so` (`WallpaperItem::loadWallpaper`) calls `QQuickItem::setZ(-1000.0)` on the `WallpaperItem` (disassembly at `0x877b1`, double at `0x8bae0` = `-1000.0`). `seedMouseArea`'s `z: 20` only sorts among children of `WallpaperItem`.
- Siblings under `ContainmentItem_QML_97`:
  - `FolderViewDropArea_QMLTYPE_81_QML_98[z=0, v=true, w=1600x951]` (contains `AppletsLayout_QML_101`, which calls `setAcceptedMouseButtons(Qt::LeftButton)` and sets `focusPolicy: Qt.StrongFocus`)
  - `WallpaperItem_QML_139[z=-1000, v=true, w=1600x1000]`
- Note: disassembly of `AppletsLayout::mousePressEvent` in `libcontainmentlayoutmanagerplugin.so` (`0x11400`) showed an `event->setAccepted(false)` call at `0x114bc` when no child `ItemContainer` is in edit mode, yet live `qt.pointer.grab` tracing proved `AppletsLayout_QML_101` still holds the exclusive grab on `LeftButton` press:

```text
13:31:13 QMouseEvent(MouseButtonPress LeftButton pos=1298.9,457.695 ...)
13:31:13 "touchpad" point 0 QFlags<QEventPoint::State>(Pressed) @ QPointF(1298.9,457.695) : grab QObject(0x0) -> AppletsLayout_QML_101(0x56434d6dc060)
13:31:13 "touchpad" point 0 QFlags<QEventPoint::State>(Pressed) : grab (passive) QQuickDragHandler(0x56434dc7c830)
13:31:13 QMouseEvent(MouseButtonRelease LeftButton pos=1298.9,457.695 ...)
13:31:13 "touchpad" point 0 QFlags<QEventPoint::State>(Released) @ QPointF(1298.9,457.695) : grab AppletsLayout_QML_101(0x56434d6dc060) -> QObject(0x0)
```

- When dragging past the drag threshold, `QQuickDragHandler` takes over the exclusive grab from `AppletsLayout_QML_101`:

```text
13:31:19 "touchpad" point 0 QFlags<QEventPoint::State>(Pressed) : grab QObject(0x0) -> AppletsLayout_QML_101(0x56434d6dc060)
13:31:19 "touchpad" point 0 QFlags<QEventPoint::State>(Pressed) : grab (passive) QQuickDragHandler(0x56434dc7c830)
13:31:19 "touchpad" point 0 QFlags<QEventPoint::State>(Updated) @ QPointF(460.313,373.355) : grab AppletsLayout_QML_101(0x56434d6dc060) -> QQuickDragHandler(0x56434dc7c830)
13:31:19 [konway-diag] DragHandler active=true
```

- `MiddleButton` is not accepted by `AppletsLayout` and reached `WallpaperItem`'s `TapHandler` directly (`Pressed : grab QObject(0x0) -> QQuickTapHandler`).
- `MouseArea` (`seedMouseArea`) never received `onPressed`, `onPositionChanged`, or `onReleased` for `LeftButton`.

### 2. Konway-side issues (MEASURED)

1. **`MouseArea` cannot survive `AppletsLayout`'s exclusive grab on `LeftButton`.** Switching drag painting to `DragHandler` (`target: null`, `dragThreshold: 4`) resolves drag drawing.
2. **`stampPainted` reset race during continuous drags:** In `appendStampCells()`, every `paintStroke()` call sets `stampPainted = false; stampCanvas.requestPaint();`. Because `stampCanvas` uses `Canvas.Cooperative` and `runOneStep()` requires `!stampApplied && stampPainted` (at `tps=4`, every `250 ms`), continuous pointer motion repeatedly resets `stampPainted` before a step consumes it.
3. **Rule-unaware single-click glider stamp:** `stampGliderAtScreen()` always stamps a `B3/S23` glider even when another rule is active. Python simulation under `B3678/S34678` (Day & Night):
   - Standard glider: `gen 0: 5 -> gen 1: 4 -> gen 2: 4 -> gen 3: 5 -> gen 4: 3 -> gen 5: 2 -> gen 6: 0` (dies completely in 6 ticks).
   - `cursorBrushSize=2` (`r=1` cross): `[5, 9, 9, 5, 5, 9, 9, 5]` (period-4 oscillator).
4. **Coverage-pause first-click gate (not yet changed):** `seedMouseArea.enabled` (and now `seedDragHandler.enabled` / `seedTapHandler.enabled`) is gated on `renderRunning`. With default `pauseWhenCovered=true` (`90%`), a click that activates `plasmashell` from a covered state runs while `enabled` is still `false`.
5. **Tests do not exercise real pointer delivery:** `tests/test_wallpaper.py` invokes `paintStroke(...)` and `stampGliderAtScreen(...)` directly via JS instead of dispatching mouse events through a `ContainmentItem` / `AppletsLayout` stack. (`pytest` could not run in this environment: `ModuleNotFoundError: No module named 'PySide6'`.)

## Changes tested in local installed copy

Applied only to `~/.local/share/plasma/wallpapers/com.github.arcanorca.konway/contents/ui/main.qml`:

1. Replaced `MouseArea` (`seedMouseArea`) with:
   - `DragHandler` (`target: null`, `enabled: cfgCursorDrawEnabled && renderRunning`, `acceptedButtons: Qt.LeftButton`, `dragThreshold: 4`), painting from `centroid.pressPosition` to `centroid.position` on activation and on `centroidChanged`.
   - `TapHandler` (`enabled: cfgCursorDrawEnabled && renderRunning`, `acceptedButtons: Qt.LeftButton`, `gesturePolicy: TapHandler.DragThreshold`, `grabPermissions: PointerHandler.TakeOverForbidden`), calling `stampGliderAtScreen` only when `lifeRuleActive` is true, else `paintStroke`.
2. Replaced boolean-only gating with monotonic sequence numbers (`stampSeq`, `stampPaintedSeq`, `stampAppliedSeq`) while preserving derived `stampPainted` and `stampApplied` properties:
   - `appendStampCells()` clears `pendingCells`/`pendingClears` only when `stampAppliedSeq === stampSeq`, then increments `stampSeq`.
   - `stampCanvas.onPaint` snapshots `paintedSeq = root.stampSeq`; `onPainted` updates `root.stampPaintedSeq = Math.max(root.stampPaintedSeq, paintedSeq)`.
   - `runOneStep()` applies stamps when `stampPaintedSeq > stampAppliedSeq` and sets `stampAppliedSeq = paintedAtStep`.
3. `discardStamp()` advances `stampSeq` and sets both `stampPaintedSeq` and `stampAppliedSeq` to `stampSeq`.

### Verification (MEASURED)

- `qmllint` on the modified installed `main.qml`: exit code `0`.
- Live Plasma 6.8.4 Wayland drag test confirmed progressive painting while dragging:

```text
13:52:19 [konway-fix] drag start (1141,230)->(1143,235)
13:52:19 [konway-fix] drag start pending=5 seq=54
...
13:52:19 [konway-fix] drag end last=(1240,421) pending=45 seq=98 painted=98 applied=83
13:52:20 [konway-fix] drag start (1149,537)->(1144,546)
13:52:20 [konway-fix] drag start pending=8 seq=99
...
13:52:21 [konway-fix] drag end last=(1217,786) pending=90 seq=207 painted=206 applied=204
```

- User confirmed drag drawing works on screen.

## Open items at the time

- **Single left-click (`TapHandler`) is unverified (`NOT DONE`):** Zero `[konway-fix] tap` / `tapHandler pressed` lines appeared in the final test log. Verify whether `TapHandler` (`DragThreshold` + `TakeOverForbidden`) fails to receive `LeftButton` taps while `AppletsLayout_QML_101` holds the exclusive grab, or whether only drags were performed.
- **Check widget dragging interaction:** Confirm default `DragHandler.grabPermissions` does not steal drags from desktop widgets (`ItemContainer`) on a containment with active widgets (`widgets=` was empty during this test).
- **Remove temporary `[konway-fix]` `console.log` statements** from the installed copy once verified, port the clean fix to `contents/ui/main.qml`, and run `tests/test_wallpaper.py` + `tests/libraries.test.js`.
- **Re-check `AppletsLayout::mousePressEvent`:** Confirm why `AppletsLayout_QML_101` ended up with the exclusive grab in `qt.pointer.grab` despite `event->setAccepted(false)` appearing at `0x114bc` in `libcontainmentlayoutmanagerplugin.so` (could be upstream Plasma 6.8 / Qt 6.12 focus-or-grab interaction).
- **Consider `clockMode` feedback:** Clicking inside the protected clock rectangle silently discards cells in `filterStampCells()`.
- **Consider `coverage` pause UX:** If the desktop is covered (`>= 90%`) and inactive, the first click only activates `plasmashell`.
