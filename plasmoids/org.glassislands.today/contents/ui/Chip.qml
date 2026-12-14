import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// D · compact chip shown in a panel
MouseArea {
    id: chip
    readonly property var w: root.d.weather || ({})
    readonly property var m: root.d.mail || ({})
    readonly property var c: root.d.claude || ({})
    readonly property var five: c.limits && c.limits.five_hour ? c.limits.five_hour : null
    implicitWidth: row.implicitWidth + 24
    implicitHeight: Math.max(row.implicitHeight + 6, 26)
    Layout.minimumWidth: implicitWidth
    hoverEnabled: true
    onClicked: root.expanded = !root.expanded

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: Math.max(0, (parent.height - 26) / 2); anchors.bottomMargin: anchors.topMargin
        radius: height / 2
        color: Qt.rgba(79/255, 209/255, 197/255, chip.containsMouse || root.expanded ? 0.3 : 0.18)
        border.width: 1
        border.color: Qt.rgba(79/255, 209/255, 197/255, 0.5)
        Behavior on color { ColorAnimation { duration: 250 } }
    }
    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6
        WIcon { name: chip.w.icon || "cloud"; implicitWidth: 16; implicitHeight: 16; color: Kirigami.Theme.textColor; visible: chip.w.temp !== undefined }
        Txt { color: Kirigami.Theme.textColor; font.pixelSize: 13; text: glass.deg(chip.w.temp) }
        Txt { color: Kirigami.Theme.textColor; opacity: 0.5; font.pixelSize: 13; text: "·"; visible: chip.m.unread !== undefined }
        Kirigami.Icon { source: "mail-unread"; implicitWidth: 16; implicitHeight: 16; visible: chip.m.unread !== undefined }
        Txt { color: Kirigami.Theme.textColor; font.pixelSize: 13; text: chip.m.unread !== undefined ? chip.m.unread : ""; visible: chip.m.unread !== undefined }
        Txt { color: Kirigami.Theme.textColor; opacity: 0.5; font.pixelSize: 13; text: "·" }
        Ring { size: 15; thickness: 2.5; label: ""; value: chip.five ? chip.five.pct / 100 : chip.c.block ? Math.min(1, (root.now - new Date(chip.c.block.start)) / 18000000) : 0 }
        Txt { color: Kirigami.Theme.textColor; font.pixelSize: 13; text: chip.five ? chip.five.pct + "%" : glass.tokens(chip.c.today ? chip.c.today.tokens : 0) }
    }
}
