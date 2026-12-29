import QtQuick
import QtQuick.Controls as QQC2

// On/off setting.
SettingRow {
    id: row

    property bool checked: false
    signal toggled(bool on)

    QQC2.Switch {
        checked: row.checked
        Accessible.name: row.title
        Accessible.description: row.description
        onToggled: {
            row.toggled(checked);
            // The click replaced the binding; restore it so resets and profiles show up.
            checked = Qt.binding(() => row.checked);
        }
    }
}
