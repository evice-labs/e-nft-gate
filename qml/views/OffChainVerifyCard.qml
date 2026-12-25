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
                text: "Off-Chain Verification"
                color: card.theme.textPrimary
                font.family: card.theme.fontFamily
                font.pixelSize: card.theme.fontSizeSubtitle
                font.weight: Font.Bold
            }

            StatusPill {
                text: card.store.offChainOutcome ? (card.store.offChainOutcome.valid ? "VALID" : String(card.store.offChainOutcome.code || "INVALID")) : "NO TX • NO SERVER"
                accentColor: card.store.offChainOutcome ? (card.store.offChainOutcome.valid ? card.theme.statusSuccess : card.theme.statusDanger) : card.theme.accentCyan
                theme: card.theme
            }
        }

        Text {
            Layout.fillWidth: true
            text: "Verifies the proof directly inside application code with no blockchain transaction and no backend server. Re-verifying the same proof records its context nullifier locally and triggers deterministic REPLAY_DETECTED."
            color: card.theme.textSecondary
            font.family: card.theme.fontFamily
            font.pixelSize: card.theme.fontSizeSmall
            wrapMode: Text.WordWrap
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Button {
                Layout.fillWidth: true
                isSuccess: true
                text: card.store.isVerifyingOffChain ? "Verifying..." : "Verify & Unlock Off-Chain"
                enabled: card.store.canVerifyOffChain
                theme: card.theme
                onClicked: card.store.verifyOffChain()
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Button {
                Layout.fillWidth: true
                text: "Test Context Mismatch"
                enabled: card.store.canVerifyOffChain
                theme: card.theme
                onClicked: card.store.verifyOffChain("wrong-context:replay-check")
            }

            Button {
                text: "Reset Replay Set (" + card.store.localUsedNullifiers.length + ")"
                enabled: card.store.localUsedNullifiers.length > 0 || card.store.offChainOutcome !== null
                theme: card.theme
                onClicked: card.store.clearLocalReplayCache()
            }
        }

        // Deterministic Outcome Box
        Rectangle {
            visible: card.store.offChainOutcome !== null
            Layout.fillWidth: true
            implicitHeight: outcomeCol.implicitHeight + 20
            radius: card.theme.radiusSmall
            color: (card.store.offChainOutcome && card.store.offChainOutcome.valid) ? Qt.rgba(0.0, 0.90, 0.46, 0.09) : Qt.rgba(0.94, 0.27, 0.27, 0.10)
            border.width: 1
            border.color: (card.store.offChainOutcome && card.store.offChainOutcome.valid) ? Qt.rgba(0.0, 0.90, 0.46, 0.45) : Qt.rgba(0.94, 0.27, 0.27, 0.45)

            ColumnLayout {
                id: outcomeCol
                anchors.fill: parent
                anchors.margins: 10
                spacing: 6

                Text {
                    Layout.fillWidth: true
                    text: card.store.offChainOutcome ? (String(card.store.offChainOutcome.code || "") + " — " + String(card.store.offChainOutcome.message || "")) : ""
                    color: (card.store.offChainOutcome && card.store.offChainOutcome.valid) ? card.theme.statusSuccess : card.theme.statusDanger
                    font.family: card.theme.fontMono
                    font.pixelSize: card.theme.fontSizeSmall
                    font.weight: Font.Bold
                    wrapMode: Text.WordWrap
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: card.theme.borderSubtle
                }

                Text {
                    text: "What this proves (disclosed)"
                    color: card.theme.textPrimary
                    font.family: card.theme.fontFamily
                    font.pixelSize: card.theme.fontSizeTiny
                    font.weight: Font.Bold
                }

                Text {
                    Layout.fillWidth: true
                    text: card.store.offChainOutcome && card.store.offChainOutcome.discloses ? String(card.store.offChainOutcome.discloses) : "-"
                    color: card.theme.textSecondary
                    font.family: card.theme.fontFamily
                    font.pixelSize: card.theme.fontSizeSmall
                    wrapMode: Text.WordWrap
                }

                Text {
                    text: "What stays private (never revealed)"
                    color: card.theme.statusSuccess
                    font.family: card.theme.fontFamily
                    font.pixelSize: card.theme.fontSizeTiny
                    font.weight: Font.Bold
                }

                Text {
                    Layout.fillWidth: true
                    text: card.store.offChainOutcome && card.store.offChainOutcome.hides ? String(card.store.offChainOutcome.hides) : "-"
                    color: card.theme.textSecondary
                    font.family: card.theme.fontFamily
                    font.pixelSize: card.theme.fontSizeSmall
                    wrapMode: Text.WordWrap
                }
            }
        }

        // Unlocked Off-Chain Gated Chamber
        Rectangle {
            visible: card.store.offChainUnlocked
            Layout.fillWidth: true
            implicitHeight: unlockedCol.implicitHeight + 20
            radius: card.theme.radiusSmall
            color: card.theme.bgInsetTrough
            border.width: 1
            border.color: card.theme.statusSuccess

            ColumnLayout {
                id: unlockedCol
                anchors.fill: parent
                anchors.margins: 10
                spacing: 4

                Text {
                    text: "OFF-CHAIN MEMBERS LOUNGE UNLOCKED"
                    color: card.theme.statusSuccess
                    font.family: card.theme.fontMono
                    font.pixelSize: card.theme.fontSizeTiny
                    font.weight: Font.Bold
                }

                Text {
                    Layout.fillWidth: true
                    text: "Access granted purely via local deterministic verification of your GK-MultiTag proof. Zero transaction fee, zero backend server, zero account address leaked."
                    color: card.theme.textSecondary
                    font.family: card.theme.fontFamily
                    font.pixelSize: card.theme.fontSizeSmall
                    wrapMode: Text.WordWrap
                }
            }
        }
    }
}
