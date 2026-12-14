import QtQuick
import QtQuick.Layouts

RowLayout {
    id: s
    property var values: []
    readonly property real peak: Math.max(1, ...(values.length ? values : [1]))
    Layout.fillWidth: true
    Layout.preferredHeight: 32
    spacing: 3
    Repeater {
        model: s.values
        Item {
            Layout.fillWidth: true; Layout.fillHeight: true
            Rectangle {
                anchors.bottom: parent.bottom; width: parent.width
                height: Math.max(2, parent.height * modelData / s.peak)
                radius: 3
                opacity: modelData === 0 ? 0.2 : index === s.values.length - 1 ? 1 : 0.75
                gradient: Gradient {
                    GradientStop { position: 0; color: glass.cyan }
                    GradientStop { position: 1; color: glass.blue }
                }
            }
        }
    }
}
