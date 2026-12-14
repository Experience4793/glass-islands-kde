import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid

Part {
    id: p
    property bool header: true
    property int max: 3
    readonly property var m: root.d.mail || ({})
    link: Plasmoid.configuration.mailLink

    Header {
        visible: p.header
        text: i18n("Mail")
        pill: p.m.unread !== undefined ? (p.m.unread === 0 ? i18n("all read") : i18np("%1 unread", "%1 unread", p.m.unread)) : ""
    }
    Txt {
        visible: !!p.m.setup || !!p.m.error || p.m.unread === undefined
        dim: true; font.pixelSize: 13; Layout.fillWidth: true
        wrapMode: Text.WordWrap; maximumLineCount: 3
        text: p.m.setup ? i18n("Add your mail account in the widget settings")
              : p.m.error ? p.m.error : i18n("Loading…")
    }
    SplitBar { visible: !!p.m.counts; counts: p.m.counts || ({}); thickness: 6 }
    Txt {
        visible: !!p.m.counts
        dim: true; font.pixelSize: 11; Layout.fillWidth: true
        text: { const c = p.m.counts || {}; return glass.cats.filter(k => (c[k] || 0) > 0).map(k => glass.catName[k] + " " + c[k]).join("  ·  "); }
    }
    Repeater {
        model: (p.m.counts ? (p.m.read || []) : (p.m.items || [])).slice(0, p.max)
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1
            Hair { visible: index > 0; Layout.bottomMargin: 5 }
            Txt { text: modelData.from; font.weight: Font.Medium; Layout.fillWidth: true }
            Txt { text: modelData.subject; dim: true; font.pixelSize: 12; Layout.fillWidth: true }
        }
    }
}
