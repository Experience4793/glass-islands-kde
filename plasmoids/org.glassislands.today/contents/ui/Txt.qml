import QtQuick

Text {
    property bool dim: false
    color: dim ? glass.ink2 : glass.ink
    font.family: glass.font
    font.pixelSize: 14
    elide: Text.ElideRight
    textFormat: Text.PlainText
    maximumLineCount: 1
}
