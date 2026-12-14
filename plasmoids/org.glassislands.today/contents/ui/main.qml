import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root

    property var d: ({})
    property date now: new Date()
    readonly property var cfg: Plasmoid.configuration
    readonly property bool inPanel: Plasmoid.formFactor === PlasmaCore.Types.Horizontal || Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property string layoutName: inPanel ? "dashboard" : cfg.layout
    readonly property string script: decodeURIComponent(Qt.resolvedUrl("../code/today.py").toString().replace(/^file:\/\//, ""))

    Plasmoid.backgroundHints: inPanel ? PlasmaCore.Types.DefaultBackground : PlasmaCore.Types.NoBackground
    preferredRepresentation: inPanel ? compactRepresentation : fullRepresentation
    toolTipMainText: i18n("Today")
    toolTipSubText: d.weather && d.weather.temp !== undefined ? d.weather.city + " · " + glass.deg(d.weather.temp) + " · " + d.weather.desc : ""

    Glass { id: glass; strength: root.cfg.glassOpacity / 100 }

    function refresh() {
        const req = {
            sections: layoutName === "cards" ? [cfg.card] : layoutName === "mail" ? ["mail"] : ["weather", "calendar", "mail", "claude"],
            city: cfg.city, units: cfg.units, ics: cfg.icsUrls,
            imapHost: cfg.imapHost, imapPort: cfg.imapPort, imapUser: cfg.imapUser, imapFolder: cfg.imapFolder, mailClaude: cfg.mailClaude,
            claudeLimits: cfg.claudeLimits,
        };
        // JSON goes in through a pipe (printf is a shell builtin), so nothing ends up in `ps`.
        const json = JSON.stringify(req).replace(/'/g, "'\\''");
        exe.connectSource("printf '%s' '" + json + "' | python3 -I '" + script.replace(/'/g, "'\\''") + "' # " + Date.now());
    }

    P5Support.DataSource {
        id: exe
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source);
            try {
                root.d = JSON.parse(data.stdout);
            } catch (e) {
                console.warn("glass-islands-today:", data.stderr || e);
            }
        }
    }
    Timer { interval: 60000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.refresh() }
    Timer { interval: 20000; running: true; repeat: true; onTriggered: root.now = new Date() }
    Timer { id: soon; interval: 800; onTriggered: root.refresh() }
    Connections { target: Plasmoid.configuration; function onValueChanged() { soon.restart() } }

    compactRepresentation: Chip {}

    fullRepresentation: Item {
        readonly property Item content: loader.item
        Layout.preferredWidth: content ? content.implicitWidth : 360
        Layout.preferredHeight: content ? content.implicitHeight : 400
        Layout.minimumWidth: content ? Math.min(content.implicitWidth, 300) : 0
        Layout.minimumHeight: content ? content.implicitHeight : 0
        Loader {
            id: loader
            // islands keep their natural height; extra applet space stays clear
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: root.inPanel ? 4 : 0 }
            height: root.inPanel ? parent.height - 8 : (item ? item.implicitHeight : 0)
            source: ({ sidebar: "SidebarLayout.qml", cards: "CardLayout.qml", bento: "BentoLayout.qml", mail: "MailLayout.qml", dashboard: "DashboardLayout.qml" })[root.layoutName] || "SidebarLayout.qml"
        }
    }
}
