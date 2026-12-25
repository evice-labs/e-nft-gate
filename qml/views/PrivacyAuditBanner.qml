import QtQuick
import QtQuick.Layouts
import "../theme"
import "../controls"

Rectangle {
    id: banner

    required property var provider
    property var theme: Theme {}

    readonly property bool isolated: !!(provider && provider.isConnected && provider.isProofOnly)
    readonly property color accent: isolated ? theme.statusSuccess : (provider && provider.isConnected ? theme.statusWarning : theme.textMuted)

    implicitHeight: contentCol.implicitHeight + 20
    radius: theme.radiusCard
    color: Qt.rgba(accent.r, accent.g, accent.b, 0.08)
    border.width: 1
    border.color: Qt.rgba(accent.r, accent.g, accent.b, 0.38)

    ColumnLayout {
        id: contentCol
        anchors.fill: parent
        anchors.margins: 10
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            StatusPill {
                text: banner.isolated ? "PROOF-ONLY ISOLATION ACTIVE" : (banner.provider && banner.provider.isConnected ? "NON-ISOLATED SESSION" : "DISCONNECTED")
                accentColor: banner.accent
                theme: banner.theme
            }

            Text {
                Layout.fillWidth: true
                text: banner.isolated ? "No account access was requested or granted." : "Connect with Wallez to verify membership without sharing wallet accounts."
                color: banner.theme.textSecondary
                font.family: banner.theme.fontFamily
                font.pixelSize: banner.theme.fontSizeSmall
                elide: Text.ElideRight
            }
        }

        GridLayout {
            Layout.fillWidth: true
            columns: width < 560 ? 2 : 4
            columnSpacing: 12
            rowSpacing: 6

            Repeater {
                model: [
                    {
                        k: "Accounts Visible",
                        v: banner.provider && Array.isArray(banner.provider.accounts) ? String(banner.provider.accounts.length) : "0"
                    },
                    {
                        k: "Wallet Address",
                        v: banner.provider && banner.provider.activeAddress ? "EXPOSED" : "Hidden"
                    },
                    {
                        k: "Balances & NFTs",
                        v: banner.isolated ? "Blocked" : "Not granted"
                    },
                    {
                        k: "Capabilities",
                        v: (banner.provider && Array.isArray(banner.provider.grantedCapabilities) && banner.provider.grantedCapabilities.length > 0) ? banner.provider.grantedCapabilities.join(", ") : "None"
                    }
                ]

                delegate: ColumnLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: modelData.k
                        color: banner.theme.textMuted
                        font.family: banner.theme.fontFamily
                        font.pixelSize: banner.theme.fontSizeTiny
                    }

                    Text {
                        Layout.fillWidth: true
                        text: modelData.v
                        color: banner.theme.textPrimary
                        font.family: banner.theme.fontMono
                        font.pixelSize: banner.theme.fontSizeSmall
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }
}
