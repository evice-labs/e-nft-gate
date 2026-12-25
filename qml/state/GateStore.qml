import QtQuick

Item {
    id: store

    required property var provider

    // Configuration inputs
    property string nftProgramId: "DCRRy1brERFcJyHeUXHi84MLrwBB2gxM53kuT9Wxmw6w"
    property string collectionId: ""
    property string gateProgramId: "Public/2F6F336P6Df1WUosDZFnH9kWRmR9U1748zPgSoBFUXrN"
    property string gateAccountId: ""
    property string contextLabel: "evice-nft-gate:members-lounge:v1"
    property int validityBlocks: 1200
    property string submissionId: "c8e4d91a-7b32-4f68-9e14-2a5d8c3f7b01"
    property string standaloneCurrentBlock: ""

    // Gate inspection state
    property bool isInspectingGate: false
    property var gateState: null
    property string gateInspectError: ""

    // Proof generation state
    property bool isRequestingProof: false
    property string proofStatusText: "Connect in Proof-Only mode to request a private membership proof."
    property string proofError: ""
    property string activeProofRequestId: ""
    property var proofBundle: null
    property string proofJson: ""
    property string proofBorshHex: ""

    // Off-chain verification state (runs locally in app code, zero tx, zero server)
    property bool isVerifyingOffChain: false
    property var offChainOutcome: null
    property bool offChainUnlocked: false
    property var localUsedNullifiers: []
    property var localRevokedEpochTags: []

    // On-chain verification state (ProofOnly submission via Wallez internal fee payer)
    property bool isSubmittingOnChain: false
    property string activeGateRequestId: ""
    property string onChainStatusText: ""
    property string onChainError: ""
    property string onChainTxHash: ""
    property string onChainBlockId: ""
    property bool onChainUnlocked: false

    readonly property bool hasProof: proofJson.length > 0 && proofBundle !== null
    readonly property bool canRequestProof: !!(provider && provider.isConnected && provider.isProofOnly && collectionId.trim().length > 0 && contextLabel.trim().length > 0 && !isRequestingProof)
    readonly property bool canVerifyOffChain: hasProof && collectionId.trim().length > 0 && contextLabel.trim().length > 0 && !isVerifyingOffChain
    readonly property bool canSubmitOnChain: !!(provider && provider.isConnected && provider.isProofOnly && hasProof && gateAccountId.trim().length > 0 && submissionId.trim().length > 0 && !isSubmittingOnChain)

    Connections {
        target: store.provider
        function onDisconnected() {
            proofPollTimer.stop();
            gatePollTimer.stop();
            store.isRequestingProof = false;
            store.isSubmittingOnChain = false;
            store.activeProofRequestId = "";
            store.activeGateRequestId = "";
            store.proofStatusText = "Disconnected. Reconnect in Proof-Only mode to request proofs.";
        }
    }

    Timer {
        id: proofPollTimer
        interval: 900
        repeat: true
        onTriggered: {
            if (!store.activeProofRequestId || !store.provider) {
                stop();
                return;
            }
            store.provider.getRequestStatus(store.activeProofRequestId, function (res) {
                if (!res || !res.ok) {
                    return;
                }
                var st = String(res.status || "");
                if (st === "pending_approval") {
                    store.proofStatusText = "Waiting for your approval in Wallez...";
                } else if (st === "approved") {
                    store.proofStatusText = "Generating zero-knowledge proof locally...";
                } else if (st === "proof_ready") {
                    proofPollTimer.stop();
                    store.isRequestingProof = false;
                    store.activeProofRequestId = "";
                    store.proofBundle = res.proof || null;
                    store.proofJson = res.bundle_json ? String(res.bundle_json) : (res.proof ? JSON.stringify(res.proof) : "");
                    store.proofBorshHex = (res.proof && res.proof.proof_borsh_hex) ? String(res.proof.proof_borsh_hex) : "";
                    store.proofError = "";
                    store.proofStatusText = "Private proof ready. Zero account access was granted.";
                } else if (st === "rejected" || st === "cancelled" || st === "timed_out" || st === "failed") {
                    proofPollTimer.stop();
                    store.isRequestingProof = false;
                    store.activeProofRequestId = "";
                    store.proofError = res.reason ? String(res.reason) : ("Request " + st + ".");
                    store.proofStatusText = "Proof request did not complete.";
                }
            });
        }
    }

    Timer {
        id: gatePollTimer
        interval: 1000
        repeat: true
        onTriggered: {
            if (!store.activeGateRequestId || !store.provider) {
                stop();
                return;
            }
            store.provider.getRequestStatus(store.activeGateRequestId, function (res) {
                if (!res || !res.ok) {
                    return;
                }
                var st = String(res.status || "");
                if (st === "pending_approval") {
                    store.onChainStatusText = "Waiting for your approval in Wallez...";
                } else if (st === "approved") {
                    store.onChainStatusText = "Submitting verified proof transaction on-chain...";
                } else if (st === "submitted" || st === "confirmed") {
                    gatePollTimer.stop();
                    store.isSubmittingOnChain = false;
                    store.activeGateRequestId = "";
                    store.onChainTxHash = res.tx_hash ? String(res.tx_hash) : "";
                    store.onChainBlockId = (res.block_id !== undefined && res.block_id !== null) ? String(res.block_id) : "";
                    store.onChainUnlocked = true;
                    store.onChainError = "";
                    store.onChainStatusText = st === "confirmed" ? "Verified and confirmed on-chain!" : "Verified and submitted on-chain!";
                    if (store.gateAccountId.trim().length > 0) {
                        store.inspectGateState();
                    }
                } else if (st === "rejected" || st === "cancelled" || st === "timed_out" || st === "failed") {
                    gatePollTimer.stop();
                    store.isSubmittingOnChain = false;
                    store.activeGateRequestId = "";
                    store.onChainError = res.reason ? String(res.reason) : ("On-chain submission " + st + ".");
                    store.onChainStatusText = "On-chain gate verification did not complete.";
                }
            });
        }
    }

    function inspectGateState() {
        var gateAcc = store.gateAccountId.trim();
        if (!gateAcc) {
            store.gateInspectError = "Enter a Gate Actor Account ID first.";
            return;
        }
        store.isInspectingGate = true;
        store.gateInspectError = "";
        store.provider.getNftGateState(gateAcc, store.gateProgramId.trim(), function (res) {
            store.isInspectingGate = false;
            if (!res || !res.ok) {
                store.gateState = null;
                store.gateInspectError = (res && res.error) ? String(res.error) : "Could not load gate state.";
                return;
            }
            store.gateState = res;
            if (res.collection_id)
                store.collectionId = String(res.collection_id);
            if (res.nft_program_id)
                store.nftProgramId = String(res.nft_program_id);
            if (res.gate_program_id && !store.gateProgramId.trim())
                store.gateProgramId = String(res.gate_program_id);
        });
    }

    function requestProof() {
        if (!store.canRequestProof)
            return;
        store.isRequestingProof = true;
        store.proofError = "";
        store.offChainOutcome = null;
        store.offChainUnlocked = false;
        store.onChainUnlocked = false;
        store.onChainError = "";
        store.proofStatusText = "Sending Proof-Only request to Wallez...";

        var opts = ({});
        if (store.nftProgramId.trim().length > 0)
            opts.nftProgramId = store.nftProgramId.trim();
        if (store.gateAccountId.trim().length > 0)
            opts.gateAccountId = store.gateAccountId.trim();
        if (store.gateProgramId.trim().length > 0)
            opts.gateProgramId = store.gateProgramId.trim();
        if (store.validityBlocks > 0)
            opts.validityBlocks = store.validityBlocks;

        store.provider.requestProofOnly(store.collectionId.trim(), store.contextLabel.trim(), opts, function (res) {
            if (!res || !res.ok || !res.request_id) {
                store.isRequestingProof = false;
                var msg = (res && res.error) ? String(res.error) : "Proof request failed.";
                if (res && res.code)
                    msg = "[" + res.code + "] " + msg;
                store.proofError = msg;
                store.proofStatusText = "Proof request failed.";
                return;
            }
            store.activeProofRequestId = String(res.request_id);
            store.proofStatusText = "Waiting for your approval in Wallez...";
            proofPollTimer.restart();
        });
    }

    function verifyOffChain(overrideContext) {
        if (!store.hasProof)
            return;
        var targetCtx = (overrideContext !== undefined && String(overrideContext).length > 0) ? String(overrideContext) : store.contextLabel.trim();
        store.isVerifyingOffChain = true;

        var opts = {
            nft_program_id: store.nftProgramId.trim(),
            used_context_nullifiers_hex: store.localUsedNullifiers.slice(),
            revoked_epoch_tags_hex: store.localRevokedEpochTags.slice()
        };
        if (store.gateAccountId.trim().length > 0) {
            opts.gate_account_id = store.gateAccountId.trim();
            if (store.gateProgramId.trim().length > 0)
                opts.gate_program_id = store.gateProgramId.trim();
        } else if (store.standaloneCurrentBlock.trim().length > 0) {
            var blk = parseInt(store.standaloneCurrentBlock.trim(), 10);
            if (!isNaN(blk) && blk >= 0)
                opts.current_block = blk;
        } else if (store.proofBundle && store.proofBundle.anchor_block_id !== undefined) {
            opts.current_block = Number(store.proofBundle.anchor_block_id) + 1;
        }

        store.provider.verifyMembershipProof(store.proofJson, store.collectionId.trim(), targetCtx, opts, function (res) {
            store.isVerifyingOffChain = false;
            store.offChainOutcome = res || {
                ok: false,
                valid: false,
                code: "VERIFY_ERROR",
                message: "No verification response received."
            };
            if (res && res.ok && res.valid === true) {
                store.offChainUnlocked = true;
                if (res.context_id_hex && res.context_nullifier_hex) {
                    var nextUsed = store.localUsedNullifiers.slice();
                    nextUsed.push([String(res.context_id_hex), String(res.context_nullifier_hex)]);
                    store.localUsedNullifiers = nextUsed;
                }
                if (store.proofBundle && Array.isArray(store.proofBundle.prior_revocation_tags_hex)) {
                    var nextRev = store.localRevokedEpochTags.slice();
                    for (var i = 0; i < store.proofBundle.prior_revocation_tags_hex.length; i++) {
                        var t = String(store.proofBundle.prior_revocation_tags_hex[i]);
                        if (nextRev.indexOf(t) === -1)
                            nextRev.push(t);
                    }
                    store.localRevokedEpochTags = nextRev;
                }
            }
        });
    }

    function clearLocalReplayCache() {
        store.localUsedNullifiers = [];
        store.localRevokedEpochTags = [];
        store.offChainOutcome = null;
        store.offChainUnlocked = false;
    }

    function submitOnChainGate() {
        if (!store.canSubmitOnChain)
            return;
        store.isSubmittingOnChain = true;
        store.onChainError = "";
        store.onChainTxHash = "";
        store.onChainBlockId = "";
        store.onChainStatusText = "Sending proof to gate verifier...";

        var opts = {
            gateProgramId: store.gateProgramId.trim(),
            collectionId: store.collectionId.trim()
        };
        store.provider.submitGateProof(store.gateAccountId.trim(), store.contextLabel.trim(), store.submissionId.trim(), store.proofJson, opts, function (res) {
            if (!res || !res.ok || !res.request_id) {
                store.isSubmittingOnChain = false;
                var msg = (res && res.error) ? String(res.error) : "On-chain submission failed.";
                if (res && res.code)
                    msg = "[" + res.code + "] " + msg;
                store.onChainError = msg;
                store.onChainStatusText = "Submission rejected before broadcast.";
                return;
            }
            store.activeGateRequestId = String(res.request_id);
            store.onChainStatusText = "Waiting for your approval in Wallez...";
            gatePollTimer.restart();
        });
    }
}
