import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property string cfg_layout
    property string cfg_card
    property alias cfg_showGreeting: greet.checked
    property alias cfg_glassOpacity: op.value

    Kirigami.FormLayout {
        QQC2.ComboBox {
            id: layout
            Kirigami.FormData.label: i18n("Layout on the desktop:")
            textRole: "text"; valueRole: "value"
            model: [
                { text: i18n("One tall island (Today sidebar)"), value: "sidebar" },
                { text: i18n("Single card (add the widget again for each card)"), value: "cards" },
                { text: i18n("Bento grid"), value: "bento" },
                { text: i18n("Mail sorter"), value: "mail" },
                { text: i18n("Dashboard"), value: "dashboard" }
            ]
            Component.onCompleted: currentIndex = indexOfValue(cfg_layout)
            onActivated: cfg_layout = currentValue
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: i18n("Card shows:")
            enabled: layout.currentValue === "cards"
            textRole: "text"; valueRole: "value"
            model: [
                { text: i18n("Weather"), value: "weather" },
                { text: i18n("Calendar"), value: "calendar" },
                { text: i18n("Mail"), value: "mail" },
                { text: i18n("Claude"), value: "claude" }
            ]
            Component.onCompleted: currentIndex = indexOfValue(cfg_card)
            onActivated: cfg_card = currentValue
        }
        QQC2.Label {
            text: i18n("In a panel the widget is always a small chip that opens the dashboard.")
            opacity: 0.7; wrapMode: Text.WordWrap; Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }
        QQC2.CheckBox { id: greet; Kirigami.FormData.label: i18n("Sidebar:"); text: i18n("Show greeting and date") }
        RowLayout {
            Kirigami.FormData.label: i18n("Glass opacity:")
            QQC2.Slider { id: op; from: 20; to: 90; stepSize: 1 }
            QQC2.Label { text: op.value + "%" }
        }
    }
}
