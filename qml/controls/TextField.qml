import QtQuick
import "../theme"

Rectangle {
    id: field

    property string text: ""
    property string placeholderText: ""
    property bool monospace: false
    property bool readOnly: false
    property var theme: Theme {}

    implicitHeight: 36
    implicitWidth: 220
    radius: theme.radiusSmall
    color: theme.bgInsetTrough
    border.width: 1
    border.color: input.activeFocus ? theme.borderActive : theme.borderSubtle
    clip: true

    signal editingFinished

    Text {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        verticalAlignment: Text.AlignVCenter
        text: field.placeholderText
        visible: input.text.length === 0
        color: theme.textDisabled
        font.family: field.monospace ? theme.fontMono : theme.fontFamily
        font.pixelSize: theme.fontSizeSmall
        elide: Text.ElideRight
    }

    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        verticalAlignment: Text.AlignVCenter
        text: field.text
        readOnly: field.readOnly
        color: field.readOnly ? theme.textSecondary : theme.textPrimary
        selectionColor: theme.accentBlue
        selectedTextColor: "#FFFFFF"
        font.family: field.monospace ? theme.fontMono : theme.fontFamily
        font.pixelSize: theme.fontSizeSmall
        selectByMouse: true
        clip: true
        onTextChanged: {
            if (field.text !== text)
                field.text = text;
        }
        onEditingFinished: field.editingFinished()
    }

    function forceClearFocus() {
        input.focus = false;
    }
}
