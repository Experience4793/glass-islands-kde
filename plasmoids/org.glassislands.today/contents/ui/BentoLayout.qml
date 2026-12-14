import QtQuick
import QtQuick.Layouts

// C · bento grid
GridLayout {
    columns: 2
    rowSpacing: 12; columnSpacing: 12
    implicitWidth: 560
    Island { Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 1; WeatherPart { forecast: false } }
    Island { Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 1; ClaudePart { style: "ring" } }
    Island { Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 1; MiniMonth {} }
    Island { Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 1; CalendarPart { title: i18n("Up next"); max: 3 } }
    Island { Layout.fillWidth: true; Layout.columnSpan: 2; MailPart { max: 2 } }
    Island { Layout.fillWidth: true; Layout.columnSpan: 2; ClaudePart { style: "spark" } }
}
