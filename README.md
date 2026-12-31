# Cardano Plutus VM Benchmark

Reproducible, cross-language benchmark suite for Plutus (UPLC) virtual machine implementations.

Builds 14 VMs from source or released packages inside Docker, runs each VM's benchmark framework, and generates a unified comparison report. [View full results](https://blinklabs-io.github.io/cardano-plutus-vm-benchmark/)

This version is maintained by [Blink Labs](https://blinklabs.io). It continues the [original benchmark by SAIB Inc.](https://github.com/SAIB-Inc/cardano-plutus-vm-benchmark) and tracks the newest code of each VM rather than only its latest stable release (see [Updating VM Versions](#updating-vm-versions)).

## Latest Results (2026-12-30)

> System: Intel Core i7-6700 @ 3.40 GHz, 8 logical cores, 15 GiB RAM, Linux kernel 6.8.0-155-generic. Every VM, OpShin included, ran in the same container on this system.

Each VM was built from the newest code on its default branch, or its newest published package (see [`versions.csv`](results/2026-12-30/versions.csv)). Each corpus and each tier is ranked separately; lower is better. The [page](https://blinklabs-io.github.io/cardano-plutus-vm-benchmark/) switches between them and lists every program measured.

### Plutus use cases: all 89 programs

#### Full tier: decode and evaluate

| VM | Language | Geo Mean | vs Fastest |
|---|---|---|---|
| **Nash UPLC VM (Blood / native)** | Blood / native | 369.03 us | 1.00x |
| **Plutigo CEK (Go)** | Go | 370.00 us | 1.00x |
| **Amaru UPLC CEK (Rust)** | Rust | 383.59 us | 1.04x |
| **Scalus CEK (Scala / JVM)** | Scala / JVM | 464.54 us | 1.26x |
| **Bean CEK (Java / JVM)** | Java / JVM | 594.14 us | 1.61x |
| **Plutuz CEK (Zig)** | Zig | 694.85 us | 1.88x |
| **Chrysalis CEK (C# / .NET)** | C# / .NET | 757.91 us | 2.05x |
| **Chrysalis CEK (C# / .NET AOT)** | C# / .NET AOT | 775.59 us | 2.10x |
| **plutus-core CEK (Haskell / GHC)** | Haskell / GHC | 820.19 us | 2.22x |
| **blaze-plutus CEK (TypeScript / Node V8)** | TypeScript / Node V8 | 2.29 ms | 6.20x |
| **blaze-plutus CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 2.83 ms | 7.68x |
| **Aiken UPLC CEK (Rust)** | Rust | 3.09 ms | 8.38x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 9.87 ms | 26.75x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT)** | TypeScript / Bun AOT | 10.14 ms | 27.47x |
| **opshin CEK (Python / CPython)** | Python / CPython | 237.82 ms | 644.44x |

#### Eval tier: evaluate a decoded program

| VM | Language | Geo Mean | vs Fastest |
|---|---|---|---|
| **llvm-uplc post-JIT execution (C++ / LLVM)** | C++ / LLVM | 173.10 us | 1.00x |
| **Nash UPLC VM (Blood / native)** | Blood / native | 214.60 us | 1.24x |
| **Scalus UPLC→JVM JIT (Scala / JVM)** | Scala / JVM | 222.94 us | 1.29x |
| **Amaru UPLC CEK (Rust)** | Rust | 257.06 us | 1.49x |
| **Plutigo CEK (Go)** | Go | 261.76 us | 1.51x |
| **Scalus CEK (Scala / JVM)** | Scala / JVM | 290.08 us | 1.68x |
| **plutus-core CEK (Haskell / GHC)** | Haskell / GHC | 311.04 us | 1.80x |
| **Bean CEK (Java / JVM)** | Java / JVM | 440.24 us | 2.54x |
| **Plutuz CEK (Zig)** | Zig | 478.25 us | 2.76x |
| **Chrysalis CEK (C# / .NET)** | C# / .NET | 538.91 us | 3.11x |
| **Chrysalis CEK (C# / .NET AOT)** | C# / .NET AOT | 559.75 us | 3.23x |
| **Aiken UPLC CEK (Rust)** | Rust | 833.83 us | 4.82x |
| **Julc CEK (Java / GraalVM)** | Java / GraalVM | 1.09 ms | 6.29x |
| **blaze-plutus CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 1.77 ms | 10.25x |
| **blaze-plutus CEK (TypeScript / Node V8)** | TypeScript / Node V8 | 1.90 ms | 10.95x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 8.63 ms | 49.87x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT)** | TypeScript / Bun AOT | 8.84 ms | 51.06x |
| **opshin CEK (Python / CPython)** | Python / CPython | 211.94 ms | 1224.37x |

*Julc fails 11 scripts in the eval tier (the coop and guardrail programs; its harness reports only `Failure`); failures use the slowest successful time for that script in the geometric mean. OpShin 1.5.1 runs all 89 programs; its full-tier geometric mean is 237.82 ms (233.35 ms with OpShin 1.4.0 in the 2026-12-24 run). Against the 2026-12-24 and 2026-12-25 runs, the geometric means of the 62 VM, tier and corpus pairs present in both range from 0.95x to 1.21x; the VM pins (including Go 1.27.3 to 1.27.5 and the Aiken Rust toolchain 1.97 to 1.101), the OpShin and Julc versions and the host load differed between the runs, and the cause was not isolated. Each ranking is one run. See [`results/2026-12-30/report.md`](results/2026-12-30/report.md).*

### Mainnet validators: every script of 40 of 522 transactions, seed 1

This leg started on 2026-12-31 at 00:41 UTC, after the use-case leg finished; its report carries that date.

Ranked per transaction: a VM's time for a transaction is the sum of its times for every script the transaction runs (102 scripts in all). A VM that fails any script fails the transaction.

#### Full tier: decode and evaluate

| VM | Language | Geo Mean | vs Fastest | Failed transactions |
|---|---|---|---|---|
| **Nash UPLC VM (Blood / native)** | Blood / native | 357.57 us | 1.00x | 0 |
| **Amaru UPLC CEK (Rust)** | Rust | 361.42 us | 1.01x | 0 |
| **Plutigo CEK (Go)** | Go | 364.21 us | 1.02x | 0 |
| **Bean CEK (Java / JVM)** | Java / JVM | 419.67 us | 1.17x | 0 |
| **Scalus CEK (Scala / JVM)** | Scala / JVM | 430.94 us | 1.21x | 0 |
| **Chrysalis CEK (C# / .NET)** | C# / .NET | 568.67 us | 1.59x | 0 |
| **Chrysalis CEK (C# / .NET AOT)** | C# / .NET AOT | 579.91 us | 1.62x | 0 |
| **Plutuz CEK (Zig)** | Zig | 899.49 us | 2.52x | 0 |
| **plutus-core CEK (Haskell / GHC)** | Haskell / GHC | 950.15 us | 2.66x | 0 |
| **blaze-plutus CEK (TypeScript / Node V8)** | TypeScript / Node V8 | 1.74 ms | 4.87x | 0 |
| **blaze-plutus CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 2.10 ms | 5.87x | 0 |
| **Aiken UPLC CEK (Rust)** | Rust | 4.14 ms | 11.58x | 0 |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 10.04 ms | 28.07x | 0 |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT)** | TypeScript / Bun AOT | 10.08 ms | 28.18x | 0 |
| **opshin CEK (Python / CPython)** | Python / CPython | 129.93 ms | 363.37x | 1 |

#### Eval tier: evaluate a decoded program

| VM | Language | Geo Mean | vs Fastest | Failed transactions |
|---|---|---|---|---|
| **Scalus UPLC→JVM JIT (Scala / JVM)** | Scala / JVM | 122.78 us | 1.00x | 0 |
| **Nash UPLC VM (Blood / native)** | Blood / native | 133.23 us | 1.09x | 0 |
| **Scalus CEK (Scala / JVM)** | Scala / JVM | 156.63 us | 1.28x | 0 |
| **plutus-core CEK (Haskell / GHC)** | Haskell / GHC | 158.24 us | 1.29x | 0 |
| **Amaru UPLC CEK (Rust)** | Rust | 159.96 us | 1.30x | 0 |
| **llvm-uplc post-JIT execution (C++ / LLVM)** | C++ / LLVM | 168.65 us | 1.37x | 0 |
| **Plutigo CEK (Go)** | Go | 170.91 us | 1.39x | 0 |
| **Bean CEK (Java / JVM)** | Java / JVM | 211.60 us | 1.72x | 0 |
| **Chrysalis CEK (C# / .NET)** | C# / .NET | 271.42 us | 2.21x | 0 |
| **Chrysalis CEK (C# / .NET AOT)** | C# / .NET AOT | 278.62 us | 2.27x | 0 |
| **Aiken UPLC CEK (Rust)** | Rust | 376.83 us | 3.07x | 0 |
| **Julc CEK (Java / GraalVM)** | Java / GraalVM | 396.45 us | 3.23x | 0 |
| **Plutuz CEK (Zig)** | Zig | 563.94 us | 4.59x | 0 |
| **blaze-plutus CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 897.07 us | 7.31x | 0 |
| **blaze-plutus CEK (TypeScript / Node V8)** | TypeScript / Node V8 | 1.05 ms | 8.57x | 0 |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 6.91 ms | 56.26x | 0 |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT)** | TypeScript / Bun AOT | 7.44 ms | 60.58x | 0 |
| **opshin CEK (Python / CPython)** | Python / CPython | 91.39 ms | 744.34x | 1 |

*OpShin fails 1 of the 102 scripts, which succeeded on mainnet (the harness prints `RuntimeError: Invalid arguments for builtin BuiltInFun.IfThenElse` with a `Constr` among the arguments); a failed transaction uses the slowest successful total for it in the geometric mean. [`results/2026-12-30-mainnet_recent/report.md`](results/2026-12-30-mainnet_recent/report.md) also ranks per script run, and [`corpus.txt`](results/2026-12-30-mainnet_recent/corpus.txt) lists the programs.*

*Full tier: each iteration decodes the whole `.flat` file, including its Data arguments, and evaluates it. Eval tier: the program is decoded before timing; JIT VMs (Scalus JIT, llvm-uplc) and Julc appear here only; Bean appears in both tiers (see [METHODOLOGY.md](METHODOLOGY.md#what-is-measured)). Scalus JIT's three-sample JMH intervals are wide, so its results are low confidence.*

## VMs Benchmarked

| VM | Language | Benchmark Framework | Repository |
|---|---|---|---|
| **plutus-core** | Haskell / GHC | Criterion | [IntersectMBO/plutus](https://github.com/IntersectMBO/plutus) (`plutus-benchmark`) |
| **Amaru UPLC** | Rust | Repository Criterion.rs adapter | [`amaru-uplc`](https://crates.io/crates/amaru-uplc) |
| **Aiken UPLC** | Rust | Repository Criterion.rs adapter | [aiken-lang/aiken](https://github.com/aiken-lang/aiken) (`crates/uplc`) |
| **Harmonic Labs plutus-machine** | TypeScript / Bun | Repository adapter, run on Bun from source and as a bytecode-compiled executable | [`@harmoniclabs/plutus-machine`](https://www.npmjs.com/package/@harmoniclabs/plutus-machine), the evaluator used by Pebble |
| **Plutuz** | Zig | Custom (JSON) | [utxo-company/plutuz](https://github.com/utxo-company/plutuz) |
| **Chrysalis** | C# / .NET | BenchmarkDotNet (JIT + AOT) | [SAIB-Inc/Chrysalis](https://github.com/SAIB-Inc/Chrysalis) |
| **Plutigo** | Go | testing.B | [blinklabs-io/plutigo](https://github.com/blinklabs-io/plutigo) |
| **blaze-plutus** | TypeScript | Vitest bench (Node / V8 and Bun / JavaScriptCore) | [butaneprotocol/blaze-cardano](https://github.com/butaneprotocol/blaze-cardano) |
| **opshin-uplc** | Python | Custom | [OpShin/uplc](https://github.com/OpShin/uplc) |
| **Scalus** | Scala / JVM | JMH | [scalus3/scalus](https://github.com/scalus3/scalus) |
| **Julc** | Java | JMH (CEK) | [bloxbean/julc](https://github.com/bloxbean/julc) |
| **Bean** | Java / JVM | JMH (CEK) | [zw3rk/bean](https://github.com/zw3rk/bean) (`plutus-uplc`) |
| **Nash** | Blood / native (x86-64 images only) | Custom (`harness/nash`, JSON) | [orbistry/nash](https://github.com/orbistry/nash) (`packages/uplc`) |
| **llvm-uplc** | C++ / LLVM | Custom (`uplcbench`, JSON) | [SeungheonOh/llvm-uplc](https://github.com/SeungheonOh/llvm-uplc) |

## What's Measured

Each VM runs 89 real-world Plutus smart contract scripts (auction, escrow, uniswap, stablecoin, etc.) in two tiers: the **full tier** times flat-decode + evaluate, and the **eval tier** times evaluation of a program decoded before timing. See [METHODOLOGY.md](METHODOLOGY.md#what-is-measured) for what each VM times in each tier.

All VMs use the same canonical `.flat` test data committed in `data/plutus_use_cases/`.

A second corpus, `data/mainnet_recent/`, holds 1360 validator evaluations from recent mainnet transactions. Select it with `BENCH_CORPUS=mainnet_recent`. They come from 522 transactions, and a run samples whole transactions: by default every script of 40 transactions (about 100 programs), selected by `BENCH_SEED` (default `1`). The same seed always selects the same transactions. `BENCH_SAMPLE` sets the number of transactions, and `BENCH_SAMPLE=all` runs every program. Mainnet results are ranked per transaction only when every corpus script for that transaction is present in the run, summing each VM's times across those scripts. Reports also rank per script run (see [METHODOLOGY.md](METHODOLOGY.md#mainnet-corpus)).

## Quick Start

The pinned versions live in `pins.env`, which Docker Compose does not load by
name, so every `docker compose` command passes `--env-file pins.env` (`run.sh`
does this for you). Without the flag, for example a plain `docker compose build`,
Compose stops with an error instead of building with empty pins.

```bash
# Build and run all benchmarks
docker compose --env-file pins.env up

# Or step by step
docker compose --env-file pins.env build
docker compose --env-file pins.env run --rm benchmark

# Run specific VMs only
docker compose --env-file pins.env run --rm -e BENCH_VMS=chrysalis,amaru-uplc benchmark

# Run on the mainnet corpus instead of plutus_use_cases (40 transactions, seed 1)
docker compose --env-file pins.env run --rm -e BENCH_CORPUS=mainnet_recent benchmark

# Another seed, a larger sample, or the whole mainnet corpus
docker compose --env-file pins.env run --rm -e BENCH_CORPUS=mainnet_recent -e BENCH_SEED=7 -e BENCH_SAMPLE=100 benchmark
docker compose --env-file pins.env run --rm -e BENCH_CORPUS=mainnet_recent -e BENCH_SAMPLE=all benchmark

# Record the host CPU when the container cannot see it (e.g. Docker on macOS)
HOST_CPU="Apple M4 Pro" docker compose --env-file pins.env run --rm benchmark
```

Results are written to `./results/<date>/`:
- `unified.csv` — all VMs, all scripts, nanosecond precision
- `report.md` — markdown comparison table with geometric means
- `versions.csv` — VM release labels, source commits, and toolchains
- `corpus.txt` — the programs the run measured

The page shows the newest run of each corpus (`python report/generate_report.py --latest results`), with switches for the corpus, the tier and, when complete transaction groups are available, ranking per transaction or per script run. Each corpus view lists the programs it measured and, for a sample, the seed that selected them.
- Per-VM raw output logs

## Updating VM Versions

The benchmark tracks the newest code of each VM, not only its latest stable
release. `scripts/update-pins.sh` moves every pin in `pins.env` forward:

- a VM built from git is pinned to the newest commit on its default branch,
  labelled with its tag when that commit is tagged, otherwise `<branch>@<commit>`;
- a VM used through a package registry (Amaru UPLC on crates.io,
  plutus-machine on npm) is pinned to its newest published version,
  pre-releases included, and its adapter lockfile is regenerated;
- the Blood toolchain that builds Nash is pinned to the version in the CI
  workflow of the pinned nash revision, with the SHA-256 of its x86-64 archive.

Pins stay exact (full commit SHAs and exact package versions), so every run
can be rebuilt from the `pins.env` committed with it.

```bash
scripts/update-pins.sh
docker compose --env-file pins.env build --no-cache
docker compose --env-file pins.env run --rm benchmark
```

Each run records the VM release labels, source commit SHAs, and toolchain
versions in `versions.csv`. The generated page shows this provenance under
**VM Versions & Toolchain**; source revisions link to their exact commits.

## Project Structure

```
data/plutus_use_cases/    # 89 canonical .flat benchmark scripts
data/mainnet_recent/      # 1360 applied mainnet validators (BENCH_CORPUS=mainnet_recent)
tools/mainnet-corpus/     # Generator for data/mainnet_recent
Dockerfile                # Multi-stage: build all VMs, single ubuntu:24.04 runtime
docker-compose.yml        # One-command orchestration
pins.env                  # Pinned git SHAs and toolchain versions
scripts/                  # Per-VM runner scripts, orchestrator, update-pins.sh
parsers/                  # Output normalizers (one per framework)
report/                   # Unified CSV -> markdown report generator
harness/                  # Adapters for Amaru, Aiken and plutus-machine; eval-tier patches and harnesses
results/                  # Git-tracked results, including per-run versions.csv
```

## Methodology

See [METHODOLOGY.md](METHODOLOGY.md) for details on fairness, statistical methodology, and limitations.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## TODO


## License

[MIT](LICENSE)
