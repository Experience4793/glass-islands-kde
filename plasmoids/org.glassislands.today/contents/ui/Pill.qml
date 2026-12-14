import QtQuick

Rectangle {
    property alias text: t.text
    implicitWidth: t.implicitWidth + 18; implicitHeight: t.implicitHeight + 4
    radius: height / 2
    color: Qt.rgba(79/255, 209/255, 197/255, 0.18)
    Txt { id: t; anchors.centerIn: parent; color: glass.cyan; font.pixelSize: 11; font.weight: Font.DemiBold }
}
