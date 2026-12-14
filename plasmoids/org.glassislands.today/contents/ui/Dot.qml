import QtQuick

Rectangle {
    width: 8; height: 8; radius: 4
    gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: glass.cyan }
        GradientStop { position: 1; color: glass.blue }
    }
}
