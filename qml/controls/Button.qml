import QtQuick
import "../theme"

Rectangle {
    id: btn

    property string text: ""
    property bool isPrimary: false
    property bool isSuccess: false
    property bool isDestructive: false
    property bool enabled: true
    property var theme: Theme {}

    signal clicked

    implicitHeight: 36
    implicitWidth: label.implicitWidth + 28
    radius: theme.radiusButton
    opacity: btn.enabled ? 1.0 : 0.45

    color: {
        if (!btn.enabled)
            return theme.bgSurfaceElevated;
        if (btn.isDestructive)
            return mouse.pressed ? "#7F1D1D" : (mouse.containsMouse ? "#DC2626" : "#991B1B");
        if (btn.isSuccess)
            return mouse.pressed ? "#059669" : (mouse.containsMouse ? "#10B981" : "#047857");
        if (btn.isPrimary)
            return mouse.pressed ? theme.accentBluePressed : (mouse.containsMouse ? theme.accentBlueHover : theme.accentBlue);
        return mouse.pressed ? "#222222" : (mouse.containsMouse ? "#3A3A3A" : theme.bgSurfaceElevated);
    }

    border.width: (btn.isPrimary || btn.isSuccess || btn.isDestructive) ? 0 : 1
    border.color: mouse.containsMouse ? theme.borderCard : theme.borderSubtle

    Text {
        id: label
        anchors.centerIn: parent
        text: btn.text
        color: btn.isPrimary || btn.isSuccess || btn.isDestructive ? "#FFFFFF" : theme.textPrimary
        font.family: theme.fontFamily
        font.pixelSize: theme.fontSizeSmall
        font.weight: Font.DemiBold
        elide: Text.ElideRight
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: btn.enabled
        hoverEnabled: true
        cursorShape: btn.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: btn.clicked()
    }
}
