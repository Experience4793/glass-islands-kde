import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid

// A · one small island per widget; add the widget several times for a stack
Island {
    readonly property string card: Plasmoid.configuration.card
    implicitWidth: 330
    WeatherPart { visible: card === "weather" }
    CalendarPart { visible: card === "calendar"; title: i18n("Today · %1", Qt.formatDate(root.now, "ddd d MMM")) }
    MailPart { visible: card === "mail" }
    ClaudePart { visible: card === "claude"; style: "ring" }
}
