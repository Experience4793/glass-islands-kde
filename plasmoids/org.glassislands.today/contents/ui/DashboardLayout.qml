import QtQuick
import QtQuick.Layouts

// D · popup dashboard (opened from the panel chip)
GridLayout {
    columns: 2
    rowSpacing: 12; columnSpacing: 12
    implicitWidth: 640
    ColumnLayout {
        Layout.fillWidth: true; Layout.preferredWidth: 11; Layout.alignment: Qt.AlignTop
        spacing: 12
        Island { flat: true; Layout.fillWidth: true; WeatherPart {} }
        Island { flat: true; Layout.fillWidth: true; MailPart { max: 3 } }
    }
    ColumnLayout {
        Layout.fillWidth: true; Layout.preferredWidth: 10; Layout.alignment: Qt.AlignTop
        spacing: 12
        Island { flat: true; Layout.fillWidth: true; CalendarPart { title: i18n("Coming up"); max: 4 } }
        Island { flat: true; Layout.fillWidth: true; ClaudePart { style: "meters" } }
    }
}
