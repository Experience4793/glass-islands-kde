import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid

Part {
    id: p
    property bool header: true
    property string title: i18n("Calendar")
    property int max: 4
    readonly property var c: root.d.calendar || ({})
    readonly property var evs: (c.events || []).slice(0, max)
    link: Plasmoid.configuration.calendarLink

    Header { visible: p.header; text: p.title }
    Txt {
        visible: !!p.c.setup || p.evs.length === 0
        dim: true; font.pixelSize: 13; Layout.fillWidth: true
        wrapMode: Text.WordWrap; maximumLineCount: 3
        text: p.c.setup ? i18n("Add a calendar link in the widget settings")
              : p.c.error ? p.c.error
              : p.c.today ? i18n("Nothing coming up") : i18n("Loading…")
    }
    Repeater {
        model: p.evs
        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            Rectangle {
                Layout.fillHeight: true; implicitWidth: 3; radius: 2
                color: glass.eventColors[modelData.color % glass.eventColors.length]
            }
            ColumnLayout {
                spacing: 1
                Layout.fillWidth: true
                Txt { text: modelData.title; font.weight: Font.Medium; Layout.fillWidth: true }
                Txt {
                    dim: true; font.pixelSize: 12; Layout.fillWidth: true
                    text: {
                        const day = glass.dayLabel(modelData.start, root.now);
                        const t = modelData.allDay ? i18n("All day") : glass.time(modelData.start) + " – " + glass.time(modelData.end);
                        return day + " · " + t + (modelData.where ? " · " + modelData.where : "");
                    }
                }
            }
        }
    }
}
