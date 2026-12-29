import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Scrollable settings page with a readable maximum width.
QQC2.ScrollView {
    id: scroll

    property var cfg
    default property alias content: column.data
    readonly property bool narrow: availableWidth < Kirigami.Units.gridUnit * 24

    implicitWidth: Kirigami.Units.gridUnit * 30
    contentWidth: availableWidth
    contentHeight: column.implicitHeight + Kirigami.Units.largeSpacing * 3
    QQC2.ScrollBar.horizontal.policy: QQC2.ScrollBar.AlwaysOff

    Item {
        width: scroll.availableWidth
        implicitHeight: column.implicitHeight + Kirigami.Units.largeSpacing * 3

        ColumnLayout {
            id: column
            x: Math.round((parent.width - width) / 2)
            y: Kirigami.Units.largeSpacing
            width: Math.min(parent.width - Kirigami.Units.largeSpacing * 2, Kirigami.Units.gridUnit * 46)
            spacing: Kirigami.Units.largeSpacing * 2
        }
    }
}
