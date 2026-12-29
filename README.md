## Evice NFT Gate

Reference Logos Basecamp UI module demonstrating **private NFT collection token-gating** using `WallezKit` in standalone `ProofOnly` mode.

Users prove they hold at least one NFT in a collection **without granting account access**, and the app demonstrates both ways a proof is consumed:

1. **Off-Chain Verification** — verifies the `GK-MultiTag` membership proof directly inside application code (`WallezKit.verifyMembershipProof`) with **zero transaction and zero backend server**. Tracks consumed context nullifiers locally to reject replays deterministically (`REPLAY_DETECTED`) and shows what the proof proves versus what remains hidden.
2. **On-Chain Gated Action** — submits the proof to an `nft-gate-verifier` actor on LEZ (`WallezKit.submitGateProof`) carrying an attribution ID (`c8e4d91a-7b32-4f68-9e14-2a5d8c3f7b01`), emits an anonymous `GateVerified` event, and keeps the requesting app strictly isolated from wallet accounts (Wallez pays network gas internally without revealing the fee payer account to this module).

## Privacy Guarantees

- Connects with `connectionMode: "proof_only"` and `requestedCapabilities: ["NftMembershipProof"]`.
- Never calls `listAllAccounts`, `getBalance`, `getNfts`, or `proposeTransfer`.
- Displays a live `PrivacyAuditBanner` confirming `Accounts Visible: 0`, `Wallet Address: Hidden`, and `Balances & NFTs: Blocked`.
- Both off-chain and on-chain checks execute the identical `#![no_std]` `nft-membership-verifier` logic.

## Developer Integration Pattern

```qml
import "WallezKit"

Provider {
    id: wallet
    dappName: "My Gated App"
    connectionMode: "proof_only"
    requestedCapabilities: ["NftMembershipProof"]
}

// 1. Request proof (no account access requested)
wallet.requestProofOnly(collectionId, contextLabel, {
    gateAccountId: gateAccountId,
    validityBlocks: 1200
}, function (res) { /* poll wallet.getRequestStatus(res.request_id) until status === "proof_ready" */ });

// 2A. Verify off-chain (no transaction, no server)
wallet.verifyMembershipProof(proofJson, collectionId, contextLabel, {
    gate_account_id: gateAccountId,
    used_context_nullifiers_hex: localUsedNullifiers
}, function (outcome) { /* outcome.valid, outcome.code, outcome.discloses, outcome.hides */ });

// 2B. Submit on-chain (still ProofOnly)
wallet.submitGateProof(gateAccountId, contextLabel, submissionId, proofJson, {
    gateProgramId: gateProgramId,
    collectionId: collectionId
}, function (res) { /* poll wallet.getRequestStatus(res.request_id) until submitted/confirmed */ });
```

For the full integration guide (including `WallezKit v4.0.0`, live Testnet 0.4 `nft-gate-verifier` at `Public/2F6F336P6Df1WUosDZFnH9kWRmR9U1748zPgSoBFUXrN`, `lez-dispatcher`, and CLI usage), see [developer-integration-guide.md](https://github.com/evice-labs/e-wallet-sdk/blob/main/docs/nft/developer-integration-guide.md).

For pure Rust off-chain verification examples, see `crates/nft-membership/prover/examples/offchain_verify.rs` in `evice-labs/e-wallet-sdk`:

```bash
cargo run --example offchain_verify -p nft-membership-prover
```

## Build & Verify

```bash
nix flake check --impure -L
nix build .#install-portable --impure -L
```

To build against local checkouts of `e-wallet-core` and `wallez-kit`:

```bash
nix flake check \
  --override-input e_wallet_core path:/path/to/e-wallet-core \
  --override-input wallez-kit path:/path/to/wallez-kit \
  --impure -L

nix build .#install-portable \
  --override-input e_wallet_core path:/path/to/e-wallet-core \
  --override-input wallez-kit path:/path/to/wallez-kit \
  --impure -L
```

## License

Dual-licensed under [MIT](LICENSE-MIT) and [Apache-2.0](LICENSE-APACHE).
