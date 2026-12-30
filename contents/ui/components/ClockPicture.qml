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
    property string dye: "Madder"
    property string pattern: "Diamond"
    property color inkColor: "#50C878"
    property color deadColor: screenColor

    readonly property int columns: Math.max(32, Math.floor(Screen.width / Math.max(1, cellSize)))
    readonly property int rows: Math.max(32, Math.floor(Screen.height / Math.max(1, cellSize)))
    readonly property var area: ClockFace.placed(ClockFace.faceFor(time.text, time.suffix, clockScale,
        look === "Kilim", columns, rows), columns, rows)
    readonly property vector3d shown: Qt.vector3d(1, 0, area ? 1 : 0)

    implicitWidth: Kirigami.Units.gridUnit * 18

    ClockTexture {
        id: clockCells
        columns: picture.columns
        rows: picture.rows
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

    ShaderEffect {
        anchors.fill: parent
        visible: picture.look === "Classic"

        property var stateTexture: emptyWorld
        property var prevStateTexture: emptyWorld
        property var clockTexture: clockCells.texture
        property vector3d clockTurn: picture.shown
        property color aliveColor: picture.inkColor
        property color deadColor: picture.deadColor
        property color backgroundColor: picture.screenColor
        property real contrast: 1.0
        property real safeMode: 0.0
        property real safeSaturation: 1.0
        property real dyingPower: 0.0
        property vector2d texSize: Qt.vector2d(picture.columns, picture.rows)
        // Cells are one or two pixels here: too small for round shapes and board lines.
        property real cellShapeMode: 0.0
        property real goBoardGrid: 0.0
        property vector2d tracked: Qt.vector2d(0, 0)

        fragmentShader: Qt.resolvedUrl("../../shaders/visualize.frag.qsb")
    }

    LivingSurface {
        anchors.fill: parent
        visible: picture.look !== "Classic"
        style: picture.look
        stateTexture: emptyWorld
        gridSize: Qt.vector2d(picture.columns, picture.rows)
        colorFromKin: picture.colorFromKin
        dye: picture.dye
        pattern: picture.pattern
        smoothMotion: false
        clockTexture: clockCells.texture
        clockTurn: picture.shown
        clockRows: picture.area ? Qt.vector2d(picture.area.y, picture.area.h) : Qt.vector2d(0, 1)
    }
}
