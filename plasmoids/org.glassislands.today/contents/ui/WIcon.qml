import QtQuick
import org.kde.kirigami as Kirigami

Kirigami.Icon {
    property string name: "cloud"
    source: Qt.resolvedUrl("../icons/" + (name || "cloud") + ".svg")
    isMask: true
    color: glass.ink
    implicitWidth: 48; implicitHeight: 48
}
