import QtQuick
import QtQuick.Layouts
import "../theme"
import "../controls"

Rectangle {
    id: card

    required property var store
    property var theme: Theme {}

    implicitHeight: layout.implicitHeight + 32
    radius: theme.radiusCard
    color: theme.bgSurface
    border.width: 1
    border.color: theme.borderSubtle

    ColumnLayout {
        id: layout
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Text {
                Layout.fillWidth: true
                text: "On-Chain Gated Action"
                color: card.theme.textPrimary
                font.family: card.theme.fontFamily
                font.pixelSize: card.theme.fontSizeSubtitle
                font.weight: Font.Bold
            }

            StatusPill {
                text: card.store.onChainUnlocked ? "VERIFIED ON-CHAIN" : (card.store.isSubmittingOnChain ? "SUBMITTING" : "PROOF-ONLY TX")
                accentColor: card.store.onChainUnlocked ? card.theme.statusSuccess : (card.store.isSubmittingOnChain ? card.theme.statusWarning : card.theme.accentBlue)
                theme: card.theme
            }
        }

        Text {
            Layout.fillWidth: true
            text: "Submits your proof to the on-chain nft-gate-verifier actor and records an anonymous GateVerified event carrying the attribution ID. Wallez pays network gas internally without revealing your account address to this app."
            color: card.theme.textSecondary
            font.family: card.theme.fontFamily
            font.pixelSize: card.theme.fontSizeSmall
            wrapMode: Text.WordWrap
        }

        // Live Gate Telemetry
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: telemetryGrid.implicitHeight + 20
            radius: card.theme.radiusSmall
            color: card.theme.bgInsetTrough
            border.width: 1
            border.color: card.theme.borderSubtle

            GridLayout {
                id: telemetryGrid
                anchors.fill: parent
                anchors.margins: 10
                columns: 2
                columnSpacing: 12
                rowSpacing: 6

                Text {
                    text: "Anchor Block: " + (card.store.gateState ? card.store.gateState.anchor_block_id : "-")
                    color: card.theme.textSecondary
                    font.family: card.theme.fontMono
                    font.pixelSize: card.theme.fontSizeTiny
                }

                Text {
                    text: "Ring Size: " + (card.store.gateState ? card.store.gateState.ring_size : "-")
                    color: card.theme.textSecondary
                    font.family: card.theme.fontMono
                    font.pixelSize: card.theme.fontSizeTiny
                }

                Text {
                    text: "Verified Actions: " + (card.store.gateState ? card.store.gateState.verified_action_count : "-")
                    color: card.theme.textPrimary
                    font.family: card.theme.fontMono
                    font.pixelSize: card.theme.fontSizeTiny
                    font.weight: Font.Bold
                }

                Text {
                    text: "Used Nullifiers: " + (card.store.gateState ? card.store.gateState.used_nullifier_count : "-")
                    color: card.theme.textSecondary
                    font.family: card.theme.fontMono
                    font.pixelSize: card.theme.fontSizeTiny
                }
            }
        }

        // Attribution / Submission ID
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            Text {
                text: "Attribution / Submission ID"
                color: card.theme.textSecondary
                font.family: card.theme.fontFamily
                font.pixelSize: card.theme.fontSizeTiny
            }

            TextField {
                Layout.fillWidth: true
                monospace: true
                text: card.store.submissionId
                theme: card.theme
                onTextChanged: card.store.submissionId = text
            }
        }

        Button {
            Layout.fillWidth: true
            isPrimary: true
            text: card.store.isSubmittingOnChain ? "Submitting On-Chain..." : "Submit On-Chain Gated Action"
            enabled: card.store.canSubmitOnChain
            theme: card.theme
            onClicked: card.store.submitOnChainGate()
        }

        Text {
            visible: card.store.onChainStatusText.length > 0
            Layout.fillWidth: true
            text: card.store.onChainStatusText
            color: card.store.onChainUnlocked ? card.theme.statusSuccess : card.theme.textSecondary
            font.family: card.theme.fontFamily
            font.pixelSize: card.theme.fontSizeSmall
            wrapMode: Text.WordWrap
        }

        Text {
            visible: card.store.onChainError.length > 0
            Layout.fillWidth: true
            text: card.store.onChainError
            color: card.theme.statusDanger
            font.family: card.theme.fontMono
            font.pixelSize: card.theme.fontSizeTiny
            wrapMode: Text.WordWrap
        }

        // Confirmation Box
        Rectangle {
            visible: card.store.onChainUnlocked
            Layout.fillWidth: true
            implicitHeight: confirmCol.implicitHeight + 20
            radius: card.theme.radiusSmall
            color: Qt.rgba(0.0, 0.90, 0.46, 0.09)
            border.width: 1
            border.color: card.theme.statusSuccess

            ColumnLayout {
                id: confirmCol
                anchors.fill: parent
                anchors.margins: 10
                spacing: 4

                Text {
                    text: "ON-CHAIN GATED ACTION RECORDED"
                    color: card.theme.statusSuccess
                    font.family: card.theme.fontMono
                    font.pixelSize: card.theme.fontSizeTiny
                    font.weight: Font.Bold
                }

                Text {
                    Layout.fillWidth: true
                    text: "Tx Hash: " + (card.store.onChainTxHash || "-")
                    color: card.theme.textPrimary
                    font.family: card.theme.fontMono
                    font.pixelSize: card.theme.fontSizeTiny
                    elide: Text.ElideMiddle
                }

                Text {
                    visible: card.store.onChainBlockId.length > 0
                    text: "Block: " + card.store.onChainBlockId
                    color: card.theme.textSecondary
                    font.family: card.theme.fontMono
                    font.pixelSize: card.theme.fontSizeTiny
                }

                Text {
                    Layout.fillWidth: true
                    text: "Explorer: https://explorer.testnet.lez.logos.co/"
                    color: card.theme.accentCyan
                    font.family: card.theme.fontMono
                    font.pixelSize: card.theme.fontSizeTiny
                    elide: Text.ElideRight
                }
            }
        }
    }
}
