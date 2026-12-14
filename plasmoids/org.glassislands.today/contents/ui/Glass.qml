import QtQuick
import org.kde.kirigami as Kirigami

// Glass Islands palette. Follows the active colour scheme (light/dark).
Item {
    visible: false
    property real strength: 0.55
    readonly property bool dark: Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.backgroundColor) === Kirigami.ColorUtils.Dark
    readonly property color blue: "#3C7DD9"
    readonly property color blue2: "#5B9BF0"
    readonly property color cyan: dark ? "#4FD1C5" : "#2BB3A6"
    readonly property color ink: dark ? "#E8EEF7" : "#1D2836"
    readonly property color ink2: dark ? "#A9B6C8" : "#55657A"
    readonly property color glass: dark ? Qt.rgba(20/255, 30/255, 48/255, strength) : Qt.rgba(240/255, 245/255, 252/255, Math.min(1, strength + 0.12))
    readonly property color tile: dark ? Qt.rgba(1, 1, 1, 0.07) : Qt.rgba(1, 1, 1, 0.55)
    readonly property color rim: dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(1, 1, 1, 0.75)
    readonly property color hover: Qt.rgba(79/255, 209/255, 197/255, 0.55)
    readonly property color hair: dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.07)
    readonly property color track: dark ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0, 0, 0, 0.08)
    readonly property color shadow: dark ? Qt.rgba(0, 0, 0, 0.38) : Qt.rgba(30/255, 50/255, 80/255, 0.18)
    readonly property var eventColors: [blue, cyan, "#9FB8FF", "#F0A35B", "#E58FB5"]
    readonly property string font: Kirigami.Theme.defaultFont.family
    // mail categories, in display order
    readonly property var cats: ["read", "receipt", "update", "promo", "spam"]
    readonly property var catColor: ({ read: cyan, receipt: "#F0A35B", update: blue2, promo: "#B48CF2", spam: "#E5707E" })
    readonly property var catName: ({ read: i18n("Read these"), receipt: i18n("Receipts"), update: i18n("Updates"), promo: i18n("Promos"), spam: i18n("Spam") })

    function deg(n) { return n === undefined ? "—" : (n < 0 ? "\u2212" + (-n) : "" + n) + "°"; }
    function tokens(n) {
        if (n === undefined || n === null) return "—";
        if (n >= 1e9) return (n / 1e9).toFixed(1) + "B";
        if (n >= 1e6) return (n / 1e6).toFixed(1) + "M";
        if (n >= 1e3) return Math.round(n / 1e3) + "K";
        return "" + n;
    }
    function until(iso, now) {
        if (!iso) return "";
        let m = Math.max(0, Math.round((new Date(iso) - now) / 60000));
        if (m >= 1440) return Math.floor(m / 1440) + "d " + Math.floor((m % 1440) / 60) + "h";
        return (m >= 60 ? Math.floor(m / 60) + "h " : "") + (m % 60) + "m";
    }
    function time(iso) { return Qt.formatTime(new Date(iso), Qt.locale().timeFormat(Locale.ShortFormat)); }
    function when(iso, now) {
        const d = new Date(iso);
        if (d.toDateString() === now.toDateString()) return time(iso);
        if ((now - d) < 6 * 86400000) return Qt.formatDate(d, "ddd");
        return Qt.formatDate(d, "d MMM");
    }
    function dayLabel(iso, now) {
        const d = new Date(iso.length === 10 ? iso + "T00:00:00" : iso);
        const a = new Date(now.getFullYear(), now.getMonth(), now.getDate());
        const b = new Date(d.getFullYear(), d.getMonth(), d.getDate());
        const diff = Math.round((b - a) / 86400000);
        if (diff <= 0) return i18n("Today");
        if (diff === 1) return i18n("Tomorrow");
        if (diff < 7) return Qt.formatDate(d, "dddd");
        return Qt.formatDate(d, "ddd d MMM");
    }
}
