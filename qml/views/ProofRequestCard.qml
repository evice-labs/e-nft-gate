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
                text: "1. Request Private Proof"
                color: card.theme.textPrimary
                font.family: card.theme.fontFamily
                font.pixelSize: card.theme.fontSizeSubtitle
                font.weight: Font.Bold
            }

            StatusPill {
                text: card.store.hasProof ? "PROOF READY" : (card.store.isRequestingProof ? "PENDING" : "STEP 1")
                accentColor: card.store.hasProof ? card.theme.statusSuccess : (card.store.isRequestingProof ? card.theme.statusWarning : card.theme.accentBlue)
                theme: card.theme
            }
        }

        Text {
            Layout.fillWidth: true
            text: "Optionally inspect a live on-chain gate actor to auto-fill its collection ID and anonymity ring, then ask Wallez for a zero-knowledge membership proof."
            color: card.theme.textSecondary
            font.family: card.theme.fontFamily
            font.pixelSize: card.theme.fontSizeSmall
            wrapMode: Text.WordWrap
        }

        // Gate Account (optional auto-fill)
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            Text {
                text: "Gate Actor Account (Optional for Off-Chain)"
                color: card.theme.textSecondary
                font.family: card.theme.fontFamily
                font.pixelSize: card.theme.fontSizeTiny
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                TextField {
                    id: gateAccField
                    Layout.fillWidth: true
                    monospace: true
                    placeholderText: "Public/... gate actor account ID"
                    text: card.store.gateAccountId
                    theme: card.theme
                    onTextChanged: card.store.gateAccountId = text
                }

                Button {
                    text: card.store.isInspectingGate ? "Loading..." : "Inspect"
                    enabled: !card.store.isInspectingGate && card.store.gateAccountId.trim().length > 0
                    theme: card.theme
                    onClicked: card.store.inspectGateState()
                }
            }

            Text {
                visible: card.store.gateInspectError.length > 0
                Layout.fillWidth: true
                text: card.store.gateInspectError
                color: card.theme.statusDanger
                font.family: card.theme.fontFamily
                font.pixelSize: card.theme.fontSizeTiny
                wrapMode: Text.WordWrap
            }
        }

        // Collection ID
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            Text {
                text: "Collection Definition ID"
                color: card.theme.textSecondary
                font.family: card.theme.fontFamily
                font.pixelSize: card.theme.fontSizeTiny
            }

            TextField {
                id: colField
                Layout.fillWidth: true
                monospace: true
                placeholderText: "NFT collection definition AccountId"
                text: card.store.collectionId
                theme: card.theme
                onTextChanged: card.store.collectionId = text
            }
        }

        // Gate Program ID override (optional)
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            Text {
                text: "Verifier Program Header (Optional Override)"
                color: card.theme.textSecondary
                font.family: card.theme.fontFamily
                font.pixelSize: card.theme.fontSizeTiny
            }

            TextField {
                id: gateProgField
                Layout.fillWidth: true
                monospace: true
                placeholderText: "Defaults to deployed nft-gate-verifier header"
                text: card.store.gateProgramId
                theme: card.theme
                onTextChanged: card.store.gateProgramId = text
            }
        }

        // Context + Validity Row
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                Text {
                    text: "Gating Context (Replay Scope)"
                    color: card.theme.textSecondary
                    font.family: card.theme.fontFamily
                    font.pixelSize: card.theme.fontSizeTiny
                }

                TextField {
                    id: ctxField
                    Layout.fillWidth: true
                    monospace: true
                    placeholderText: "evice-nft-gate:members-lounge:v1"
                    text: card.store.contextLabel
                    theme: card.theme
                    onTextChanged: card.store.contextLabel = text
                }
            }

            ColumnLayout {
                Layout.preferredWidth: 112
                spacing: 4

                Text {
                    text: "Window (Blocks)"
                    color: card.theme.textSecondary
                    font.family: card.theme.fontFamily
                    font.pixelSize: card.theme.fontSizeTiny
                }

                TextField {
                    id: winField
                    Layout.fillWidth: true
                    monospace: true
                    text: String(card.store.validityBlocks)
                    theme: card.theme
                    onTextChanged: {
                        var n = parseInt(text, 10);
                        if (!isNaN(n) && n > 0)
                            card.store.validityBlocks = n;
                    }
                }
            }
        }

        // Primary Request Button
        Button {
            Layout.fillWidth: true
            isPrimary: true
            text: card.store.isRequestingProof ? "Waiting for Wallez..." : "Request Private Proof"
            enabled: card.store.canRequestProof
            theme: card.theme
            onClicked: card.store.requestProof()
        }

        Text {
            Layout.fillWidth: true
            text: card.store.proofStatusText
            color: card.theme.textSecondary
            font.family: card.theme.fontFamily
            font.pixelSize: card.theme.fontSizeSmall
            wrapMode: Text.WordWrap
        }

        Text {
            visible: card.store.proofError.length > 0
            Layout.fillWidth: true
            text: card.store.proofError
            color: card.theme.statusDanger
            font.family: card.theme.fontMono
            font.pixelSize: card.theme.fontSizeTiny
            wrapMode: Text.WordWrap
        }

        // Generated Proof Telemetry
        Rectangle {
            visible: card.store.hasProof
            Layout.fillWidth: true
            implicitHeight: proofMetaCol.implicitHeight + 20
            radius: card.theme.radiusSmall
            color: card.theme.bgInsetTrough
            border.width: 1
            border.color: card.theme.borderSubtle

            ColumnLayout {
                id: proofMetaCol
                anchors.fill: parent
                anchors.margins: 10
                spacing: 6

                Text {
                    text: "Proof Telemetry (Safe to Share)"
                    color: card.theme.statusSuccess
                    font.family: card.theme.fontFamily
                    font.pixelSize: card.theme.fontSizeSmall
                    font.weight: Font.DemiBold
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    columnSpacing: 12
                    rowSpacing: 4

                    Text {
                        text: "Size: " + (card.store.proofBundle ? (card.store.proofBundle.proof_size_bytes + " B") : "-")
                        color: card.theme.textSecondary
                        font.family: card.theme.fontMono
                        font.pixelSize: card.theme.fontSizeTiny
                    }

                    Text {
                        text: "Proving: " + (card.store.proofBundle && card.store.proofBundle.proving_time_ms !== undefined ? (Number(card.store.proofBundle.proving_time_ms).toFixed(2) + " ms") : "-")
                        color: card.theme.textSecondary
                        font.family: card.theme.fontMono
                        font.pixelSize: card.theme.fontSizeTiny
                    }

                    Text {
                        text: "Ring Size: " + (card.store.proofBundle ? card.store.proofBundle.ring_size : "-")
                        color: card.theme.textSecondary
                        font.family: card.theme.fontMono
                        font.pixelSize: card.theme.fontSizeTiny
                    }

                    Text {
                        text: "Epoch: " + (card.store.proofBundle ? card.store.proofBundle.epoch : "-")
                        color: card.theme.textSecondary
                        font.family: card.theme.fontMono
                        font.pixelSize: card.theme.fontSizeTiny
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: "Valid Window: " + (card.store.proofBundle ? (card.store.proofBundle.anchor_block_id + " .. " + card.store.proofBundle.expires_at_block) : "-")
                    color: card.theme.textSecondary
                    font.family: card.theme.fontMono
                    font.pixelSize: card.theme.fontSizeTiny
                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true
                    text: "Nullifier: " + (card.store.proofBundle && card.store.proofBundle.context_nullifier_hex ? card.store.proofBundle.context_nullifier_hex : "-")
                    color: card.theme.textMuted
                    font.family: card.theme.fontMono
                    font.pixelSize: card.theme.fontSizeTiny
                    elide: Text.ElideMiddle
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Button {
                        Layout.fillWidth: true
                        text: "Copy Proof JSON"
                        theme: card.theme
                        onClicked: {
                            clipHelper.text = card.store.proofJson;
                            clipHelper.selectAll();
                            clipHelper.copy();
                        }
                    }

                    Button {
                        Layout.fillWidth: true
                        text: "Copy Borsh Hex"
                        theme: card.theme
                        onClicked: {
                            clipHelper.text = card.store.proofBorshHex;
                            clipHelper.selectAll();
                            clipHelper.copy();
                        }
                    }
                }
            }
        }
    }

    TextEdit {
        id: clipHelper
        visible: false
    }
}
