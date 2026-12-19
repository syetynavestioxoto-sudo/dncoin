# Fair 1 BPS fork (`devnet-1`)

This fork changes the consensus parameters of rusty-kaspa so the chain runs at
**1 block per second** instead of 10, with an easy starting difficulty that
commodity CPUs can mine from genesis. The PoW algorithm (kHeavyHash) is unchanged.

## What changed

| File | Change |
|---|---|
| `consensus/core/src/config/genesis.rs` | Added `HOME_GENESIS`: easy bits `0x1e7fffff`, devnet commitments, new genesis hash |
| `consensus/core/src/config/params.rs` | Added `HOME_PARAMS` and mapped `devnet-1` to it |
| `kaspad/src/args.rs` | `--devnet` now honors `--netsuffix`, so `--devnet --netsuffix=1` selects `devnet-1` |

`HOME_PARAMS` versus upstream devnet/mainnet:

- Block time: **1000 ms** (1 BPS) — `BlockrateParams::new::<1>()`
- GHOSTDAG K = 18, max parents = 10, mergeset limit = 180, finality depth = 43,200, pruning depth = 108,000
- Crescendo 10 BPS hardfork: **disabled** (`ForkActivation::never()`)
- Emission scaled to 1 BPS (`Bps::<1>`), base subsidy 50 KAS/block instead of 5 KAS
- Starting difficulty ~65,536; the DAA retargets after the first 150 blocks
- No DNS seeders — nodes must be connected manually with `--connect`

## Build and run

```bash
cargo build --release -p kaspad

./target/release/kaspad \
  --devnet \
  --netsuffix=1 \
  --enable-unsynced-mining \
  --connect=<peer-ip>:16611
```

RPC stays on the devnet port (16610 gRPC). Mining can be done with a
kHeavyHash CPU miner configured for network `devnet-1`, or via the node's
`submit-block-template` RPC.

## Security warning

A small CPU-mined network has a low security budget: an attacker with more
hashrate than the honest network can reorg the DAG and double-spend. The easy
genesis difficulty is only a bootstrap aid — after ~150 blocks the DAA tracks
actual hashrate. If a single ASIC joins, it will dominate and the DAA will
raise difficulty, pricing CPUs out again. Do not use this chain for real value
until it has meaningful, distributed hashrate.

## Verification

The genesis hash is checked by:

```bash
cargo test -p kaspa-consensus-core test_genesis_hashes
```
