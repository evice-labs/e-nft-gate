import QtQuick
import "../theme"

Rectangle {
    id: pill

    property string text: ""
    property color accentColor: theme.textSecondary
    property var theme: Theme {}

    implicitHeight: 22
    implicitWidth: pillLabel.implicitWidth + 16
    radius: theme.radiusPill
    color: Qt.rgba(accentColor.r, accentColor.g, accentColor.b, 0.14)
    border.width: 1
    border.color: Qt.rgba(accentColor.r, accentColor.g, accentColor.b, 0.45)

    Text {
        id: pillLabel
        anchors.centerIn: parent
        text: pill.text
        color: pill.accentColor
        font.family: theme.fontMono
        font.pixelSize: theme.fontSizeTiny
        font.weight: Font.Bold
    }
}
