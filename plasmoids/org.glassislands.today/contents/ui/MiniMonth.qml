import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid

Part {
    id: p
    readonly property var c: root.d.calendar || ({})
    readonly property int todayNum: root.now.getDate()
    link: Plasmoid.configuration.calendarLink
    Header { text: Qt.formatDate(root.now, "MMMM") }
    GridLayout {
        columns: 7
        rowSpacing: 2; columnSpacing: 2
        Layout.fillWidth: true
        Repeater {
            model: [i18n("M"), i18n("T"), i18n("W"), i18n("T"), i18n("F"), i18n("S"), i18n("S")]
            Txt { text: modelData; dim: true; font.pixelSize: 11; horizontalAlignment: Text.AlignHCenter; Layout.fillWidth: true }
        }
        Repeater {
            model: (p.c.firstWeekday || 0) + (p.c.monthDays || 0)
            Rectangle {
                readonly property int day: index - (p.c.firstWeekday || 0) + 1
                readonly property string iso: (p.c.monthStart || "").slice(0, 8) + (day < 10 ? "0" : "") + day
                readonly property bool isToday: day === p.todayNum
                Layout.fillWidth: true
                implicitHeight: 22
                radius: 7
                color: "transparent"
                gradient: isToday ? g : null
                Gradient { id: g; orientation: Gradient.Horizontal; GradientStop { position: 0; color: glass.cyan } GradientStop { position: 1; color: glass.blue } }
                Txt {
                    anchors.centerIn: parent
                    visible: day > 0
                    text: day
                    font.pixelSize: 12
                    font.weight: isToday ? Font.DemiBold : Font.Normal
                    color: isToday ? "white" : glass.ink
                }
                Rectangle {
                    visible: day > 0 && !isToday && (p.c.busy || []).indexOf(iso) >= 0
                    anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter
                    width: 12; height: 2; radius: 1; color: glass.blue
                }
            }
        }
    }
}
