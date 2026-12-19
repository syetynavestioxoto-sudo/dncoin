# DNCoin (DNC)

DNCoin is a fair-launch proof-of-work coin forked from
[rusty-kaspa](https://github.com/kaspanet/rusty-kaspa). It keeps Kaspa's
GHOSTDAG block-DAG and kHeavyHash mining, but runs the DAG at **1 block per
second** with an easy starting difficulty so ordinary CPUs can mine from
genesis. The DAA then retargets difficulty to the actual network hashrate.

> Network types (`mainnet`, `testnet`, `devnet`, `simnet`) are unchanged.
> The coin identity — address prefix (`dnc`), ticker (`DNC`), genesis blocks,
> ports, and documentation — is DNCoin-specific.

## Why DNCoin

- **Fast payments:** 1-second blocks, with low fees (a fraction of a cent).
- **Mining:** kHeavyHash PoW; fair launch, no premine. CPU-mineable at bootstrap.
- **Ecosystem:** full node, CLI wallet, WASM SDK, gRPC/wRPC APIs, and RPC tooling
  live in this repository (inherited from rusty-kaspa).
- **Separate network:** distinct address prefixes, genesis hashes, P2P/RPC ports,
  and no Kaspa DNS seeders. DNCoin nodes do not connect to Kaspa nodes.

## Network parameters

| | DNCoin | Kaspa mainnet |
|---|---|---|
| Block rate | 1 BPS (1000 ms) | 10 BPS (100 ms) |
| Address prefix | `dnc` | `kaspa` |
| gRPC / P2P ports | 26110 / 26111 | 16110 / 16111 |
| Crescendo hardfork | disabled | active |
| Genesis | DNCoin-specific | Kaspa-specific |

Full details are in [FORK.md](FORK.md).

## Build

```bash
cargo build --release -p kaspad
```

## Run a mainnet node

```bash
./target/release/kaspad --enable-mainnet-mining --enable-unsynced-mining
```

Use `--testnet`, `--devnet`, or `--simnet` for development networks. RPC is on
port 26110 for mainnet (gRPC).

## Mine

DNCoin uses kHeavyHash. A CPU miner can be pointed at the node's gRPC port:

```bash
# kaspanet/cpuminer or any kHeavyHash CPU miner
kaspa-miner -p 26110 -a dnc:<your-address>
```

Or use the built-in RPC template interface (`getBlockTemplate` /
`submitBlock`).

## Wallets and tools

- **CLI wallet / SDK:** included here (`kaspa-cli`, WASM bindings).
- **CPU miner:** [cpuminer](https://github.com/syetynavestioxoto-sudo/dncoin-cpuminer) works with
  `-p 26110` and a `dnc:` address; a branded fork is optional.
- **GUI wallet:** fork
  [kaspa-ng](https://github.com/syetynavestioxoto-sudo/dncoin-ng) and repoint its
  `kaspa-*` dependencies to this repository.
- **Explorer / indexer:** fork
  [simply-kaspa-indexer](https://github.com/syetynavestioxoto-sudo/dncoin-indexer)
  and a frontend such as [kaspa-explorer](https://github.com/syetynavestioxoto-sudo/dncoin-explorer).
- **Peer discovery:** optional fork of [dnsseeder](https://github.com/syetynavestioxoto-sudo/dncoin-dnsseeder).

See [FORK.md](FORK.md#companion-projects) for details.

## Security note

A young CPU-mined network has a low security budget. The easy genesis difficulty
is only a bootstrap aid; an attacker with more hashrate than the honest network
can reorganize the DAG. Do not use DNCoin for real value until hashrate is
meaningfully distributed.

## Credits and license

DNCoin is a fork of rusty-kaspa by the Kaspa developers and contributors.
The upstream code is distributed under the ISC license; see `LICENSE`.
DNCoin-specific changes are maintained by the DNCoin community.
