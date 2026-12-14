import QtQuick
import QtQuick.Layouts

Part {
    id: p
    property bool header: true
    property bool forecast: true
    property int days: 5
    readonly property var w: root.d.weather || ({})
    readonly property bool ok: w.temp !== undefined
    link: ok ? "https://www.yr.no/en/search?q=" + encodeURIComponent(w.city) : ""

    Header { visible: p.header; text: p.ok ? i18n("Weather · %1", p.w.city) : i18n("Weather") }
    RowLayout {
        Layout.fillWidth: true
        ColumnLayout {
            spacing: 4
            Txt { text: glass.deg(p.w.temp); font.pixelSize: 42; font.weight: Font.Light }
            Txt {
                dim: true; font.pixelSize: 13; Layout.fillWidth: true
                wrapMode: Text.WordWrap; maximumLineCount: 2
                text: p.ok ? (p.forecast ? i18n("%1 · feels %2", p.w.desc, glass.deg(p.w.feels)) : i18n("%1 · H %2 L %3", p.w.desc, glass.deg(p.w.high), glass.deg(p.w.low)))
                           : (p.w.error || i18n("Loading…"))
            }
        }
        Item { Layout.fillWidth: true }
        WIcon { name: p.w.icon || "cloud"; implicitWidth: 46; implicitHeight: 46; visible: p.ok }
    }
    RowLayout {
        visible: p.forecast && p.ok
        Layout.fillWidth: true
        spacing: 0
        Repeater {
            model: (p.w.days || []).slice(0, p.days)
            ColumnLayout {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.maximumWidth: Number.POSITIVE_INFINITY
                spacing: 3
                Txt { text: modelData.day; dim: true; font.pixelSize: 12; Layout.alignment: Qt.AlignHCenter }
                WIcon { name: modelData.icon; implicitWidth: 20; implicitHeight: 20; Layout.alignment: Qt.AlignHCenter; color: glass.ink2 }
                Txt { text: glass.deg(modelData.max); font.pixelSize: 13; font.weight: Font.Medium; Layout.alignment: Qt.AlignHCenter }
                Txt { text: glass.deg(modelData.min); dim: true; font.pixelSize: 11; Layout.alignment: Qt.AlignHCenter }
            }
        }
    }
}
