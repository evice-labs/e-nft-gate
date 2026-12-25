import QtQuick
import QtQuick.Layouts
import "theme"
import "controls"
import "state"
import "views"
import "WallezKit"

Rectangle {
    id: root

    width: 1080
    height: 760
    color: theme.bgCanvas

    property int activeVerifyTab: 0 // 0 = Off-Chain, 1 = On-Chain
    readonly property bool isCompact: root.width < 920

    Theme {
        id: theme
    }

    Provider {
        id: wallet
        dappName: "Evice NFT Gate"
        dappIcon: Qt.resolvedUrl("assets/gateLogo.png")
        connectionMode: "proof_only"
        requestedCapabilities: ["NftMembershipProof"]
    }

    GateStore {
        id: store
        provider: wallet
    }

    ConnectModal {
        id: connectModal
        provider: wallet
    }

    Flickable {
        id: scroller
        anchors.fill: parent
        contentWidth: width
        contentHeight: mainCol.implicitHeight + 40
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: mainCol
            x: 20
            y: 20
            width: Math.max(320, scroller.width - 40)
            spacing: theme.spacingLarge

            // HEADER
            RowLayout {
                Layout.fillWidth: true
                spacing: theme.spacingMedium

                Rectangle {
                    Layout.preferredWidth: 36
                    Layout.preferredHeight: 36
                    radius: theme.radiusButton
                    color: "transparent"
                    clip: true

                    Image {
                        anchors.fill: parent
                        source: Qt.resolvedUrl("assets/gateLogo.png")
                        fillMode: Image.PreserveAspectFit
                        mipmap: true
                        smooth: true
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        Layout.fillWidth: true
                        text: "Evice NFT Gate"
                        color: theme.textPrimary
                        font.family: theme.fontFamily
                        font.pixelSize: theme.fontSizeTitle
                        font.weight: Font.Bold
                        elide: Text.ElideRight
                    }

                    Text {
                        Layout.fillWidth: true
                        text: "Private Collection Token-Gating Reference App"
                        color: theme.textSecondary
                        font.family: theme.fontFamily
                        font.pixelSize: theme.fontSizeSmall
                        elide: Text.ElideRight
                    }
                }

                ConnectButton {
                    Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                    provider: wallet
                    connectModal: connectModal
                }
            }

            // LIVE PROOF-ONLY PRIVACY AUDIT BANNER
            PrivacyAuditBanner {
                Layout.fillWidth: true
                provider: wallet
                theme: theme
            }

            // MAIN TWO-COLUMN (OR COMPACT STACKED) WORKFLOW
            GridLayout {
                Layout.fillWidth: true
                columns: root.isCompact ? 1 : 2
                columnSpacing: theme.spacingLarge
                rowSpacing: theme.spacingLarge

                ProofRequestCard {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignTop
                    store: store
                    theme: theme
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignTop
                    spacing: theme.spacingMedium

                    // Tab Switcher
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 40
                        radius: theme.radiusButton
                        color: theme.bgSurface
                        border.width: 1
                        border.color: theme.borderSubtle

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 4
                            spacing: 4

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: theme.radiusSmall
                                color: root.activeVerifyTab === 0 ? theme.accentBlue : "transparent"

                                Text {
                                    anchors.centerIn: parent
                                    text: "2A. Off-Chain Verification"
                                    color: root.activeVerifyTab === 0 ? "#FFFFFF" : theme.textSecondary
                                    font.family: theme.fontFamily
                                    font.pixelSize: theme.fontSizeSmall
                                    font.weight: Font.DemiBold
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.activeVerifyTab = 0
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: theme.radiusSmall
                                color: root.activeVerifyTab === 1 ? theme.accentBlue : "transparent"

                                Text {
                                    anchors.centerIn: parent
                                    text: "2B. On-Chain Gate"
                                    color: root.activeVerifyTab === 1 ? "#FFFFFF" : theme.textSecondary
                                    font.family: theme.fontFamily
                                    font.pixelSize: theme.fontSizeSmall
                                    font.weight: Font.DemiBold
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.activeVerifyTab = 1
                                }
                            }
                        }
                    }

                    OffChainVerifyCard {
                        visible: root.activeVerifyTab === 0
                        Layout.fillWidth: true
                        store: store
                        theme: theme
                    }

                    OnChainGateCard {
                        visible: root.activeVerifyTab === 1
                        Layout.fillWidth: true
                        store: store
                        theme: theme
                    }
                }
            }
        }
    }
}
