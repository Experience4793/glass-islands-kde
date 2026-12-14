import QtQuick
import QtQuick.Layouts

Rectangle {
    property real value: 0
    Layout.fillWidth: true
    implicitHeight: 7
    radius: 4
    color: glass.track
    Rectangle {
        width: Math.max(height, parent.width * Math.min(1, Math.max(0, parent.value)))
        height: parent.height; radius: 4
        visible: parent.value > 0
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: glass.cyan }
            GradientStop { position: 1; color: glass.blue }
        }
        Behavior on width { NumberAnimation { duration: 500; easing.type: Easing.OutCubic } }
    }
}
