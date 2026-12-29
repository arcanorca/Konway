import QtQuick
import org.kde.plasma.workspace.dbus as DBus

// Tells whether the screen is locked. Lives in its own file so the wallpaper still loads on
// Plasma versions without this module.
DBus.SignalWatcher {
    property bool locked: false

    busType: DBus.BusType.Session
    service: "org.freedesktop.ScreenSaver"
    path: "/ScreenSaver"
    iface: "org.freedesktop.ScreenSaver"

    // Called for the D-Bus signal "ActiveChanged".
    function dbusActiveChanged(active) {
        locked = active === true;
    }
}
