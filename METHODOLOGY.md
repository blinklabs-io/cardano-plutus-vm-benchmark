# Methodology

This benchmark is maintained by [Blink Labs](https://blinklabs.io) and continues the [original benchmark by SAIB Inc.](https://github.com/SAIB-Inc/cardano-plutus-vm-benchmark)

## What is Measured

Results come in two tiers, which are ranked separately:

- **Full tier**: each iteration decodes the whole `.flat` file (the script and its Data arguments) into the VM's term representation and evaluates it. This is the end-to-end cost of evaluating a program from its serialized form.
- **Eval tier**: the program is decoded before timing, and each iteration evaluates it. This is the cost of the evaluator alone.

Both tiers include whatever per-run setup a VM performs for each evaluation (for example, creating a machine). Each VM writes `<vm>.csv` for the full tier and `<vm>-eval.csv` for the eval tier, and `unified.csv` records the tier of every row.

| VM | Full tier | Eval tier |
|---|---|---|
| plutus-core | `validation-flat` (our `harness/haskell/BenchFlat.hs`): decodes and fully forces the program, then evaluates it | upstream `validation` (`BenchCek.hs`) |
| Plutigo | `BenchmarkFlatFiles` (`cek.RunFlat`) | `BenchmarkFlatFilesPrepared`: `cek.PrepareProgram` decodes the program and checks its structure and scopes once before timing, as a node does for a cached script, and each iteration runs `cek.RunPreparedScriptContext` |
| Scalus CEK | `CekJVMBenchmark.bench` | `CekJVMBenchmark.benchEval` |
| Scalus JIT | — | `JITBenchmark.benchJIT`; decoding and JIT compilation are in `@Setup` |
| llvm-uplc | — | `uplcbench --mode compiled`; decoding and JIT compilation are before timing |
| Julc | — | `CekJavaBenchmark.bench`; decoding is in `@Setup`, and each call prepares the program (builtin availability walk and cost model construction) |
| Bean CEK | `BeanCekBenchmark.bench`: decodes and evaluates in each iteration | `BeanCekBenchmark.benchEval`: `UplcFlatDecoder.decode` in `@Setup`, each iteration evaluates `program.term()` |
| Nash UPLC VM | our harness (`harness/nash`): each iteration builds an arena, decodes the `.flat` file with `uplc.flat_decode` (with scope check), compiles it to IR with `uplc.compile_ir` and evaluates it | our harness: decoding and IR compilation happen once before timing; each iteration evaluates the compiled program, after an untimed reset of the arena to its state after decoding |
| Amaru UPLC | our harness | our harness, `PVB_TIER=eval` |
| Aiken UPLC | our harness (`harness/aiken`): flat decode, conversion to named De Bruijn and evaluation, as aiken's own ledger path does | our harness, `PVB_TIER=eval`: each iteration evaluates a clone of the decoded program, made in Criterion's untimed setup |
| Harmonic Labs plutus-machine (Bun, and Bun AOT) | our harness | our harness, `PVB_TIER=eval` |
| opshin | our script | our script, `PVB_TIER=eval` |
| Chrysalis (JIT and AOT) | upstream `DecodeAndEval` | `Eval`, added by `harness/chrysalis/eval-tier.patch` |
| blaze-plutus (Node / V8 and Bun / JavaScriptCore) | upstream bench | `PVB_TIER=eval`, added by `harness/blaze/pvb.patch` |
| Plutuz | upstream bench | `PVB_TIER=eval`, added by `harness/plutuz/eval-tier.patch`; each iteration decodes a fresh program before its timer starts |

Plutigo and plutus-core evaluate every script as a Plutus V3 program, as plutus-core's own `validation` benchmark does.

Where the eval tier reuses one decoded program across iterations and the term representation is mutable (plutus-machine, opshin, blaze-plutus), and for Aiken, whose eval consumes a clone that shares the decoded terms, the harness first checks that evaluation leaves the decoded program unchanged, and records the script as failed if it does not.

Nash's eval tier reuses one arena as well as one compiled program. The reset (`reset_to`) discards the values the previous evaluation added but keeps the capacity of the arena's buffers, so timed evaluations run on memory that the warmup already allocated. This differs from decoding a fresh program for each iteration, as Plutuz's eval tier does, and from Nash's full tier, where each iteration allocates a new arena inside the timer. The harness checks the budget of every iteration, not the decoded constants or the result value.

## VM Versions

The benchmark tracks the newest code of each VM, not only its latest stable release. `scripts/update-pins.sh` pins:

- each VM built from git to the newest commit on its default branch, by full commit SHA. The label is the commit's tag when it is tagged, otherwise `<branch>@<commit>`;
- each VM used through a package registry (Amaru UPLC on crates.io, plutus-machine on npm) to its newest published version, pre-releases included, with its adapter lockfile regenerated;
- the Blood toolchain that builds Nash to the version in the CI workflow of the pinned nash revision, with the SHA-256 of its x86-64 archive.

Each run records the label, commit and toolchain of every VM in `versions.csv`, and the page lists them under **VM Versions & Toolchain**. Other toolchain versions (compilers and runtimes) are updated separately.

## Runtimes

blaze-plutus runs twice, on Node (V8) and on Bun (JavaScriptCore). The Bun row runs `bun --bun run vitest`: vitest's command starts with `#!/usr/bin/env node`, and without `--bun` Bun hands it to Node. `harness/blaze/pvb.patch` makes the benchmark print the runtime that runs it, and each blaze runner fails if it is not the expected one.

plutus-machine runs twice on Bun, from source and as the executable `bun build --compile --bytecode` makes from the same `bench.mjs`. The executable embeds the program, its packages, their precompiled bytecode and the Bun runtime, so it starts without parsing or compiling the JavaScript; JavaScriptCore still tiers hot code up at run time, and the timed loop runs after warmup, so the two rows are expected to differ little in steady state. Each runner checks the `PVB_RUNTIME` line the benchmark prints and fails if the run was not the one it asked for: the source row must report plain `bun`, and the AOT row `bun ... compiled`.

opshin runs on CPython, in the same container and on the same host as the other VMs. OpShin's decoder and machine are recursive, so `scripts/opshin_bench.py` raises the recursion limit to 1,000,000 and runs the whole benchmark, decoding and evaluation, on a thread with a 512 MiB stack; CPython's default limit of 1000 failed 19 of the 89 plutus-use-cases programs and 23 of the 102 mainnet programs for that reason alone. The script prints the exception behind every failed program. With OpShin 1.5.1 every plutus-use-cases program runs; one mainnet program still fails, with a `RuntimeError` from its `IfThenElse` builtin.

## Test Data

89 flat-encoded Plutus smart contract scripts from the `plutus-use-cases` test suite. These are real-world contracts covering:

- Auction, Crowdfunding, Currency, Escrow
- Futures (settle, pay-out, increase-margin)
- Game state machines, Multisig state machines
- Ping-pong, Prism, Pubkey
- Stablecoin, Token account, Uniswap, Vesting

Script sizes range from 3 KB to 13 KB. All VMs use the same canonical copies from `data/plutus_use_cases/`.

### Mainnet corpus

`data/mainnet_recent/` holds 1360 validator evaluations from recent mainnet transactions, selected with `BENCH_CORPUS=mainnet_recent`. They come from plutigo's recent mainnet replay corpus (`replay/testdata/mainnet-2026-11-03-*.json.gz` in plutigo v0.12.1), whose results were checked against cardano-node. Each file is a validator applied to the datum, redeemer and script context it ran with on mainnet, as Data constants, so it is a closed program like the `plutus_use_cases` scripts. All 1360 succeeded on mainnet. Files are named `<transaction id>-<purpose>-<index>.flat` and range from 1 KB to 21 KB.

`tools/mainnet-corpus` regenerates the directory byte for byte:

```bash
cd tools/mainnet-corpus
go run . -out ../../data/mainnet_recent \
    "$(go list -m -f '{{.Dir}}' github.com/blinklabs-io/plutigo)"/replay/testdata/mainnet-2026-11-03-*.json.gz
```

The generator also evaluates every program with plutigo and stops if any fails.

#### Sampling

A full run of every VM over all 1360 programs takes days, so a mainnet run measures a sample. The corpus is every validator run in 150 consecutive mainnet blocks: 1360 script runs from 522 transactions. The ledger validates every script of a transaction together, and many dApps split one transaction's logic across scripts (for example, spend scripts that only check for a staking withdrawal whose script holds the logic), so a sample keeps whole transactions. Each transaction is ranked by the SHA-256 of `<seed>:<transaction id>` and every script of the first `BENCH_SAMPLE` transactions is taken (`scripts/select_corpus.py`); the default is 40 transactions, about 100 programs. The same `BENCH_SEED` (default `1`) always selects the same transactions, on any machine, and every VM in a run measures the same sample. `BENCH_SAMPLE=all` measures the whole corpus. Programs not named after a transaction, such as `plutus_use_cases`, are sampled one by one. Each run lists its programs in `corpus.txt`, and `environment.txt` records the corpus, the programs and transactions selected, the sample size and the seed.

#### Ranking per transaction

Mainnet results are also ranked per transaction. A VM's time for a transaction is the sum of its times for every script the transaction runs, and VMs are ranked by the geometric mean of those totals. Only transactions with every corpus script present in a run are ranked, so partial groups in older runs cannot appear as transaction totals. A VM that fails any script of a transaction fails the transaction, which counts at the slowest competitor's total. The page shows this ranking by default when the run has complete transaction groups, and the ranking per script run beside it; `report.md` has both when complete groups are available. The page shows each corpus's newest run separately, with its sample size, seed and program list. Sampling applies to any corpus; `plutus_use_cases` runs all 89 programs by default.

## Why Native Benchmarks

Each VM uses its own benchmark framework rather than a uniform harness:

| VM | Framework | Warmup | Min Iterations | Time Budget |
|---|---|---|---|---|
| plutus-core | Criterion (Haskell) | Automatic | Automatic | Automatic |
| Chrysalis | BenchmarkDotNet (`--job short`) | 3 iterations | 3 | Auto |
| Amaru UPLC | Repository Criterion.rs adapter | Automatic (warmup phase) | Auto | Auto |
| Aiken UPLC | Repository Criterion.rs adapter | Automatic (warmup phase) | Auto | Auto |
| Harmonic Labs plutus-machine (Bun, Bun AOT) | Repository adapter on Bun | 5 iterations | 50 | 5s |
| Plutigo | Go testing.B | Automatic (b.N scaling) | Auto | 5s |
| blaze-plutus | Vitest bench | Automatic | Auto | Auto |
| Plutuz | Custom | 5 iterations | 50 | 5s |
| opshin-uplc | Custom | 3 iterations | 20 | 2s |
| llvm-uplc | Custom (`uplcbench`) | 5 iterations | 50 | 5s |
| Nash | Custom (`harness/nash`) | 5 iterations | 50 | 5s |
| Scalus, Julc, Bean | JMH (`-wi 1 -i 3 -f 1`) | 1 iteration | 3 | 5s |

Each framework handles warmup, iteration count, and outlier detection using its own proven methodology. Reimplementing this in a uniform harness would be less accurate and harder to maintain.

## Fairness Constraints

- **Same data**: all VMs decode the same 89 `.flat` files
- **Same machine**: all VMs run inside a single Docker container (`ubuntu:24.04`, glibc)
- **Sequential execution**: VMs run one at a time to avoid CPU contention
- **Pinned versions**: every VM is pinned to an exact source revision or package version in `pins.env`, moved to the newest by `scripts/update-pins.sh` (see [VM Versions](#vm-versions))
- **Implementation-owned benchmark paths**: each VM uses its native benchmark when one is published. The Amaru adapter exercises the released crate through the same Criterion loop as its source benchmark. The plutus-machine adapter exercises the exact npm package used by Pebble, on Bun; the runner fails if the benchmark reports another runtime.
- **Amaru release profile**: its adapter is compiled with fat LTO and one codegen unit. Its default V3/PV11 cost model is constructed once per process and cloned for each `Program::eval`, matching the upstream adapter.
- **Bean CEK**: the harness (`harness/bean`) builds `plutus-uplc` from the pinned checkout as a Gradle subproject and runs a fat JMH JAR on the runner's OpenJDK. It evaluates every program as Plutus V3 in restricting mode (`CekMachine.evaluateWithinBudget`) with bean's default variant-E (PV11 PlutusV3) cost model, whose machine and builtin tables are parsed once into static fields; each iteration constructs a fresh `CostModel` against an unbounded ceiling, so no JSON cost-model parsing is timed. Its BLS12-381 and Ed25519 builtins call native libraries through the FFM API (`--enable-native-access=ALL-UNNAMED`): the runner image provides `libsodium` and the `build-bean` stage builds `libblst.so` (supranational/blst v0.3.16, as bean's nix pins do) for them.
- **Nash UPLC VM**: `harness/nash` is a Blood package added to the pinned checkout as a workspace member next to `packages/uplc` and built to a native executable (`blood build --release --opt 3`) with the Blood release that the pinned revision's CI uses, verified against the SHA-256 in `pins.env`. That checksum covers the x86-64 archive only, so an arm64 image contains no Nash driver. The harness evaluates every program as Plutus V3 at protocol version 11 with `CostModel.default_for(.V3, PROTO_VAN_ROSSEM)`, constructed once per process, against an effectively unbounded ceiling, with the default pure-Blood crypto layer (no native libraries). Nash has no JIT and its decoder can be timed, so it appears in both tiers. On all 89 `plutus_use_cases` programs and the 102 programs of the default `mainnet_recent` sample (40 transactions, seed 1), its CPU and memory budgets equal those of plutigo v0.13.6. Before timing, the driver evaluates each program once and prints `RESULT <script> cpu=<n> mem=<n> value=<v>`, or `EVAL_FAIL: <script>: <reason>` when decoding or evaluation fails; every timed iteration must spend the same budget as that reference run, otherwise the script is recorded as failed. Sampling follows Plutuz: 5 warmup evaluations, then iterations until at least 50 are timed and 5 seconds of timed work have elapsed. Nash's mainnet figures in its own README were measured by its authors with a different harness and are not used here.
- **Aiken UPLC**: the harness builds the `uplc` crate of aiken-lang/aiken from source, with the release profile of the Amaru adapter (fat LTO, one codegen unit) and aiken's own `Cargo.lock`. It evaluates each program as Plutus V3 at protocol version 11 with the crate's default V3 cost model for that protocol version, and runs one process per script.

## Unified Output

All results are normalized to a common CSV schema:

```csv
vm,script,mean_ns,median_ns,min_ns,max_ns,stddev_ns,iterations
```

Times are in **nanoseconds**. The summary uses **geometric mean** across all 89 scripts, which is standard for cross-benchmark comparison (it handles the wide range of script complexities without being dominated by outliers).

## Limitations

- **Different statistical methodologies**: each framework computes mean/median/stddev differently. BenchmarkDotNet and Criterion are the most sophisticated; Go bench and the custom frameworks are simpler.
- **Go bench lacks stddev/min/max**: only reports mean ns/op in default output.
- **Unavailable statistics**: `-1` marks a statistic the framework does not provide. Vitest's text output has no median or standard deviation; its RME is retained in the raw log and is not a standard deviation. JMH CSV provides a confidence interval, not median, minimum, maximum, or standard deviation; the raw JMH CSV retains that confidence interval. Rankings use `mean_ns` only.
- **Short BenchmarkDotNet job**: `--job short` takes 3 measurement iterations, so on noisy scripts the Chrysalis 99.9% confidence error can exceed the mean.
- **Short JMH job**: Scalus JIT, Scalus CEK, Julc and Bean use three measurement samples. Scalus JIT's raw 99.9% confidence intervals are wider than the mean for most scripts in the published runs, so its aggregate should be treated as low confidence.
- **JIT compilation**: llvm-uplc and Scalus JIT compile each script before timing, so they appear only in the eval tier. llvm-uplc retains its compilation time as `compile_ns` in the raw JSON.
- **Results before tiers**: runs recorded before tiers were introduced have no `tier` column and are read as the full tier, but their plutus-core, Julc, Scalus JIT and llvm-uplc rows measured evaluation without decoding.
- **blaze-plutus on Bun before the runtime check**: runs recorded before the runtime check ran their "Bun JSC" row with `bun run vitest`, which runs on Node. Those rows measured Node (V8), not JavaScriptCore.
- **Unreleased code**: following each VM's default branch measures code that may change before its next release, including regressions that a release would fix. The label in `versions.csv` says whether a pin is a tagged release.
- **plutus-machine before Bun**: runs recorded before plutus-machine 3.1.0 ran it on Node.js with `process.env` replaced by a plain object, because those versions read `PEBBLE_PROFILE` on every CEK step. Since 3.1.0 reads it once per evaluation, the adapter runs the package unmodified, on Bun.
- **JIT warmup variance**: .NET and Node.js/Bun have JIT compilation, meaning early iterations are slower. Their frameworks account for this, but it's a fundamentally different execution model than ahead-of-time compiled VMs.
- **Memory comparison**: each VM uses different allocators and GC strategies. Memory numbers are not directly comparable across languages.
- **Docker overhead**: container execution adds minimal but non-zero overhead vs bare metal. This affects all VMs equally.

## Reproducing

Anyone with Docker can reproduce results:

```bash
git clone https://github.com/blinklabs-io/cardano-plutus-vm-benchmark.git
cd cardano-plutus-vm-benchmark
docker compose --env-file pins.env up
```

For the most consistent results, run on a dedicated machine with no other workloads.
