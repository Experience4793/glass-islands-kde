import QtQuick

Item {
    id: ring
    property real value: 0
    property string label: ""
    property real thickness: size * 0.11
    property real size: 74
    implicitWidth: size; implicitHeight: size
    onValueChanged: c.requestPaint()
    Connections { target: glass; function onDarkChanged() { c.requestPaint() } }
    Canvas {
        id: c
        anchors.fill: parent
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const r = (width - ring.thickness) / 2, cx = width / 2, cy = height / 2;
            ctx.lineWidth = ring.thickness;
            ctx.lineCap = "round";
            ctx.strokeStyle = glass.track;
            ctx.beginPath(); ctx.arc(cx, cy, r, 0, 2 * Math.PI); ctx.stroke();
            const v = Math.min(1, Math.max(0, ring.value));
            if (v <= 0) return;
            const g = ctx.createLinearGradient(0, 0, width, height);
            g.addColorStop(0, glass.cyan); g.addColorStop(1, glass.blue);
            ctx.strokeStyle = g;
            ctx.beginPath(); ctx.arc(cx, cy, r, -Math.PI / 2, -Math.PI / 2 + v * 2 * Math.PI); ctx.stroke();
        }
    }
    Txt { anchors.centerIn: parent; text: ring.label; font.pixelSize: ring.size * 0.21; font.weight: Font.DemiBold }
}
