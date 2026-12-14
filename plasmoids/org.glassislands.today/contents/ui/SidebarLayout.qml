import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid

// B · one tall island
Island {
    implicitWidth: 360
    radius: 22
    pad: 20
    spacing: 14
    ColumnLayout {
        visible: Plasmoid.configuration.showGreeting
        spacing: 2
        Layout.fillWidth: true
        Row {
            Txt {
                font.pixelSize: 22; font.weight: Font.Light
                text: {
                    const h = root.now.getHours();
                    return (h < 5 ? i18n("Good night") : h < 12 ? i18n("Good morning") : h < 18 ? i18n("Good afternoon") : i18n("Good evening")) + (root.d.user ? ", " : "");
                }
            }
            Txt { font.pixelSize: 22; font.weight: Font.DemiBold; color: glass.cyan; text: root.d.user || "" }
        }
        Txt { dim: true; font.pixelSize: 13; text: Qt.formatDate(root.now, "dddd, d MMMM") }
    }
    Hair { visible: Plasmoid.configuration.showGreeting }
    WeatherPart { header: false }
    Hair {}
    CalendarPart { max: 3 }
    Hair {}
    MailPart { max: 2 }
    Hair {}
    ClaudePart { style: "meters" }
}
