import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// A floating glass island. `flat` = a tile inside a popup (the popup itself is the glass).
Kirigami.ShadowedRectangle {
    id: isl
    property bool flat: false
    property real pad: 16
    default property alias content: col.data
    property alias spacing: col.spacing
    readonly property bool hovered: hh.hovered

    implicitWidth: col.implicitWidth + 2 * pad
    implicitHeight: col.implicitHeight + 2 * pad
    radius: flat ? 14 : 18
    color: flat ? glass.tile : glass.glass
    border.width: flat ? 0 : 1
    border.color: hh.hovered ? glass.hover : glass.rim
    shadow.size: flat ? 0 : 24
    shadow.yOffset: 6
    shadow.color: glass.shadow
    Behavior on border.color { ColorAnimation { duration: 300 } }
    transform: Translate {
        y: hh.hovered && !isl.flat ? -2 : 0
        Behavior on y { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
    }
    HoverHandler { id: hh }

    ColumnLayout {
        id: col
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: isl.pad }
        spacing: 10
    }
}
