# Cardano Plutus VM Benchmark Results

**Date:** 2026-12-23

**Corpus:** Plutus use cases (`plutus_use_cases`): all 89 programs. The per-script tables list every program measured.

## Environment
```
date: 2026-12-23T03:35:39+00:00
kernel: 6.8.0-155-generic
cpu: Intel(R) Core(TM) i7-6700 CPU @ 3.40GHz (x86_64)
cores: 8
memory: 15Gi
corpus: plutus_use_cases (89 of 89 programs, sample all, seed 1; list in corpus.txt)
opshin: measured separately from the other VMs, after them, on an amd64 host; the fields above describe the host of the other VMs
opshin runtime: CPython 3.14 (build default); CPU model, kernel and exact Python version of the opshin host were not recorded
```

## VM Versions

| VM | Source revision | Toolchain |
|---|---|---|
| plutus-core CEK (Haskell / GHC) | master@ec30ff5 ([ec30ff5](https://github.com/IntersectMBO/plutus/commit/ec30ff5d83cb64ad07e9e83c2e66405887953f80)) | GHC 9.6.4 |
| Scalus UPLC→JVM JIT (Scala / JVM) | master@1e6e432 ([1e6e432](https://github.com/scalus3/scalus/commit/1e6e4326d1fd97cc1defd1fcd682ebfd4b7e1a5f)) | JDK 25 / Scala 3 |
| Scalus CEK (Scala / JVM) | master@1e6e432 ([1e6e432](https://github.com/scalus3/scalus/commit/1e6e4326d1fd97cc1defd1fcd682ebfd4b7e1a5f)) | JDK 25 / Scala 3 |
| Julc CEK (Java / GraalVM) | main@d658219 ([d658219](https://github.com/bloxbean/julc/commit/d6582190499f653394ce82767b6a4e03bf3b572d)) | GraalVM 25.0.2-graal |
| llvm-uplc post-JIT execution (C++ / LLVM) | master@6bcef67 ([6bcef67](https://github.com/SeungheonOh/llvm-uplc/commit/6bcef67ce1995d232327f13d9080fe2f0261a55c)) | LLVM 22.1.0 |
| Amaru UPLC CEK (Rust) | [0.6.0](https://crates.io/crates/amaru-uplc/0.6.0) | rustc nightly-2026-09-04 |
| Aiken UPLC CEK (Rust) | main@932ea64 ([932ea64](https://github.com/aiken-lang/aiken/commit/932ea64bcf6077ae25affa3fedc3c986e1e127e4)) | rustc 1.97 |
| Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | [3.1.0](https://www.npmjs.com/package/@harmoniclabs/plutus-machine/v/3.1.0) | Bun 1.5.0 |
| Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | [3.1.0](https://www.npmjs.com/package/@harmoniclabs/plutus-machine/v/3.1.0) | Bun 1.5.0 compiled with bytecode |
| Plutuz CEK (Zig) | main@33b812d ([33b812d](https://github.com/utxo-company/plutuz/commit/33b812dbcf88f6851286e54cb93a4a443353f94c)) | Zig 0.15.2 |
| Chrysalis CEK (C# / .NET) | v1.7.14-alpha ([7c45d47](https://github.com/SAIB-Inc/Chrysalis/commit/7c45d47c87c63520cea84212dbd01ecc8d372ac3)) | .NET SDK 10.0 |
| Chrysalis CEK (C# / .NET AOT) | v1.7.14-alpha ([7c45d47](https://github.com/SAIB-Inc/Chrysalis/commit/7c45d47c87c63520cea84212dbd01ecc8d372ac3)) | .NET SDK 10.0 |
| Plutigo CEK (Go) | main@41d0934 ([41d0934](https://github.com/blinklabs-io/plutigo/commit/41d09345a40819702836c270ed64824376ea23a4)) | Go 1.27.3 |
| blaze-plutus CEK (TypeScript / Bun JSC) | main@127231b ([127231b](https://github.com/butaneprotocol/blaze-cardano/commit/127231bd78256f2a58f9f3d33fa86b6b027efe00)) | Bun 1.5.0 |
| blaze-plutus CEK (TypeScript / Node V8) | main@127231b ([127231b](https://github.com/butaneprotocol/blaze-cardano/commit/127231bd78256f2a58f9f3d33fa86b6b027efe00)) | Node.js 24 |
| opshin CEK (Python / CPython) | 1.3.3 ([eda2fba](https://github.com/OpShin/uplc/commit/eda2fbaa89c1a2db4ec6c6c1fa5eea2a8b2671d4)) | Python 3.14 |

*Measurement caveats: llvm-uplc and Scalus JIT report execution after JIT compilation; llvm-uplc's per-script compilation time is retained only in the raw JSON. Scalus JIT, Scalus CEK, Julc and Chrysalis use three measurement samples, and their raw framework output should be consulted for uncertainty.*

## Full tier: decode and evaluate

Each iteration decodes the whole .flat file, including its Data arguments, and evaluates it.

### Summary (geometric mean across all scripts)

*Note: VMs that fail or skip a script are assigned the slowest competitor's time for that script.*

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

#### Script Coverage

| VM | Passed | Failed | Missing | Total |
|---|---|---|---|---|
| Plutigo CEK (Go) | 89 | 0 | 0 | 89 |
| Amaru UPLC CEK (Rust) | 89 | 0 | 0 | 89 |
| Scalus CEK (Scala / JVM) | 89 | 0 | 0 | 89 |
| Plutuz CEK (Zig) | 89 | 0 | 0 | 89 |
| Chrysalis CEK (C# / .NET) | 89 | 0 | 0 | 89 |
| Chrysalis CEK (C# / .NET AOT) | 89 | 0 | 0 | 89 |
| plutus-core CEK (Haskell / GHC) | 89 | 0 | 0 | 89 |
| blaze-plutus CEK (TypeScript / Node V8) | 89 | 0 | 0 | 89 |
| blaze-plutus CEK (TypeScript / Bun JSC) | 89 | 0 | 0 | 89 |
| Aiken UPLC CEK (Rust) | 89 | 0 | 0 | 89 |
| Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | 89 | 0 | 0 | 89 |
| Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | 89 | 0 | 0 | 89 |
| opshin CEK (Python / CPython) | 78 | 11 | 0 | 89 |

### Per-Script Results

| Script | plutus-core CEK (Haskell / GHC) | Scalus CEK (Scala / JVM) | Amaru UPLC CEK (Rust) | Aiken UPLC CEK (Rust) | Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | Plutuz CEK (Zig) | Chrysalis CEK (C# / .NET) | Chrysalis CEK (C# / .NET AOT) | Plutigo CEK (Go) | blaze-plutus CEK (TypeScript / Bun JSC) | blaze-plutus CEK (TypeScript / Node V8) | opshin CEK (Python / CPython) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| auction_1-1 | 431.54 us | 214.24 us | 184.89 us | 1.70 ms | 4.26 ms | 4.21 ms | 335.22 us | 324.47 us | 334.27 us | **169.82 us** | 1.23 ms | 1.05 ms | 116.02 ms |
| auction_1-2 | 1.32 ms | 689.59 us | 594.18 us | 4.59 ms | 11.07 ms | 10.16 ms | 1.04 ms | 1.18 ms | 1.24 ms | **575.64 us** | 4.00 ms | 2.91 ms | 391.35 ms |
| auction_1-3 | 1.33 ms | 677.55 us | 584.18 us | 4.55 ms | 11.90 ms | 12.25 ms | 1.02 ms | 1.16 ms | 1.22 ms | **574.95 us** | 3.94 ms | 3.01 ms | 395.58 ms |
| auction_1-4 | 481.39 us | 249.67 us | 212.94 us | 1.81 ms | 7.62 ms | 8.28 ms | 403.78 us | 396.41 us | 406.75 us | **197.46 us** | 1.53 ms | 1.31 ms | 132.29 ms |
| auction_2-1 | 452.62 us | 216.91 us | 183.14 us | 1.71 ms | 5.87 ms | 6.18 ms | 333.52 us | 333.63 us | 333.78 us | **167.93 us** | 1.23 ms | 987.60 us | 110.68 ms |
| auction_2-2 | 1.32 ms | 683.59 us | 590.04 us | 4.58 ms | 11.72 ms | 11.95 ms | 1.05 ms | 1.18 ms | 1.24 ms | **574.07 us** | 3.84 ms | 2.86 ms | 393.70 ms |
| auction_2-3 | 1.52 ms | 806.44 us | 713.52 us | 5.03 ms | 13.88 ms | 14.51 ms | 1.27 ms | 1.50 ms | 1.57 ms | **694.31 us** | 4.70 ms | 3.64 ms | 495.07 ms |
| auction_2-4 | 1.33 ms | 684.23 us | 608.27 us | 4.54 ms | 12.23 ms | 12.45 ms | 1.04 ms | 1.17 ms | 1.22 ms | **563.63 us** | 3.80 ms | 2.92 ms | 404.70 ms |
| auction_2-5 | 482.32 us | 251.22 us | 216.23 us | 1.82 ms | 7.79 ms | 8.32 ms | 399.49 us | 399.39 us | 405.09 us | **196.74 us** | 1.51 ms | 1.21 ms | 132.64 ms |
| coop-1 | 396.66 us | 234.05 us | **168.40 us** | 1.35 ms | 8.47 ms | 8.61 ms | 348.54 us | 382.60 us | 378.20 us | 191.86 us | 1.83 ms | 1.38 ms | FAIL |
| coop-2 | 1.17 ms | 743.21 us | **499.66 us** | 3.22 ms | 26.08 ms | 26.91 ms | 968.34 us | 1.17 ms | 1.17 ms | 586.26 us | 5.58 ms | 4.08 ms | FAIL |
| coop-3 | 2.45 ms | 2.05 ms | **1.29 ms** | 6.58 ms | 34.01 ms | 33.94 ms | 2.54 ms | 3.77 ms | 3.64 ms | 1.64 ms | 14.72 ms | 10.11 ms | FAIL |
| coop-4 | 1.42 ms | 920.22 us | **616.67 us** | 3.78 ms | 23.72 ms | 23.40 ms | 1.20 ms | 1.42 ms | 1.47 ms | 728.43 us | 6.61 ms | 4.91 ms | FAIL |
| coop-5 | 842.08 us | 455.83 us | **329.60 us** | 2.61 ms | 13.19 ms | 13.12 ms | 616.73 us | 680.14 us | 700.40 us | 361.98 us | 3.06 ms | 2.34 ms | FAIL |
| coop-6 | 911.72 us | 645.48 us | **420.00 us** | 2.47 ms | 25.07 ms | 24.70 ms | 919.66 us | 963.37 us | 990.70 us | 513.54 us | 4.87 ms | 3.72 ms | FAIL |
| coop-7 | 529.15 us | 320.54 us | **230.06 us** | 1.65 ms | 12.24 ms | 12.39 ms | 494.71 us | 481.33 us | 493.53 us | 257.04 us | 2.43 ms | 1.88 ms | FAIL |
| crowdfunding-success-1 | 524.34 us | 252.81 us | 207.63 us | 2.05 ms | 7.43 ms | 7.36 ms | 385.87 us | 380.66 us | 390.88 us | **204.07 us** | 1.52 ms | 1.19 ms | 135.60 ms |
| crowdfunding-success-2 | 524.92 us | 253.32 us | 205.20 us | 2.04 ms | 7.59 ms | 7.51 ms | 385.55 us | 381.23 us | 400.76 us | **200.93 us** | 1.51 ms | 1.19 ms | 133.74 ms |
| crowdfunding-success-3 | 524.92 us | 258.10 us | 204.58 us | 2.03 ms | 7.54 ms | 7.20 ms | 385.37 us | 384.55 us | 386.92 us | **200.06 us** | 1.53 ms | 1.19 ms | 136.88 ms |
| currency-1 | 533.37 us | 287.65 us | **238.74 us** | 2.09 ms | 6.10 ms | 6.06 ms | 429.41 us | 484.26 us | 504.32 us | 240.38 us | 1.77 ms | 1.32 ms | 162.53 ms |
| escrow-redeem_1-1 | 745.94 us | 389.74 us | **323.42 us** | 2.79 ms | 9.09 ms | 9.60 ms | 579.50 us | 653.78 us | 667.98 us | 324.71 us | 2.40 ms | 1.84 ms | 214.71 ms |
| escrow-redeem_1-2 | 749.91 us | 394.43 us | 323.90 us | 2.79 ms | 8.72 ms | 9.57 ms | 591.56 us | 662.50 us | 667.67 us | **321.18 us** | 2.40 ms | 1.82 ms | 215.96 ms |
| escrow-redeem_2-1 | 798.67 us | 428.77 us | **354.65 us** | 2.93 ms | 10.24 ms | 11.27 ms | 644.47 us | 733.30 us | 766.55 us | 360.08 us | 2.65 ms | 2.07 ms | 252.46 ms |
| escrow-redeem_2-2 | 802.60 us | 429.48 us | 360.83 us | 2.94 ms | 10.68 ms | 11.09 ms | 644.19 us | 742.86 us | 796.39 us | **359.75 us** | 2.65 ms | 2.07 ms | 244.93 ms |
| escrow-redeem_2-3 | 808.99 us | 430.42 us | **355.44 us** | 2.99 ms | 10.72 ms | 10.93 ms | 652.81 us | 724.11 us | 761.73 us | 360.86 us | 2.75 ms | 2.07 ms | 253.13 ms |
| escrow-refund-1 | 568.84 us | 251.91 us | 197.63 us | 2.35 ms | 5.54 ms | 6.06 ms | 372.71 us | 341.91 us | 350.18 us | **186.30 us** | 1.35 ms | 1.02 ms | 119.65 ms |
| future-increase-margin-1 | 535.88 us | 289.09 us | 238.79 us | 2.07 ms | 6.05 ms | 6.22 ms | 429.58 us | 481.79 us | 502.74 us | **234.22 us** | 1.74 ms | 1.32 ms | 161.65 ms |
| future-increase-margin-2 | 920.58 us | 538.39 us | **443.18 us** | 3.25 ms | 12.79 ms | 13.17 ms | 786.23 us | 953.77 us | 983.83 us | 444.14 us | 3.55 ms | 2.61 ms | 317.45 ms |
| future-increase-margin-3 | 915.17 us | 534.59 us | **436.53 us** | 3.29 ms | 12.76 ms | 12.74 ms | 786.04 us | 947.37 us | 988.87 us | 443.06 us | 3.56 ms | 2.60 ms | 313.75 ms |
| future-increase-margin-4 | 1.40 ms | 639.43 us | 542.21 us | 4.91 ms | 11.20 ms | 11.51 ms | 964.74 us | 1.03 ms | 1.07 ms | **508.98 us** | 3.66 ms | 2.69 ms | 332.35 ms |
| future-increase-margin-5 | 1.75 ms | 893.92 us | 788.37 us | 5.66 ms | 14.65 ms | 15.09 ms | 1.51 ms | 1.55 ms | 1.66 ms | **698.27 us** | 6.35 ms | 6.20 ms | 474.29 ms |
| future-pay-out-1 | 533.86 us | 286.97 us | 241.79 us | 2.09 ms | 5.81 ms | 6.13 ms | 432.24 us | 484.35 us | 501.61 us | **235.46 us** | 1.72 ms | 1.33 ms | 164.67 ms |
| future-pay-out-2 | 921.69 us | 538.29 us | **434.51 us** | 3.28 ms | 12.38 ms | 12.85 ms | 786.77 us | 956.73 us | 987.51 us | 441.48 us | 3.56 ms | 2.60 ms | 316.20 ms |
| future-pay-out-3 | 939.39 us | 542.57 us | **444.52 us** | 3.27 ms | 12.27 ms | 12.82 ms | 807.82 us | 1.00 ms | 982.08 us | 448.27 us | 3.54 ms | 2.60 ms | 325.75 ms |
| future-pay-out-4 | 1.72 ms | 885.47 us | 781.77 us | 5.55 ms | 14.05 ms | 14.97 ms | 1.51 ms | 1.58 ms | 1.66 ms | **687.18 us** | 6.10 ms | 6.08 ms | 469.68 ms |
| future-settle-early-1 | 547.29 us | 286.90 us | 240.79 us | 2.08 ms | 5.96 ms | 6.17 ms | 427.89 us | 491.00 us | 500.02 us | **233.91 us** | 1.76 ms | 1.32 ms | 166.12 ms |
| future-settle-early-2 | 913.41 us | 544.34 us | **438.05 us** | 3.27 ms | 12.14 ms | 12.73 ms | 786.31 us | 988.62 us | 999.08 us | 441.45 us | 3.36 ms | 2.59 ms | 311.88 ms |
| future-settle-early-3 | 912.83 us | 538.82 us | **436.96 us** | 3.25 ms | 11.83 ms | 12.77 ms | 802.62 us | 992.09 us | 985.57 us | 440.60 us | 3.37 ms | 2.60 ms | 312.26 ms |
| future-settle-early-4 | 1.57 ms | 753.44 us | 640.21 us | 5.10 ms | 12.26 ms | 12.82 ms | 1.20 ms | 1.22 ms | 1.28 ms | **553.12 us** | 4.82 ms | 5.28 ms | 371.63 ms |
| game-sm-success_1-1 | 1.07 ms | 530.53 us | 416.90 us | 3.91 ms | 9.91 ms | 9.79 ms | 758.13 us | 780.21 us | 807.89 us | **401.36 us** | 2.76 ms | 2.17 ms | 264.85 ms |
| game-sm-success_1-2 | 412.21 us | 211.32 us | 185.70 us | 1.59 ms | 6.73 ms | 6.88 ms | 338.65 us | 348.15 us | 336.54 us | **172.45 us** | 1.36 ms | 1.11 ms | 115.96 ms |
| game-sm-success_1-3 | 1.33 ms | 675.29 us | 579.70 us | 4.47 ms | 12.56 ms | 13.13 ms | 1.03 ms | 1.14 ms | 1.21 ms | **563.65 us** | 4.16 ms | 3.19 ms | 397.67 ms |
| game-sm-success_1-4 | 443.37 us | 235.84 us | 204.73 us | 1.66 ms | 7.62 ms | 8.06 ms | 377.74 us | 378.88 us | 395.88 us | **190.07 us** | 1.62 ms | 1.37 ms | 131.07 ms |
| game-sm-success_2-1 | 1.07 ms | 528.93 us | 431.58 us | 3.91 ms | 9.79 ms | 10.08 ms | 754.13 us | 755.53 us | 812.96 us | **407.69 us** | 2.86 ms | 2.25 ms | 259.78 ms |
| game-sm-success_2-2 | 414.52 us | 211.16 us | 187.81 us | 1.58 ms | 6.69 ms | 6.79 ms | 340.12 us | 342.91 us | 333.93 us | **169.95 us** | 1.42 ms | 1.12 ms | 116.25 ms |
| game-sm-success_2-3 | 1.32 ms | 675.29 us | 583.65 us | 4.47 ms | 12.85 ms | 12.76 ms | 1.03 ms | 1.15 ms | 1.20 ms | **564.16 us** | 4.33 ms | 3.26 ms | 391.95 ms |
| game-sm-success_2-4 | 442.86 us | 233.62 us | 201.77 us | 1.67 ms | 7.73 ms | 7.94 ms | 380.63 us | 380.68 us | 379.88 us | **191.15 us** | 1.65 ms | 1.26 ms | 131.22 ms |
| game-sm-success_2-5 | 1.32 ms | 677.97 us | 581.02 us | 4.52 ms | 13.06 ms | 12.89 ms | 1.03 ms | 1.16 ms | 1.22 ms | **570.33 us** | 4.27 ms | 3.18 ms | 388.24 ms |
| game-sm-success_2-6 | 442.44 us | 232.35 us | 203.23 us | 1.67 ms | 7.85 ms | 7.82 ms | 376.91 us | 372.51 us | 382.33 us | **189.77 us** | 1.58 ms | 1.26 ms | 128.17 ms |
| guardrail-sorted-large | 655.47 us | 470.63 us | **345.08 us** | 2.12 ms | 10.71 ms | 12.04 ms | 560.91 us | 702.18 us | 755.87 us | 404.68 us | 4.60 ms | 2.56 ms | FAIL |
| guardrail-sorted-small | 222.03 us | 119.87 us | **94.71 us** | 783.00 us | 1.43 ms | 1.41 ms | 157.45 us | 171.26 us | 177.80 us | 96.12 us | 752.20 us | 513.50 us | FAIL |
| guardrail-unsorted-large | 801.51 us | 628.02 us | **435.24 us** | 2.40 ms | 12.89 ms | 13.56 ms | 745.23 us | 944.12 us | 1.01 ms | 534.55 us | 5.83 ms | 3.37 ms | FAIL |
| guardrail-unsorted-small | 219.70 us | 116.46 us | 93.70 us | 781.05 us | 1.40 ms | 1.48 ms | 155.05 us | 157.87 us | 166.54 us | **93.30 us** | 722.60 us | 503.20 us | FAIL |
| multisig-sm-01 | 1.18 ms | 563.12 us | 462.18 us | 4.21 ms | 9.30 ms | 10.03 ms | 806.79 us | 819.00 us | 850.02 us | **438.78 us** | 3.01 ms | 2.23 ms | 275.90 ms |
| multisig-sm-02 | 1.17 ms | 540.41 us | 441.81 us | 4.20 ms | 9.47 ms | 9.98 ms | 794.83 us | 780.85 us | 807.32 us | **421.46 us** | 2.92 ms | 2.21 ms | 272.98 ms |
| multisig-sm-03 | 1.18 ms | 553.49 us | 449.18 us | 4.22 ms | 9.46 ms | 9.96 ms | 791.67 us | 794.25 us | 819.03 us | **425.04 us** | 2.95 ms | 2.23 ms | 274.76 ms |
| multisig-sm-04 | 1.20 ms | 560.89 us | 451.24 us | 4.22 ms | 9.78 ms | 10.06 ms | 802.79 us | 822.53 us | 835.66 us | **427.59 us** | 2.89 ms | 2.25 ms | 278.18 ms |
| multisig-sm-05 | 1.32 ms | 656.51 us | 563.82 us | 4.56 ms | 10.80 ms | 11.54 ms | 982.84 us | 1.07 ms | 1.14 ms | **529.91 us** | 3.88 ms | 2.90 ms | 357.48 ms |
| multisig-sm-06 | 1.18 ms | 556.67 us | 450.53 us | 4.30 ms | 9.52 ms | 9.75 ms | 803.44 us | 818.11 us | 864.93 us | **428.15 us** | 2.99 ms | 2.23 ms | 279.97 ms |
| multisig-sm-07 | 1.18 ms | 553.62 us | 440.74 us | 4.22 ms | 9.56 ms | 9.64 ms | 795.64 us | 788.91 us | 836.33 us | **422.50 us** | 3.02 ms | 2.20 ms | 271.72 ms |
| multisig-sm-08 | 1.17 ms | 554.03 us | 445.92 us | 4.36 ms | 9.57 ms | 9.66 ms | 806.34 us | 798.26 us | 821.87 us | **435.50 us** | 3.07 ms | 2.22 ms | 269.12 ms |
| multisig-sm-09 | 1.18 ms | 553.60 us | 447.72 us | 4.23 ms | 9.73 ms | 9.84 ms | 802.55 us | 816.70 us | 838.11 us | **426.90 us** | 3.00 ms | 2.25 ms | 273.20 ms |
| multisig-sm-10 | 1.33 ms | 660.85 us | 573.29 us | 4.58 ms | 10.53 ms | 11.70 ms | 983.46 us | 1.13 ms | 1.14 ms | **528.40 us** | 3.95 ms | 2.91 ms | 364.23 ms |
| ping-pong-1 | 959.27 us | 463.00 us | 371.63 us | 3.64 ms | 7.98 ms | 8.43 ms | 671.46 us | 661.48 us | 697.48 us | **362.33 us** | 2.49 ms | 1.87 ms | 229.26 ms |
| ping-pong-2 | 966.38 us | 461.89 us | 368.92 us | 3.64 ms | 7.99 ms | 8.42 ms | 687.06 us | 666.22 us | 740.91 us | **358.46 us** | 2.54 ms | 1.87 ms | 236.62 ms |
| ping-pong_2-1 | 860.72 us | 362.29 us | 281.11 us | 3.34 ms | 6.51 ms | 6.75 ms | 508.32 us | 463.11 us | 495.64 us | **262.63 us** | 1.78 ms | 1.35 ms | 169.78 ms |
| prism-1 | 372.04 us | 191.87 us | 163.69 us | 1.46 ms | 5.58 ms | 5.70 ms | 297.38 us | 291.59 us | 289.70 us | **148.93 us** | 1.18 ms | 945.30 us | 100.16 ms |
| prism-2 | 1.19 ms | 539.31 us | 430.21 us | 3.96 ms | 10.47 ms | 11.02 ms | 785.36 us | 800.74 us | 825.15 us | **424.05 us** | 3.03 ms | 2.28 ms | 272.83 ms |
| prism-3 | 687.03 us | 375.02 us | 334.70 us | 2.40 ms | 9.33 ms | 9.81 ms | 582.02 us | 659.85 us | 703.69 us | **311.73 us** | 2.53 ms | 1.89 ms | 212.57 ms |
| pubkey-1 | 357.46 us | 177.33 us | 145.15 us | 1.50 ms | 4.93 ms | 5.16 ms | 276.49 us | 250.71 us | 251.53 us | **134.62 us** | 1.09 ms | 823.50 us | 91.47 ms |
| stablecoin_1-1 | 2.22 ms | 1.08 ms | 980.64 us | 6.40 ms | 16.73 ms | 16.98 ms | 1.77 ms | 1.80 ms | 1.88 ms | **801.06 us** | 7.27 ms | 9.23 ms | 470.53 ms |
| stablecoin_1-2 | 411.93 us | 210.25 us | 180.34 us | 1.57 ms | 6.83 ms | 7.09 ms | 335.19 us | 323.52 us | 327.52 us | **167.76 us** | 1.38 ms | 1.15 ms | 114.76 ms |
| stablecoin_1-3 | 2.36 ms | 1.19 ms | 1.11 ms | 6.72 ms | 18.02 ms | 18.54 ms | 1.93 ms | 2.07 ms | 2.12 ms | **899.63 us** | 8.09 ms | 10.81 ms | 527.51 ms |
| stablecoin_1-4 | 432.93 us | 217.74 us | 189.61 us | 1.65 ms | 7.15 ms | 7.25 ms | 354.52 us | 345.05 us | 359.81 us | **178.80 us** | 1.42 ms | 1.22 ms | 124.54 ms |
| stablecoin_1-5 | 2.65 ms | 1.40 ms | 1.37 ms | 7.12 ms | 20.82 ms | 21.84 ms | 2.43 ms | 2.55 ms | 2.65 ms | **1.07 ms** | 9.57 ms | 11.45 ms | 648.55 ms |
| stablecoin_1-6 | 471.35 us | 250.69 us | 217.40 us | 1.72 ms | 8.69 ms | 9.28 ms | 407.62 us | 415.16 us | 429.16 us | **205.40 us** | 1.70 ms | 1.37 ms | 142.92 ms |
| stablecoin_2-1 | 2.18 ms | 1.09 ms | 979.39 us | 6.45 ms | 16.72 ms | 16.91 ms | 1.75 ms | 1.78 ms | 1.87 ms | **782.88 us** | 7.10 ms | 9.16 ms | 467.64 ms |
| stablecoin_2-2 | 411.02 us | 207.20 us | 186.34 us | 1.57 ms | 6.72 ms | 7.11 ms | 334.74 us | 331.34 us | 328.77 us | **168.09 us** | 1.36 ms | 1.09 ms | 115.12 ms |
| stablecoin_2-3 | 2.31 ms | 1.19 ms | 1.10 ms | 6.67 ms | 17.41 ms | 18.50 ms | 1.99 ms | 2.07 ms | 2.12 ms | **886.62 us** | 8.41 ms | 9.88 ms | 527.89 ms |
| stablecoin_2-4 | 420.93 us | 217.41 us | 202.84 us | 1.60 ms | 7.21 ms | 7.40 ms | 350.24 us | 347.63 us | 359.83 us | **174.29 us** | 1.46 ms | 1.14 ms | 121.88 ms |
| token-account-1 | 482.03 us | 240.60 us | 203.71 us | 1.97 ms | 5.16 ms | 5.08 ms | 363.31 us | 374.23 us | 394.96 us | **200.07 us** | 1.43 ms | 1.07 ms | 128.68 ms |
| token-account-2 | 590.75 us | 331.45 us | 285.30 us | 2.21 ms | 8.15 ms | 8.28 ms | 511.54 us | 582.67 us | 612.37 us | **283.89 us** | 2.37 ms | 1.68 ms | 202.35 ms |
| uniswap-1 | 658.30 us | 383.40 us | **332.20 us** | 2.48 ms | 7.65 ms | 7.75 ms | 604.61 us | 737.07 us | 798.61 us | 344.59 us | 2.81 ms | 1.99 ms | 260.57 ms |
| uniswap-2 | 520.10 us | 265.71 us | 229.93 us | 2.01 ms | 6.66 ms | 6.93 ms | 406.82 us | 432.54 us | 446.18 us | **221.38 us** | 1.67 ms | 1.25 ms | 143.31 ms |
| uniswap-3 | 2.75 ms | 1.51 ms | **1.30 ms** | 7.31 ms | 25.41 ms | 25.75 ms | 2.49 ms | 2.78 ms | 3.00 ms | 1.37 ms | 11.29 ms | 8.25 ms | 893.04 ms |
| uniswap-4 | 571.02 us | 318.58 us | 271.52 us | 1.96 ms | 11.22 ms | 11.87 ms | 511.03 us | 538.00 us | 563.20 us | **261.99 us** | 2.34 ms | 1.76 ms | 181.40 ms |
| uniswap-5 | 2.13 ms | 1.12 ms | **926.52 us** | 6.19 ms | 20.86 ms | 21.91 ms | 1.66 ms | 1.95 ms | 2.01 ms | 966.02 us | 7.75 ms | 5.74 ms | 606.48 ms |
| uniswap-6 | 554.62 us | 306.97 us | 262.84 us | 1.94 ms | 10.79 ms | 11.17 ms | 503.01 us | 516.76 us | 528.17 us | **254.51 us** | 2.26 ms | 1.69 ms | 176.25 ms |
| vesting-1 | 761.14 us | 396.06 us | **325.01 us** | 2.83 ms | 7.73 ms | 8.21 ms | 577.71 us | 682.62 us | 697.07 us | 352.19 us | 2.43 ms | 1.78 ms | 221.94 ms |

## Eval tier: evaluate a decoded program

The program is decoded before timing; each iteration evaluates it. JIT VMs compile before timing too.

### Summary (geometric mean across all scripts)

*Note: VMs that fail or skip a script are assigned the slowest competitor's time for that script.*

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

#### Script Coverage

| VM | Passed | Failed | Missing | Total |
|---|---|---|---|---|
| llvm-uplc post-JIT execution (C++ / LLVM) | 89 | 0 | 0 | 89 |
| Scalus UPLC→JVM JIT (Scala / JVM) | 89 | 0 | 0 | 89 |
| Amaru UPLC CEK (Rust) | 89 | 0 | 0 | 89 |
| Plutigo CEK (Go) | 89 | 0 | 0 | 89 |
| Scalus CEK (Scala / JVM) | 89 | 0 | 0 | 89 |
| plutus-core CEK (Haskell / GHC) | 89 | 0 | 0 | 89 |
| Plutuz CEK (Zig) | 89 | 0 | 0 | 89 |
| Chrysalis CEK (C# / .NET) | 89 | 0 | 0 | 89 |
| Chrysalis CEK (C# / .NET AOT) | 89 | 0 | 0 | 89 |
| Julc CEK (Java / GraalVM) | 78 | 11 | 0 | 89 |
| Aiken UPLC CEK (Rust) | 89 | 0 | 0 | 89 |
| blaze-plutus CEK (TypeScript / Bun JSC) | 89 | 0 | 0 | 89 |
| blaze-plutus CEK (TypeScript / Node V8) | 89 | 0 | 0 | 89 |
| Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | 89 | 0 | 0 | 89 |
| Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | 89 | 0 | 0 | 89 |
| opshin CEK (Python / CPython) | 78 | 11 | 0 | 89 |

### Per-Script Results

| Script | plutus-core CEK (Haskell / GHC) | Scalus UPLC→JVM JIT (Scala / JVM) | Scalus CEK (Scala / JVM) | Julc CEK (Java / GraalVM) | llvm-uplc post-JIT execution (C++ / LLVM) | Amaru UPLC CEK (Rust) | Aiken UPLC CEK (Rust) | Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | Plutuz CEK (Zig) | Chrysalis CEK (C# / .NET) | Chrysalis CEK (C# / .NET AOT) | Plutigo CEK (Go) | blaze-plutus CEK (TypeScript / Bun JSC) | blaze-plutus CEK (TypeScript / Node V8) | opshin CEK (Python / CPython) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| auction_1-1 | 148.26 us | **59.55 us** | 117.96 us | 236.09 us | 70.43 us | 122.52 us | 362.21 us | 3.50 ms | 4.98 ms | 215.06 us | 220.90 us | 225.48 us | 117.54 us | 783.70 us | 868.70 us | 94.19 ms |
| auction_1-2 | 503.31 us | 1.21 ms | 431.82 us | 780.83 us | **273.24 us** | 423.34 us | 1.37 ms | 6.24 ms | 10.12 ms | 749.19 us | 873.78 us | 956.80 us | 441.97 us | 2.61 ms | 2.60 ms | 348.08 ms |
| auction_1-3 | 528.00 us | 714.67 us | 425.13 us | 783.81 us | **266.03 us** | 422.26 us | 1.36 ms | 6.63 ms | 9.92 ms | 714.22 us | 876.72 us | 949.73 us | 423.29 us | 2.65 ms | 2.60 ms | 349.31 ms |
| auction_1-4 | 189.56 us | **43.46 us** | 149.68 us | 289.52 us | 87.43 us | 144.79 us | 452.76 us | 4.82 ms | 7.35 ms | 274.51 us | 285.92 us | 289.76 us | 137.76 us | 1.03 ms | 1.07 ms | 116.90 ms |
| auction_2-1 | 149.30 us | **36.73 us** | 117.25 us | 234.07 us | 72.16 us | 113.13 us | 365.96 us | 3.57 ms | 5.41 ms | 214.42 us | 216.59 us | 226.44 us | 111.91 us | 817.00 us | 818.80 us | 90.58 ms |
| auction_2-2 | 499.28 us | 1.16 ms | 430.13 us | 787.14 us | **276.64 us** | 421.95 us | 1.37 ms | 6.53 ms | 10.13 ms | 735.06 us | 879.75 us | 950.08 us | 436.31 us | 2.72 ms | 2.56 ms | 340.93 ms |
| auction_2-3 | 631.60 us | 1.07 ms | 547.79 us | 1.01 ms | **344.79 us** | 542.87 us | 1.79 ms | 8.52 ms | 12.91 ms | 953.11 us | 1.21 ms | 1.30 ms | 554.65 us | 3.54 ms | 3.36 ms | 447.62 ms |
| auction_2-4 | 491.80 us | 844.88 us | 425.89 us | 796.39 us | **268.13 us** | 422.87 us | 1.38 ms | 6.97 ms | 10.86 ms | 713.03 us | 961.49 us | 955.02 us | 425.17 us | 2.77 ms | 2.57 ms | 343.71 ms |
| auction_2-5 | 190.30 us | **43.30 us** | 150.94 us | 286.35 us | 89.33 us | 142.52 us | 453.85 us | 4.91 ms | 7.37 ms | 275.69 us | 277.66 us | 281.14 us | 138.50 us | 1.05 ms | 1.14 ms | 114.44 ms |
| coop-1 | 197.12 us | **41.25 us** | 180.44 us | FAIL | 92.37 us | 118.62 us | 401.93 us | 5.71 ms | 8.74 ms | 291.91 us | 257.33 us | 280.79 us | 147.58 us | 1.05 ms | 1.21 ms | FAIL |
| coop-2 | 635.25 us | **160.00 us** | 595.74 us | FAIL | 286.00 us | 375.35 us | 1.32 ms | 18.87 ms | 28.27 ms | 797.85 us | 837.41 us | 887.73 us | 473.41 us | 3.31 ms | 3.71 ms | FAIL |
| coop-3 | 1.74 ms | **687.48 us** | 1.90 ms | FAIL | 931.76 us | 1.17 ms | 4.57 ms | 35.53 ms | 36.23 ms | 2.37 ms | 2.93 ms | 3.13 ms | 1.56 ms | 10.02 ms | 9.55 ms | FAIL |
| coop-4 | 794.25 us | **247.60 us** | 751.39 us | FAIL | 388.03 us | 481.28 us | 1.73 ms | 23.80 ms | 24.48 ms | 984.86 us | 1.11 ms | 1.15 ms | 606.19 us | 4.42 ms | 4.33 ms | FAIL |
| coop-5 | 348.83 us | **88.15 us** | 321.12 us | FAIL | 168.18 us | 216.99 us | 757.29 us | 12.07 ms | 12.54 ms | 431.99 us | 454.93 us | 481.04 us | 255.91 us | 1.96 ms | 1.93 ms | FAIL |
| coop-6 | 598.07 us | **148.03 us** | 554.92 us | FAIL | 262.18 us | 343.40 us | 1.17 ms | 25.19 ms | 27.23 ms | 813.68 us | 782.90 us | 782.59 us | 452.91 us | 3.47 ms | 3.44 ms | FAIL |
| coop-7 | 276.54 us | **53.46 us** | 254.35 us | FAIL | 126.53 us | 163.79 us | 574.03 us | 11.43 ms | 12.41 ms | 403.06 us | 354.12 us | 380.59 us | 204.48 us | 1.64 ms | 1.65 ms | FAIL |
| crowdfunding-success-1 | 181.55 us | **40.17 us** | 138.34 us | 262.48 us | 85.56 us | 122.72 us | 423.17 us | 6.29 ms | 6.59 ms | 239.29 us | 252.84 us | 253.75 us | 129.14 us | 944.90 us | 931.30 us | 111.70 ms |
| crowdfunding-success-2 | 186.79 us | **39.33 us** | 140.21 us | 264.08 us | 84.95 us | 123.93 us | 424.96 us | 6.28 ms | 6.33 ms | 239.49 us | 249.48 us | 255.31 us | 129.38 us | 955.40 us | 926.80 us | 108.13 ms |
| crowdfunding-success-3 | 179.75 us | **37.19 us** | 137.50 us | 263.52 us | 84.85 us | 125.78 us | 429.99 us | 6.12 ms | 6.34 ms | 239.79 us | 278.02 us | 268.07 us | 129.25 us | 941.20 us | 930.80 us | 104.66 ms |
| currency-1 | 198.47 us | **58.60 us** | 176.53 us | 312.10 us | 107.66 us | 162.37 us | 539.95 us | 4.93 ms | 5.50 ms | 287.31 us | 348.66 us | 361.82 us | 168.38 us | 1.11 ms | 1.06 ms | 136.79 ms |
| escrow-redeem_1-1 | 285.85 us | **92.50 us** | 234.76 us | 424.60 us | 147.44 us | 216.88 us | 736.45 us | 7.67 ms | 8.53 ms | 388.54 us | 444.69 us | 488.70 us | 228.96 us | 1.55 ms | 1.46 ms | 189.07 ms |
| escrow-redeem_1-2 | 285.48 us | **96.25 us** | 234.58 us | 418.19 us | 147.50 us | 217.58 us | 747.02 us | 7.94 ms | 8.23 ms | 395.60 us | 456.63 us | 479.12 us | 232.46 us | 1.57 ms | 1.46 ms | 185.60 ms |
| escrow-redeem_2-1 | 329.32 us | **109.29 us** | 274.79 us | 485.18 us | 170.19 us | 250.29 us | 863.21 us | 8.82 ms | 9.53 ms | 450.77 us | 529.59 us | 558.50 us | 264.27 us | 1.83 ms | 1.69 ms | 214.28 ms |
| escrow-redeem_2-2 | 327.84 us | **104.81 us** | 271.48 us | 482.34 us | 170.56 us | 247.24 us | 854.89 us | 9.51 ms | 9.68 ms | 451.43 us | 543.28 us | 560.08 us | 264.38 us | 1.83 ms | 1.70 ms | 214.48 ms |
| escrow-redeem_2-3 | 327.72 us | **99.00 us** | 271.04 us | 480.58 us | 168.75 us | 248.35 us | 861.61 us | 9.59 ms | 9.57 ms | 458.73 us | 523.71 us | 556.00 us | 267.80 us | 1.83 ms | 1.70 ms | 211.87 ms |
| escrow-refund-1 | 131.74 us | **32.64 us** | 102.37 us | 223.46 us | 66.42 us | 95.25 us | 333.90 us | 4.51 ms | 4.52 ms | 178.98 us | 189.06 us | 189.61 us | 96.31 us | 714.40 us | 689.70 us | 92.11 ms |
| future-increase-margin-1 | 195.24 us | **59.62 us** | 173.50 us | 315.99 us | 106.77 us | 159.24 us | 542.81 us | 5.26 ms | 5.09 ms | 287.36 us | 333.95 us | 366.54 us | 166.28 us | 1.16 ms | 1.07 ms | 141.36 ms |
| future-increase-margin-2 | 421.05 us | **183.07 us** | 369.69 us | 620.70 us | 219.95 us | 326.27 us | 1.14 ms | 11.79 ms | 12.00 ms | 590.38 us | 758.12 us | 757.90 us | 348.71 us | 2.41 ms | 2.20 ms | 285.64 ms |
| future-increase-margin-3 | 421.16 us | **160.76 us** | 372.73 us | 613.42 us | 220.80 us | 322.74 us | 1.15 ms | 11.36 ms | 11.81 ms | 591.44 us | 710.70 us | 760.41 us | 353.20 us | 2.44 ms | 2.19 ms | 282.42 ms |
| future-increase-margin-4 | 386.41 us | 700.19 us | 324.38 us | 661.67 us | **212.38 us** | 346.14 us | 1.08 ms | 8.88 ms | 9.00 ms | 595.87 us | 664.84 us | 715.98 us | 335.74 us | 1.94 ms | 2.00 ms | 273.55 ms |
| future-increase-margin-5 | 646.55 us | 1.73 ms | 562.92 us | 1.09 ms | **385.96 us** | 577.94 us | 1.71 ms | 11.95 ms | 12.72 ms | 1.14 ms | 1.19 ms | 1.27 ms | 514.07 us | 3.68 ms | 5.29 ms | 407.20 ms |
| future-pay-out-1 | 195.74 us | **68.51 us** | 175.02 us | 316.26 us | 107.12 us | 162.41 us | 542.99 us | 4.83 ms | 4.99 ms | 291.41 us | 342.09 us | 364.83 us | 168.72 us | 1.07 ms | 1.06 ms | 149.13 ms |
| future-pay-out-2 | 419.65 us | **141.12 us** | 371.05 us | 617.12 us | 220.98 us | 325.13 us | 1.15 ms | 10.75 ms | 11.21 ms | 591.81 us | 721.41 us | 784.44 us | 347.17 us | 2.23 ms | 2.20 ms | 283.95 ms |
| future-pay-out-3 | 422.05 us | **150.82 us** | 370.63 us | 614.21 us | 221.35 us | 326.32 us | 1.14 ms | 10.86 ms | 11.14 ms | 590.94 us | 736.82 us | 762.88 us | 348.38 us | 2.25 ms | 2.20 ms | 282.43 ms |
| future-pay-out-4 | 645.70 us | 1.72 ms | 564.95 us | 1.07 ms | **380.23 us** | 577.75 us | 1.70 ms | 12.21 ms | 12.47 ms | 1.15 ms | 1.16 ms | 1.26 ms | 522.98 us | 3.67 ms | 5.28 ms | 410.78 ms |
| future-settle-early-1 | 195.60 us | **66.59 us** | 177.08 us | 316.58 us | 106.54 us | 161.79 us | 543.16 us | 4.78 ms | 5.06 ms | 287.88 us | 344.20 us | 363.02 us | 166.74 us | 1.14 ms | 1.06 ms | 143.16 ms |
| future-settle-early-2 | 423.77 us | **184.69 us** | 371.19 us | 618.47 us | 220.13 us | 330.06 us | 1.16 ms | 10.67 ms | 11.25 ms | 589.45 us | 705.42 us | 759.09 us | 347.51 us | 2.39 ms | 2.20 ms | 287.95 ms |
| future-settle-early-3 | 424.52 us | **149.61 us** | 370.14 us | 613.20 us | 221.90 us | 326.92 us | 1.13 ms | 10.99 ms | 11.03 ms | 597.24 us | 708.12 us | 784.22 us | 348.11 us | 2.38 ms | 2.20 ms | 280.76 ms |
| future-settle-early-4 | 503.33 us | 1.44 ms | 444.60 us | 841.79 us | **300.92 us** | 436.00 us | 1.27 ms | 9.83 ms | 10.04 ms | 812.31 us | 867.97 us | 922.40 us | 379.90 us | 2.91 ms | 4.51 ms | 311.71 ms |
| game-sm-success_1-1 | 321.38 us | 381.65 us | 278.16 us | 502.85 us | **169.52 us** | 255.63 us | 818.41 us | 7.44 ms | 7.69 ms | 457.50 us | 517.21 us | 531.12 us | 262.24 us | 1.66 ms | 1.60 ms | 214.41 ms |
| game-sm-success_1-2 | 168.10 us | **34.34 us** | 129.97 us | 244.64 us | 76.76 us | 126.21 us | 390.38 us | 5.93 ms | 6.04 ms | 241.62 us | 240.29 us | 244.54 us | 119.48 us | 884.60 us | 911.30 us | 98.40 ms |
| game-sm-success_1-3 | 494.45 us | 761.41 us | 422.87 us | 774.66 us | **274.76 us** | 416.22 us | 1.37 ms | 10.66 ms | 11.24 ms | 733.84 us | 859.77 us | 933.31 us | 427.17 us | 2.79 ms | 2.57 ms | 348.54 ms |
| game-sm-success_1-4 | 193.99 us | **42.14 us** | 151.47 us | 278.75 us | 88.54 us | 145.79 us | 452.85 us | 6.92 ms | 7.13 ms | 273.39 us | 282.92 us | 287.70 us | 138.41 us | 1.03 ms | 1.06 ms | 112.27 ms |
| game-sm-success_2-1 | 322.40 us | 421.50 us | 277.64 us | 506.51 us | **169.78 us** | 254.25 us | 827.15 us | 7.38 ms | 7.96 ms | 463.07 us | 512.52 us | 536.93 us | 273.67 us | 1.50 ms | 1.59 ms | 210.18 ms |
| game-sm-success_2-2 | 166.76 us | **36.24 us** | 128.32 us | 248.47 us | 76.66 us | 124.73 us | 394.44 us | 5.66 ms | 6.07 ms | 236.51 us | 235.73 us | 244.29 us | 121.84 us | 836.50 us | 913.90 us | 100.89 ms |
| game-sm-success_2-3 | 496.62 us | 739.17 us | 423.97 us | 771.84 us | **270.96 us** | 414.94 us | 1.36 ms | 10.23 ms | 11.20 ms | 732.63 us | 925.76 us | 931.84 us | 434.61 us | 2.54 ms | 2.57 ms | 335.83 ms |
| game-sm-success_2-4 | 195.79 us | **39.77 us** | 150.44 us | 277.52 us | 88.55 us | 143.44 us | 450.65 us | 6.79 ms | 7.23 ms | 273.91 us | 277.65 us | 283.92 us | 137.47 us | 971.70 us | 1.06 ms | 111.13 ms |
| game-sm-success_2-5 | 495.47 us | 685.84 us | 427.97 us | 776.85 us | **273.02 us** | 414.33 us | 1.36 ms | 10.70 ms | 11.03 ms | 732.26 us | 868.77 us | 929.09 us | 423.43 us | 2.52 ms | 2.63 ms | 338.96 ms |
| game-sm-success_2-6 | 196.00 us | **41.01 us** | 151.81 us | 279.47 us | 89.10 us | 146.52 us | 456.94 us | 6.97 ms | 6.89 ms | 275.22 us | 291.41 us | 284.20 us | 138.32 us | 982.80 us | 1.11 ms | 112.30 ms |
| guardrail-sorted-large | 359.89 us | **227.43 us** | 379.05 us | FAIL | 299.32 us | 232.11 us | 824.23 us | 10.71 ms | 11.51 ms | 452.34 us | 567.92 us | 609.35 us | 290.96 us | 2.08 ms | 2.17 ms | FAIL |
| guardrail-sorted-small | 61.15 us | 82.06 us | 77.02 us | FAIL | **26.36 us** | 45.63 us | 161.26 us | 800.51 us | 738.09 us | 79.81 us | 86.04 us | 93.66 us | 50.54 us | 342.20 us | 367.30 us | FAIL |
| guardrail-unsorted-large | 503.16 us | **301.32 us** | 548.64 us | FAIL | 367.06 us | 319.08 us | 1.12 ms | 12.51 ms | 13.05 ms | 611.88 us | 789.59 us | 855.95 us | 421.69 us | 2.99 ms | 2.91 ms | FAIL |
| guardrail-unsorted-small | 59.72 us | 82.06 us | 75.63 us | FAIL | **25.43 us** | 45.11 us | 163.71 us | 775.16 us | 784.85 us | 76.88 us | 80.83 us | 90.34 us | 49.10 us | 347.60 us | 349.90 us | FAIL |
| multisig-sm-01 | 326.50 us | 493.86 us | 282.72 us | 537.34 us | **176.56 us** | 273.34 us | 863.61 us | 7.35 ms | 7.51 ms | 482.18 us | 541.56 us | 579.27 us | 274.67 us | 1.65 ms | 1.62 ms | 222.25 ms |
| multisig-sm-02 | 322.60 us | 557.79 us | 267.95 us | 531.52 us | **176.04 us** | 266.73 us | 843.84 us | 7.36 ms | 7.48 ms | 460.16 us | 494.13 us | 579.10 us | 274.98 us | 1.63 ms | 1.60 ms | 217.60 ms |
| multisig-sm-03 | 325.43 us | 579.79 us | 277.64 us | 525.33 us | **177.86 us** | 266.08 us | 856.99 us | 7.43 ms | 7.72 ms | 475.61 us | 542.28 us | 553.43 us | 273.75 us | 1.65 ms | 1.61 ms | 217.21 ms |
| multisig-sm-04 | 325.74 us | 612.36 us | 281.18 us | 541.49 us | **178.19 us** | 269.47 us | 862.23 us | 7.50 ms | 7.59 ms | 473.98 us | 530.76 us | 568.76 us | 275.50 us | 1.68 ms | 1.63 ms | 217.46 ms |
| multisig-sm-05 | 442.85 us | 1.17 ms | 377.79 us | 720.27 us | **245.28 us** | 382.76 us | 1.26 ms | 8.85 ms | 9.21 ms | 661.55 us | 800.24 us | 846.66 us | 378.22 us | 2.38 ms | 2.28 ms | 301.63 ms |
| multisig-sm-06 | 322.02 us | 480.80 us | 281.03 us | 534.83 us | **177.64 us** | 277.13 us | 868.67 us | 7.41 ms | 7.41 ms | 476.98 us | 545.70 us | 567.31 us | 275.17 us | 1.69 ms | 1.72 ms | 219.08 ms |
| multisig-sm-07 | 319.39 us | 614.16 us | 265.83 us | 531.34 us | **175.97 us** | 264.13 us | 845.36 us | 7.24 ms | 7.41 ms | 465.98 us | 507.97 us | 556.66 us | 270.10 us | 1.65 ms | 1.60 ms | 214.61 ms |
| multisig-sm-08 | 323.50 us | 587.64 us | 281.11 us | 529.76 us | **176.76 us** | 274.02 us | 858.34 us | 7.53 ms | 7.55 ms | 474.64 us | 524.40 us | 569.05 us | 278.31 us | 1.54 ms | 1.62 ms | 216.20 ms |
| multisig-sm-09 | 326.23 us | 608.72 us | 282.89 us | 533.29 us | **177.05 us** | 271.09 us | 860.19 us | 7.67 ms | 7.55 ms | 472.73 us | 523.77 us | 565.09 us | 278.47 us | 1.58 ms | 1.63 ms | 219.41 ms |
| multisig-sm-10 | 444.87 us | 946.60 us | 378.92 us | 737.69 us | **249.97 us** | 385.13 us | 1.25 ms | 8.89 ms | 9.15 ms | 658.55 us | 760.24 us | 835.98 us | 394.30 us | 2.25 ms | 2.26 ms | 306.76 ms |
| ping-pong-1 | 266.45 us | 249.62 us | 237.05 us | 437.46 us | **146.84 us** | 216.39 us | 721.20 us | 6.13 ms | 6.44 ms | 397.30 us | 428.74 us | 457.65 us | 224.80 us | 1.34 ms | 1.36 ms | 184.74 ms |
| ping-pong-2 | 268.16 us | 243.26 us | 235.85 us | 445.21 us | **146.57 us** | 219.25 us | 720.61 us | 5.76 ms | 6.32 ms | 391.80 us | 430.67 us | 457.06 us | 226.07 us | 1.35 ms | 1.36 ms | 184.49 ms |
| ping-pong_2-1 | 166.72 us | 106.09 us | 135.55 us | 303.07 us | **94.88 us** | 131.33 us | 445.25 us | 4.57 ms | 4.72 ms | 232.00 us | 266.89 us | 268.97 us | 135.03 us | 880.70 us | 861.20 us | 127.11 ms |
| prism-1 | 139.79 us | **30.13 us** | 117.09 us | 210.09 us | 64.59 us | 106.43 us | 330.72 us | 4.77 ms | 4.96 ms | 196.66 us | 199.72 us | 204.37 us | 99.41 us | 746.40 us | 765.70 us | 83.08 ms |
| prism-2 | 338.72 us | 416.59 us | 291.10 us | 545.03 us | **180.01 us** | 269.81 us | 862.80 us | 8.31 ms | 8.84 ms | 488.95 us | 563.00 us | 567.60 us | 276.40 us | 1.82 ms | 1.73 ms | 221.63 ms |
| prism-3 | 296.13 us | **88.23 us** | 249.84 us | 457.77 us | 153.10 us | 240.31 us | 758.40 us | 8.20 ms | 8.66 ms | 433.00 us | 489.96 us | 516.51 us | 238.47 us | 1.59 ms | 1.60 ms | 195.11 ms |
| pubkey-1 | 120.17 us | **25.73 us** | 100.71 us | 182.46 us | 56.59 us | 87.70 us | 284.56 us | 4.16 ms | 4.22 ms | 166.05 us | 165.22 us | 169.52 us | 84.73 us | 610.80 us | 646.90 us | 73.15 ms |
| stablecoin_1-1 | 789.62 us | 2.66 ms | 694.75 us | 1.35 ms | **437.28 us** | 738.29 us | 1.70 ms | 13.94 ms | 14.19 ms | 1.28 ms | 1.36 ms | 1.41 ms | 570.87 us | 4.48 ms | 8.19 ms | 398.38 ms |
| stablecoin_1-2 | 163.65 us | **36.01 us** | 127.53 us | 245.81 us | 78.18 us | 119.98 us | 380.92 us | 6.11 ms | 6.31 ms | 230.85 us | 236.85 us | 235.04 us | 116.64 us | 875.80 us | 890.90 us | 96.07 ms |
| stablecoin_1-3 | 900.66 us | 2.74 ms | 793.35 us | 1.58 ms | **485.84 us** | 863.91 us | 1.96 ms | 15.32 ms | 15.50 ms | 1.47 ms | 1.57 ms | 1.66 ms | 669.43 us | 5.29 ms | 8.94 ms | 449.55 ms |
| stablecoin_1-4 | 172.55 us | **36.70 us** | 135.19 us | 253.90 us | 81.86 us | 128.64 us | 407.82 us | 6.67 ms | 6.53 ms | 244.49 us | 247.38 us | 255.44 us | 122.61 us | 938.90 us | 946.00 us | 106.82 ms |
| stablecoin_1-5 | 1.12 ms | 2.86 ms | 997.11 us | 2.02 ms | **551.58 us** | 1.10 ms | 2.50 ms | 19.25 ms | 18.53 ms | 1.96 ms | 1.99 ms | 2.10 ms | 862.04 us | 6.61 ms | 10.47 ms | 567.71 ms |
| stablecoin_1-6 | 211.40 us | **44.64 us** | 167.03 us | 309.02 us | 100.28 us | 156.53 us | 513.93 us | 8.28 ms | 8.41 ms | 299.54 us | 299.46 us | 308.18 us | 152.60 us | 1.07 ms | 1.18 ms | 122.84 ms |
| stablecoin_2-1 | 785.42 us | 2.71 ms | 691.87 us | 1.36 ms | **434.28 us** | 734.71 us | 1.69 ms | 13.57 ms | 15.11 ms | 1.25 ms | 1.38 ms | 1.40 ms | 570.27 us | 4.43 ms | 8.13 ms | 398.96 ms |
| stablecoin_2-2 | 162.85 us | **34.17 us** | 127.07 us | 241.46 us | 77.15 us | 122.69 us | 385.01 us | 6.03 ms | 7.08 ms | 229.76 us | 234.32 us | 245.34 us | 116.12 us | 840.60 us | 948.60 us | 98.76 ms |
| stablecoin_2-3 | 898.87 us | 2.79 ms | 792.67 us | 1.56 ms | **479.05 us** | 849.00 us | 1.98 ms | 15.41 ms | 15.38 ms | 1.46 ms | 1.53 ms | 1.64 ms | 669.49 us | 5.18 ms | 9.70 ms | 445.56 ms |
| stablecoin_2-4 | 172.71 us | **38.20 us** | 134.60 us | 253.89 us | 81.56 us | 130.15 us | 415.33 us | 6.55 ms | 6.68 ms | 244.01 us | 247.44 us | 257.06 us | 122.84 us | 917.60 us | 1.03 ms | 106.08 ms |
| token-account-1 | 161.35 us | **54.22 us** | 130.67 us | 257.36 us | 82.84 us | 127.16 us | 405.82 us | 4.14 ms | 4.19 ms | 221.97 us | 250.50 us | 273.57 us | 125.53 us | 827.50 us | 826.90 us | 106.80 ms |
| token-account-2 | 270.19 us | **71.99 us** | 232.48 us | 394.52 us | 141.93 us | 203.93 us | 708.72 us | 7.65 ms | 7.03 ms | 375.84 us | 454.36 us | 477.82 us | 217.26 us | 1.46 ms | 1.41 ms | 175.65 ms |
| uniswap-1 | 302.27 us | **94.86 us** | 270.73 us | 485.63 us | 169.86 us | 250.03 us | 893.00 us | 6.84 ms | 7.01 ms | 465.23 us | 585.46 us | 639.98 us | 275.77 us | 1.71 ms | 1.72 ms | 233.66 ms |
| uniswap-2 | 183.47 us | **55.52 us** | 153.76 us | 295.10 us | 95.85 us | 149.92 us | 467.67 us | 5.56 ms | 5.47 ms | 265.16 us | 296.90 us | 311.66 us | 145.50 us | 921.70 us | 986.00 us | 123.22 ms |
| uniswap-3 | 1.33 ms | 1.04 ms | 1.17 ms | 1.96 ms | **612.22 us** | 1.08 ms | 3.32 ms | 23.15 ms | 23.35 ms | 2.10 ms | 2.36 ms | 2.52 ms | 1.17 ms | 7.31 ms | 7.31 ms | 823.12 ms |
| uniswap-4 | 274.44 us | **56.45 us** | 219.82 us | 388.96 us | 128.92 us | 204.41 us | 639.08 us | 10.85 ms | 10.87 ms | 393.46 us | 408.12 us | 410.54 us | 204.60 us | 1.43 ms | 1.53 ms | 159.95 ms |
| uniswap-5 | 909.66 us | 765.29 us | 798.60 us | 1.33 ms | **421.77 us** | 703.43 us | 2.14 ms | 18.37 ms | 18.86 ms | 1.29 ms | 1.51 ms | 1.64 ms | 766.68 us | 4.93 ms | 4.89 ms | 549.97 ms |
| uniswap-6 | 263.54 us | **55.27 us** | 208.37 us | 378.00 us | 126.27 us | 195.78 us | 603.65 us | 10.21 ms | 10.71 ms | 377.71 us | 399.08 us | 396.52 us | 191.69 us | 1.41 ms | 1.47 ms | 156.05 ms |
| vesting-1 | 281.08 us | 227.03 us | 235.88 us | 425.16 us | **155.05 us** | 220.07 us | 767.21 us | 6.33 ms | 6.80 ms | 380.61 us | 464.38 us | 495.37 us | 237.92 us | 1.48 ms | 1.42 ms | 190.20 ms |

---
*Generated by [cardano-plutus-vm-benchmark](https://github.com/blinklabs-io/cardano-plutus-vm-benchmark)*