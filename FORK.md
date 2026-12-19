# DNCoin fork notes

DNCoin (`DNC`) is a fork of rusty-kaspa. Network *type* names remain the usual
`mainnet`, `testnet`, `devnet`, and `simnet`; only the coin identity is changed.

## Consensus changes

| File | Change |
|---|---|
| `consensus/core/src/config/genesis.rs` | Four new genesis blocks with DNCoin coinbase payloads (`dncoin`, `dnctest`, `dncdev`, `dncsim`), recomputed merkle roots/hashes, easy starting difficulty |
| `consensus/core/src/config/params.rs` | All networks run at 1 BPS (`BlockrateParams::new::<1>()`), Crescendo disabled, emission scaled to 1 BPS, no Kaspa DNS seeders |
| `crypto/addresses/src/lib.rs` | Address prefixes: `dnc`, `dnctest`, `dncdev`, `dncsim` |
| `consensus/core/src/network.rs` | DNCoin-specific P2P/RPC ports; network type names unchanged |
| repo/docs | Renamed to DNCoin; ticker DNC |

Ports: mainnet gRPC 26110 / P2P 26111 / Borsh 27110 / JSON 28110 (testnet,
devnet and simnet follow the `+10000` offsets). GHOSTDAG K = 18 for 1 BPS.

Genesis difficulty is ~65,536 on mainnet/testnet/devnet (simnet is easier).
The DAA retargets after the initial 150-block window.

## Verification

```bash
cargo test -p kaspa-consensus-core test_genesis_hashes
cargo test -p kaspa-addresses
cargo check -p kaspad
```

## Running

```bash
cargo build --release -p kaspad
./target/release/kaspad --enable-mainnet-mining --enable-unsynced-mining
```

For development: add `--testnet`, `--devnet`, or `--simnet`. To join peers,
use `--connect=<ip>:26111`.

Mine with a kHeavyHash CPU miner pointed at gRPC port 26110 using a `dnc:`
address, or use the node's `getBlockTemplate`/`submitBlock` RPC.

## Companion projects

These live in separate repositories and are **not** required to run a node,
but are needed for a full public ecosystem:

| Project | Fork needed? | Notes |
|---|---|---|
| [kaspanet/cpuminer](https://github.com/syetynavestioxoto-sudo/dncoin-cpuminer) | Optional | No rusty-kaspa dependency; just use `-p 26110` and a `dnc:` address. Fork only for branding. |
| [supertypo/simply-kaspa-indexer](https://github.com/syetynavestioxoto-sudo/dncoin-indexer) | **Yes** for explorer/API | Rust; pins `kaspa-*` crates to kaspanet/rusty-kaspa v2.1.0. Repoint to this fork and rebuild to understand `dnc` prefixes and DNC ports. |
| [lAmeR1/kaspa-explorer](https://github.com/syetynavestioxoto-sudo/dncoin-explorer) | **Yes** for a branded explorer | React frontend; rebrand to DNCoin and point it at a DNCoin indexer/API. |
| [aspectron/kaspa-ng](https://github.com/syetynavestioxoto-sudo/dncoin-ng) / other wallets | **Yes** for GUI wallets | Tightly coupled to rusty-kaspa via git deps; fork and repoint dependencies to this repo. The built-in `kaspa-cli` wallet already works with `dnc:` addresses. |
| [kaspanet/dnsseeder](https://github.com/syetynavestioxoto-sudo/dncoin-dnsseeder) | Optional | Only needed for public DNS-based peer discovery. |
| [kaspanet/kaspa-python-sdk](https://github.com/kaspanet/kaspa-python-sdk) | Optional | Native bindings to rusty-kaspa; fork if you want a Python SDK for DNCoin. |

The built-in CLI wallet, WASM SDK, gRPC/wRPC APIs, RPC examples, and stratum
bridge are part of this repository and already use the DNCoin address prefix.

## Security warning

Low hashrate means a cheap 51% attack. The easy genesis difficulty is a
bootstrap aid only; the DAA tracks real hashrate after ~150 blocks. A single
ASIC joining the network would dominate and price CPUs out. Treat DNCoin as an
experimental network until hashrate is widely distributed.
