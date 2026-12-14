import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_city: city.text
    property string cfg_units
    property alias cfg_icsUrls: ics.text
    property alias cfg_calendarLink: calLink.text
    property alias cfg_imapHost: host.text
    property alias cfg_imapPort: port.value
    property alias cfg_imapUser: user.text
    property alias cfg_imapFolder: folder.text
    property alias cfg_mailLink: mailLink.text
    property alias cfg_mailClaude: mailClaude.checked
    property alias cfg_claudeLimits: limits.checked

    Kirigami.FormLayout {
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Weather (Open-Meteo, no account needed)") }
        QQC2.TextField { id: city; Kirigami.FormData.label: i18n("City:"); placeholderText: i18n("Empty = from your time zone, e.g. Berlin, DE") }
        QQC2.ComboBox {
            Kirigami.FormData.label: i18n("Units:")
            textRole: "text"; valueRole: "value"
            model: [{ text: "°C", value: "celsius" }, { text: "°F", value: "fahrenheit" }]
            Component.onCompleted: currentIndex = indexOfValue(cfg_units)
            onActivated: cfg_units = currentValue
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Calendar") }
        QQC2.TextArea {
            id: ics
            Kirigami.FormData.label: i18n("iCal links (one per line):")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 22
            Layout.preferredHeight: Kirigami.Units.gridUnit * 4
            wrapMode: TextEdit.WrapAnywhere
            placeholderText: "https://calendar.google.com/calendar/ical/…/basic.ics"
        }
        QQC2.Label {
            text: i18n("Google Calendar: Settings → your calendar → Integrate calendar → Secret address in iCal format.")
            opacity: 0.7; wrapMode: Text.WordWrap; Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }
        QQC2.TextField { id: calLink; Kirigami.FormData.label: i18n("Open on click:") }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Mail (IMAP, read-only)") }
        QQC2.TextField { id: host; Kirigami.FormData.label: i18n("Server:") }
        QQC2.SpinBox { id: port; Kirigami.FormData.label: i18n("Port:"); from: 1; to: 65535 }
        QQC2.TextField { id: user; Kirigami.FormData.label: i18n("Account:"); placeholderText: "you@gmail.com" }
        QQC2.TextField { id: folder; Kirigami.FormData.label: i18n("Folders:"); placeholderText: "INBOX, Work" }
        QQC2.TextField { id: mailLink; Kirigami.FormData.label: i18n("Open on click:") }
        QQC2.CheckBox { id: mailClaude; Kirigami.FormData.label: i18n("Sorting:"); text: i18n("Let Claude pick what's worth reading") }
        QQC2.Label {
            text: i18n("Sends each unread mail's sender and subject (never the body) to Claude Haiku once, through your Claude Code login. Off: simple local rules.")
            opacity: 0.7; wrapMode: Text.WordWrap; Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }
        QQC2.Label {
            text: i18n("The password is read from your keyring, never from this config. Save it once in a terminal (for Gmail use an app password):")
            opacity: 0.7; wrapMode: Text.WordWrap; Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }
        QQC2.TextField {
            readOnly: true
            Layout.preferredWidth: Kirigami.Units.gridUnit * 22
            font.family: "monospace"
            text: "secret-tool store --label='Glass Islands mail' service glass-islands-today account " + (user.text || "you@gmail.com")
            onActiveFocusChanged: if (activeFocus) selectAll()
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Claude") }
        QQC2.CheckBox {
            id: limits
            Kirigami.FormData.label: i18n("Plan limits:")
            text: i18n("Show 5-hour and weekly usage")
        }
        QQC2.Label {
            text: i18n("Uses the Claude Code CLI login (~/.claude/.credentials.json) and an unofficial endpoint. Without it the widget shows activity from your local Claude Code logs.")
            opacity: 0.7; wrapMode: Text.WordWrap; Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }
    }
}
