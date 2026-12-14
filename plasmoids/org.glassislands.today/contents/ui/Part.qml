import QtQuick
import QtQuick.Layouts

// A section that opens a link when clicked.
ColumnLayout {
    id: part
    property string link: ""
    Layout.fillWidth: true
    spacing: 8
    HoverHandler { cursorShape: part.link ? Qt.PointingHandCursor : Qt.ArrowCursor }
    TapHandler { enabled: part.link !== ""; onTapped: Qt.openUrlExternally(part.link) }
}
