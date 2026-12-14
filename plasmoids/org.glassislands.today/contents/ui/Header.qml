import QtQuick
import QtQuick.Layouts

RowLayout {
    id: h
    property string text
    property string pill: ""
    Layout.fillWidth: true
    spacing: 7
    Dot {}
    Txt { text: h.text.toUpperCase(); dim: true; font.pixelSize: 11; font.letterSpacing: 1; Layout.fillWidth: true }
    Pill { visible: h.pill !== ""; text: h.pill }
}
