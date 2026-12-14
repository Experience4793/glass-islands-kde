import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid

// C · Triage: split bar of unread mail, a legend, then only what's worth reading.
Part {
    id: p
    property int max: 5
    readonly property var m: root.d.mail || ({})
    readonly property var counts: m.counts || ({})
    link: Plasmoid.configuration.mailLink
    spacing: 10

    Header {
        text: i18n("Mail")
        pill: p.m.unread !== undefined ? (p.m.unread === 0 ? i18n("all read") : i18np("%1 unread", "%1 unread", p.m.unread)) : ""
    }
    Txt {
        visible: !!p.m.setup || (!!p.m.error && !p.m.counts) || p.m.unread === undefined
        dim: true; font.pixelSize: 13; Layout.fillWidth: true; wrapMode: Text.WordWrap; maximumLineCount: 3
        text: p.m.setup ? i18n("Add your mail account in the widget settings") : p.m.error ? p.m.error : i18n("Sorting your mail…")
    }
    SplitBar { visible: !!p.m.counts; counts: p.counts }
    GridLayout {
        visible: !!p.m.counts
        columns: 2; columnSpacing: 18; rowSpacing: 4
        Layout.fillWidth: true
        Repeater {
            model: glass.cats
            RowLayout {
                Layout.fillWidth: true; Layout.preferredWidth: 1
                spacing: 7
                Rectangle { width: 8; height: 8; radius: 4; color: glass.catColor[modelData] }
                Txt { text: glass.catName[modelData]; dim: true; font.pixelSize: 13; Layout.fillWidth: true }
                Txt { text: p.counts[modelData] || 0; font.pixelSize: 13; font.weight: Font.DemiBold }
            }
        }
    }
    Header { visible: !!p.m.counts; text: i18n("Worth reading"); Layout.topMargin: 6 }
    Txt {
        visible: !!p.m.counts && (p.m.read || []).length === 0
        dim: true; font.pixelSize: 13; text: i18n("Nothing that needs you right now")
    }
    Repeater {
        model: (p.m.read || []).slice(0, p.max)
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            Hair { visible: index > 0; Layout.bottomMargin: 6 }
            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                Rectangle { Layout.fillHeight: true; implicitWidth: 3; radius: 2; color: glass.catColor.read }
                ColumnLayout {
                    spacing: 1; Layout.fillWidth: true
                    RowLayout {
                        Layout.fillWidth: true
                        Txt { text: modelData.from; font.weight: Font.Medium; Layout.fillWidth: true }
                        Txt { text: modelData.date ? glass.when(modelData.date, root.now) : ""; dim: true; font.pixelSize: 12 }
                    }
                    Txt { text: modelData.subject; dim: true; font.pixelSize: 12; Layout.fillWidth: true }
                    Txt { visible: !!modelData.why; text: modelData.why; color: glass.cyan; font.pixelSize: 11; Layout.fillWidth: true }
                }
            }
        }
    }
    Txt {
        visible: !!p.m.sortError
        text: i18n("Claude sorting paused: %1", p.m.sortError || "")
        dim: true; font.pixelSize: 11; Layout.fillWidth: true; wrapMode: Text.WordWrap; maximumLineCount: 2
    }
}
