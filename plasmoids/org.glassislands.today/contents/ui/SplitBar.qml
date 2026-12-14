import QtQuick
import QtQuick.Layouts

// One bar split by mail category.
RowLayout {
    id: bar
    property var counts: ({})
    readonly property int total: glass.cats.reduce((a, k) => a + (counts[k] || 0), 0)
    Layout.fillWidth: true
    property int thickness: 9
    Layout.preferredHeight: thickness
    spacing: 2
    Repeater {
        model: glass.cats
        Rectangle {
            visible: (bar.counts[modelData] || 0) > 0
            Layout.fillWidth: true
            Layout.preferredWidth: (bar.counts[modelData] || 0) * 100 / Math.max(1, bar.total)
            Layout.fillHeight: true
            radius: 4
            color: glass.catColor[modelData]
        }
    }
}
