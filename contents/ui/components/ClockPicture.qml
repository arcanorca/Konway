import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import "../lib/clockFace.js" as ClockFace

// The clock on a little monitor, in proportion to the real screen and drawn with the
// wallpaper's own shaders.
ScreenPicture {
    id: picture

    property var time: ({ text: "21:05", suffix: "" })
    property real clockScale: 1.0
    property int cellSize: 10
    property string look: "Classic"
    property bool colorFromKin: false
    property string flowPalette: "Aurora"
    property string dye: "Madder"
    // As in LivingSurface.
    property var familyColors: []
    property string pattern: "Diamond"
    property color inkColor: "#50C878"
    property color deadColor: screenColor

    readonly property int columns: Math.max(16, Math.floor(Screen.width / Math.max(1, cellSize)))
    readonly property int rows: Math.max(16, Math.floor(Screen.height / Math.max(1, cellSize)))
    readonly property var area: ClockFace.placed(ClockFace.faceFor(time.text, time.suffix, clockScale,
        look === "Kilim", columns, rows, Screen.width / columns), columns, rows)
    readonly property vector3d shown: Qt.vector3d(1, 0, area ? 1 : 0)

    implicitWidth: Kirigami.Units.gridUnit * 18

    ClockTexture {
        id: clockCells
        sides: [picture.area, null]
    }

    // A world without life.
    Rectangle {
        id: nothing
        visible: false
        width: 1
        height: 1
        color: "black"
    }

    ShaderEffectSource {
        id: emptyWorld
        visible: false
        sourceItem: nothing
        live: false
        textureSize: Qt.size(1, 1)
    }

    // Its cells are one or two pixels here: too small for round shapes and board lines.
    ClassicSurface {
        anchors.fill: parent
        visible: picture.look === "Classic"

        stateTexture: emptyWorld
        gridSize: Qt.vector2d(picture.columns, picture.rows)
        aliveColor: picture.inkColor
        deadColor: picture.deadColor
        backgroundColor: picture.screenColor
        clockTexture: clockCells.texture
        clockArea: clockCells.area
        clockPitch: clockCells.pitch
        clockTurn: picture.shown
    }

    LivingSurface {
        anchors.fill: parent
        visible: picture.look !== "Classic"
        style: picture.look
        stateTexture: emptyWorld
        gridSize: Qt.vector2d(picture.columns, picture.rows)
        colorFromKin: picture.colorFromKin
        flowPalette: picture.flowPalette
        dye: picture.dye
        familyColors: picture.familyColors
        pattern: picture.pattern
        smoothMotion: false
        clockTexture: clockCells.texture
        clockArea: clockCells.area
        clockPitch: clockCells.pitch
        clockTurn: picture.shown
    }
}
