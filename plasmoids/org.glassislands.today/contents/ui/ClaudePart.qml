import QtQuick
import QtQuick.Layouts

// style: "ring" (card), "meters" (sidebar/dashboard), "spark" (14-day chart)
Part {
    id: p
    property bool header: true
    property string style: "meters"
    readonly property var c: root.d.claude || ({})
    readonly property var lim: c.limits && c.limits.five_hour ? c.limits : null
    readonly property string limNote: !c.limits ? ""
        : c.limits.setup ? i18n("Plan limits: run “claude” in a terminal and sign in")
        : c.limits.error ? i18n("Plan limits unavailable: %1", c.limits.error) : ""
    readonly property var five: lim && lim.five_hour ? lim.five_hour : null
    readonly property var week: lim && lim.seven_day ? lim.seven_day : null
    readonly property var block: c.block || null
    readonly property var today: c.today || ({})
    readonly property real blockFrac: block ? Math.min(1, (root.now - new Date(block.start)) / (5 * 3600000)) : 0
    link: "https://claude.ai/settings/usage"

    Header {
        visible: p.header
        text: p.style === "spark" ? i18n("Claude Code · last 14 days") : i18n("Claude")
        pill: p.style === "spark" ? i18n("%1 today", glass.tokens(p.today.tokens)) : ""
    }

    // ring
    RowLayout {
        visible: p.style === "ring"
        Layout.fillWidth: true
        spacing: 14
        Ring {
            value: p.five ? p.five.pct / 100 : p.blockFrac
            label: p.five ? p.five.pct + "%" : glass.tokens(p.block ? p.block.tokens : 0)
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            Txt { dim: true; font.pixelSize: 12; text: p.five ? i18n("5-hour window") : i18n("5-hour block") }
            Txt {
                font.weight: Font.DemiBold; Layout.fillWidth: true
                text: p.five ? i18n("resets in %1", glass.until(p.five.resets, root.now))
                      : p.block ? i18n("%1 left", glass.until(p.block.end, root.now)) : i18n("idle")
            }
            Txt {
                dim: true; font.pixelSize: 12; Layout.topMargin: 4; Layout.fillWidth: true
                text: p.week ? i18n("Weekly · %1%", p.week.pct)
                      : i18np("Today · %2 tokens · %1 session", "Today · %2 tokens · %1 sessions", p.today.sessions || 0, glass.tokens(p.today.tokens))
            }
            Meter { visible: !!p.week; value: p.week ? p.week.pct / 100 : 0 }
            Txt { visible: p.limNote !== ""; text: p.limNote; dim: true; font.pixelSize: 11; Layout.fillWidth: true; wrapMode: Text.WordWrap; maximumLineCount: 2 }
        }
    }

    // meters
    ColumnLayout {
        visible: p.style === "meters"
        Layout.fillWidth: true
        spacing: 4
        RowLayout {
            Layout.fillWidth: true
            Txt { dim: true; font.pixelSize: 13; Layout.fillWidth: true; text: p.five ? i18n("5-hour window · resets in %1", glass.until(p.five.resets, root.now)) : p.block ? i18n("5-hour block · %1 left", glass.until(p.block.end, root.now)) : i18n("5-hour block · idle") }
            Txt { font.weight: Font.DemiBold; text: p.five ? p.five.pct + "%" : glass.tokens(p.block ? p.block.tokens : 0) }
        }
        Meter { value: p.five ? p.five.pct / 100 : p.blockFrac }
        RowLayout {
            Layout.fillWidth: true; Layout.topMargin: 4
            Txt { dim: true; font.pixelSize: 13; Layout.fillWidth: true; text: p.week ? i18n("Weekly · resets in %1", glass.until(p.week.resets, root.now)) : i18np("Today · %1 session", "Today · %1 sessions", p.today.sessions || 0) }
            Txt { font.weight: Font.DemiBold; text: p.week ? p.week.pct + "%" : glass.tokens(p.today.tokens) }
        }
        Meter { visible: !!p.week; value: p.week ? p.week.pct / 100 : 0 }
        Spark { visible: !p.week; values: p.c.daily || []; Layout.preferredHeight: 26; Layout.topMargin: 2 }
        Txt { visible: p.limNote !== ""; text: p.limNote; dim: true; font.pixelSize: 11; Layout.fillWidth: true; wrapMode: Text.WordWrap; maximumLineCount: 2; Layout.topMargin: 2 }
    }

    // spark
    Spark { visible: p.style === "spark"; values: p.c.daily || [] }
}
