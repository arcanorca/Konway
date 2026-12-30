import QtQuick
import "../lib/looks.js" as Looks

// The palette "System": changes along with the color scheme and the accent color of the desktop.
SystemPalette {
    readonly property string list: Looks.systemColors(window, highlight)
}
