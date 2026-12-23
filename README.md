# Cardano Plutus VM Benchmark

Reproducible, cross-language benchmark suite for Plutus (UPLC) virtual machine implementations.

Builds 13 VMs from source or released packages inside Docker, runs each VM's benchmark framework, and generates a unified comparison report. [View full results](https://blinklabs-io.github.io/cardano-plutus-vm-benchmark/)

This version is maintained by [Blink Labs](https://blinklabs.io). It continues the [original benchmark by SAIB Inc.](https://github.com/SAIB-Inc/cardano-plutus-vm-benchmark) and tracks the newest code of each VM rather than only its latest stable release (see [Updating VM Versions](#updating-vm-versions)).

## Latest Results (2026-12-22)

> System: Intel Core i7-6700 @ 3.40 GHz, 8 logical cores, 15 GiB RAM, Linux kernel 6.8.0-155-generic
>
> The OpShin rows were measured separately, after the other VMs, on an amd64 host and not on the system above. That host's CPU model, kernel and Python version were not recorded; see each run's `environment.txt`.

Each VM was built from the newest code on its default branch, or its newest published package (see [`versions.csv`](results/2026-12-22/versions.csv)). Each corpus and each tier is ranked separately; lower is better. The [page](https://blinklabs-io.github.io/cardano-plutus-vm-benchmark/) switches between them and lists every program measured.

### Plutus use cases: all 89 programs

#### Full tier: decode and evaluate

| VM | Language | Geo Mean | vs Fastest |
|---|---|---|---|
| **Plutigo CEK (Go)** | Go | 352.85 us | 1.00x |
| **Amaru UPLC CEK (Rust)** | Rust | 362.93 us | 1.03x |
| **Scalus CEK (Scala / JVM)** | Scala / JVM | 438.63 us | 1.24x |
| **Plutuz CEK (Zig)** | Zig | 660.21 us | 1.87x |
| **Chrysalis CEK (C# / .NET)** | C# / .NET | 707.13 us | 2.00x |
| **Chrysalis CEK (C# / .NET AOT)** | C# / .NET AOT | 731.14 us | 2.07x |
| **plutus-core CEK (Haskell / GHC)** | Haskell / GHC | 833.42 us | 2.36x |
| **blaze-plutus CEK (TypeScript / Node V8)** | TypeScript / Node V8 | 2.18 ms | 6.17x |
| **blaze-plutus CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 2.77 ms | 7.86x |
| **Aiken UPLC CEK (Rust)** | Rust | 2.92 ms | 8.28x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 9.62 ms | 27.27x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT)** | TypeScript / Bun AOT | 9.93 ms | 28.14x |
| **opshin CEK (Python / CPython)** | Python / CPython | 161.49 ms | 457.66x |

#### Eval tier: evaluate a decoded program

| VM | Language | Geo Mean | vs Fastest |
|---|---|---|---|
| **llvm-uplc post-JIT execution (C++ / LLVM)** | C++ / LLVM | 162.69 us | 1.00x |
| **Scalus UPLC→JVM JIT (Scala / JVM)** | Scala / JVM | 188.65 us | 1.16x |
| **Amaru UPLC CEK (Rust)** | Rust | 245.37 us | 1.51x |
| **Plutigo CEK (Go)** | Go | 250.72 us | 1.54x |
| **Scalus CEK (Scala / JVM)** | Scala / JVM | 271.10 us | 1.67x |
| **plutus-core CEK (Haskell / GHC)** | Haskell / GHC | 315.27 us | 1.94x |
| **Plutuz CEK (Zig)** | Zig | 452.39 us | 2.78x |
| **Chrysalis CEK (C# / .NET)** | C# / .NET | 502.27 us | 3.09x |
| **Chrysalis CEK (C# / .NET AOT)** | C# / .NET AOT | 527.94 us | 3.25x |
| **Julc CEK (Java / GraalVM)** | Java / GraalVM | 705.95 us | 4.34x |
| **Aiken UPLC CEK (Rust)** | Rust | 791.37 us | 4.86x |
| **blaze-plutus CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 1.70 ms | 10.43x |
| **blaze-plutus CEK (TypeScript / Node V8)** | TypeScript / Node V8 | 1.78 ms | 10.91x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 7.85 ms | 48.24x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT)** | TypeScript / Bun AOT | 8.50 ms | 52.22x |
| **opshin CEK (Python / CPython)** | Python / CPython | 138.04 ms | 848.50x |

*OpShin fails 11 scripts (its `case` accepts only constructors, [OpShin/uplc#55](https://github.com/OpShin/uplc/issues/55)) and Julc fails 11; failures use the slowest successful time for that script in the geometric mean. See [`results/2026-12-22/report.md`](results/2026-12-22/report.md).*

### Mainnet validators: every script of 40 of 522 transactions, seed 1

Ranked per transaction: a VM's time for a transaction is the sum of its times for every script the transaction runs (102 scripts in all). A VM that fails any script fails the transaction.

#### Full tier: decode and evaluate

| VM | Language | Geo Mean | vs Fastest | Failed transactions |
|---|---|---|---|---|
| **Plutigo CEK (Go)** | Go | 339.84 us | 1.00x | 0 |
| **Amaru UPLC CEK (Rust)** | Rust | 340.73 us | 1.00x | 0 |
| **Scalus CEK (Scala / JVM)** | Scala / JVM | 406.70 us | 1.20x | 0 |
| **Chrysalis CEK (C# / .NET)** | C# / .NET | 525.46 us | 1.55x | 0 |
| **Chrysalis CEK (C# / .NET AOT)** | C# / .NET AOT | 541.15 us | 1.59x | 0 |
| **Plutuz CEK (Zig)** | Zig | 848.22 us | 2.50x | 0 |
| **plutus-core CEK (Haskell / GHC)** | Haskell / GHC | 963.57 us | 2.84x | 0 |
| **blaze-plutus CEK (TypeScript / Node V8)** | TypeScript / Node V8 | 1.66 ms | 4.89x | 0 |
| **blaze-plutus CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 2.06 ms | 6.06x | 0 |
| **Aiken UPLC CEK (Rust)** | Rust | 3.87 ms | 11.39x | 0 |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 9.28 ms | 27.31x | 0 |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT)** | TypeScript / Bun AOT | 9.63 ms | 28.33x | 0 |
| **opshin CEK (Python / CPython)** | Python / CPython | 132.97 ms | 391.28x | 1 |

#### Eval tier: evaluate a decoded program

| VM | Language | Geo Mean | vs Fastest | Failed transactions |
|---|---|---|---|---|
| **Scalus UPLC→JVM JIT (Scala / JVM)** | Scala / JVM | 104.66 us | 1.00x | 0 |
| **Scalus CEK (Scala / JVM)** | Scala / JVM | 149.43 us | 1.43x | 0 |
| **Amaru UPLC CEK (Rust)** | Rust | 151.32 us | 1.45x | 0 |
| **plutus-core CEK (Haskell / GHC)** | Haskell / GHC | 158.97 us | 1.52x | 0 |
| **llvm-uplc post-JIT execution (C++ / LLVM)** | C++ / LLVM | 159.43 us | 1.52x | 0 |
| **Plutigo CEK (Go)** | Go | 160.01 us | 1.53x | 0 |
| **Chrysalis CEK (C# / .NET)** | C# / .NET | 250.93 us | 2.40x | 0 |
| **Chrysalis CEK (C# / .NET AOT)** | C# / .NET AOT | 258.90 us | 2.47x | 0 |
| **Aiken UPLC CEK (Rust)** | Rust | 355.69 us | 3.40x | 0 |
| **Julc CEK (Java / GraalVM)** | Java / GraalVM | 374.37 us | 3.58x | 0 |
| **Plutuz CEK (Zig)** | Zig | 523.38 us | 5.00x | 0 |
| **blaze-plutus CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 852.97 us | 8.15x | 0 |
| **blaze-plutus CEK (TypeScript / Node V8)** | TypeScript / Node V8 | 981.89 us | 9.38x | 0 |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT)** | TypeScript / Bun AOT | 6.45 ms | 61.64x | 0 |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 6.54 ms | 62.51x | 0 |
| **opshin CEK (Python / CPython)** | Python / CPython | 89.00 ms | 850.33x | 1 |

*OpShin fails 1 of the 102 scripts, which succeeded on mainnet (a builtin argument whose type has no memory-cost size in OpShin's machine, `NotImplementedError`); a failed transaction uses the slowest successful total for it in the geometric mean. [`results/2026-12-22-mainnet_recent/report.md`](results/2026-12-22-mainnet_recent/report.md) also ranks per script run, and [`corpus.txt`](results/2026-12-22-mainnet_recent/corpus.txt) lists the programs.*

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
| **llvm-uplc** | C++ / LLVM | Custom (`uplcbench`, JSON) | [SeungheonOh/llvm-uplc](https://github.com/SeungheonOh/llvm-uplc) |

## What's Measured

Each VM runs 89 real-world Plutus smart contract scripts (auction, escrow, uniswap, stablecoin, etc.) in two tiers: the **full tier** times flat-decode + evaluate, and the **eval tier** times evaluation of a program decoded before timing. See [METHODOLOGY.md](METHODOLOGY.md#what-is-measured) for what each VM times in each tier.

All VMs use the same canonical `.flat` test data committed in `data/plutus_use_cases/`.

A second corpus, `data/mainnet_recent/`, holds 1360 validator evaluations from recent mainnet transactions. Select it with `BENCH_CORPUS=mainnet_recent`. They come from 522 transactions, and a run samples whole transactions: by default every script of 40 transactions (about 100 programs), selected by `BENCH_SEED` (default `1`). The same seed always selects the same transactions. `BENCH_SAMPLE` sets the number of transactions, and `BENCH_SAMPLE=all` runs every program. Mainnet results are ranked per transaction only when every corpus script for that transaction is present in the run, summing each VM's times across those scripts. Reports also rank per script run (see [METHODOLOGY.md](METHODOLOGY.md#mainnet-corpus)).

## Quick Start

```bash
# Build and run all benchmarks
docker compose up

# Or step by step
docker compose build
docker compose run --rm benchmark

# Run specific VMs only
docker compose run --rm -e BENCH_VMS=chrysalis,amaru-uplc benchmark

# Run on the mainnet corpus instead of plutus_use_cases (40 transactions, seed 1)
docker compose run --rm -e BENCH_CORPUS=mainnet_recent benchmark

# Another seed, a larger sample, or the whole mainnet corpus
docker compose run --rm -e BENCH_CORPUS=mainnet_recent -e BENCH_SEED=7 -e BENCH_SAMPLE=100 benchmark
docker compose run --rm -e BENCH_CORPUS=mainnet_recent -e BENCH_SAMPLE=all benchmark

# Record the host CPU when the container cannot see it (e.g. Docker on macOS)
HOST_CPU="Apple M4 Pro" docker compose run --rm benchmark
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
release. `scripts/update-pins.sh` moves every pin in `.env` forward:

- a VM built from git is pinned to the newest commit on its default branch,
  labelled with its tag when that commit is tagged, otherwise `<branch>@<commit>`;
- a VM used through a package registry (Amaru UPLC on crates.io,
  plutus-machine on npm) is pinned to its newest published version,
  pre-releases included, and its adapter lockfile is regenerated.

Pins stay exact (full commit SHAs and exact package versions), so every run
can be rebuilt from the `.env` committed with it.

```bash
scripts/update-pins.sh
docker compose build --no-cache
docker compose run --rm benchmark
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
.env              # Pinned git SHAs and toolchain versions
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
