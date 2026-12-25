# Cardano Plutus VM Benchmark Results

**Date:** 2026-12-24

**Corpus:** Plutus use cases (`plutus_use_cases`): all 89 programs. The per-script tables list every program measured.

## Environment
```
date: 2026-12-24T16:25:16+00:00
kernel: 6.8.0-155-generic
cpu: Intel(R) Core(TM) i7-6700 CPU @ 3.40GHz (x86_64)
cores: 8
memory: 15Gi
corpus: plutus_use_cases (89 of 89 programs, sample all, seed 1; list in corpus.txt)
```

## VM Versions

| VM | Source revision | Toolchain |
|---|---|---|
| plutus-core CEK (Haskell / GHC) | master@5ccd932 ([5ccd932](https://github.com/IntersectMBO/plutus/commit/5ccd93282628e3386b2f2b490a3e5f0adb9477af)) | GHC 9.6.4 |
| Scalus UPLC→JVM JIT (Scala / JVM) | master@9742521 ([9742521](https://github.com/scalus3/scalus/commit/9742521c8d5202809c97c351b7ad06422a836a24)) | JDK 25 / Scala 3 |
| Scalus CEK (Scala / JVM) | master@9742521 ([9742521](https://github.com/scalus3/scalus/commit/9742521c8d5202809c97c351b7ad06422a836a24)) | JDK 25 / Scala 3 |
| Julc CEK (Java / GraalVM) | main@b6570b4 ([b6570b4](https://github.com/bloxbean/julc/commit/b6570b4c14f5b1a9b7280d3e05661819209dafd7)) | GraalVM 25.0.2-graal |
| Bean CEK (Java / JVM) | master@475b5f1 ([475b5f1](https://github.com/zw3rk/bean/commit/475b5f1bf475ee7c66bf4ac1013a3c9e77e6906d)) | JDK 25 |
| llvm-uplc post-JIT execution (C++ / LLVM) | master@6bcef67 ([6bcef67](https://github.com/SeungheonOh/llvm-uplc/commit/6bcef67ce1995d232327f13d9080fe2f0261a55c)) | LLVM 22.1.0 |
| Amaru UPLC CEK (Rust) | [0.6.0](https://crates.io/crates/amaru-uplc/0.6.0) | rustc nightly-2026-09-04 |
| Aiken UPLC CEK (Rust) | main@932ea64 ([932ea64](https://github.com/aiken-lang/aiken/commit/932ea64bcf6077ae25affa3fedc3c986e1e127e4)) | rustc 1.97 |
| Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | [3.1.0](https://www.npmjs.com/package/@harmoniclabs/plutus-machine/v/3.1.0) | Bun 1.5.0 |
| Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | [3.1.0](https://www.npmjs.com/package/@harmoniclabs/plutus-machine/v/3.1.0) | Bun 1.5.0 compiled with bytecode |
| Plutuz CEK (Zig) | main@33b812d ([33b812d](https://github.com/utxo-company/plutuz/commit/33b812dbcf88f6851286e54cb93a4a443353f94c)) | Zig 0.15.2 |
| Chrysalis CEK (C# / .NET) | v1.7.14-alpha ([7c45d47](https://github.com/SAIB-Inc/Chrysalis/commit/7c45d47c87c63520cea84212dbd01ecc8d372ac3)) | .NET SDK 10.0 |
| Chrysalis CEK (C# / .NET AOT) | v1.7.14-alpha ([7c45d47](https://github.com/SAIB-Inc/Chrysalis/commit/7c45d47c87c63520cea84212dbd01ecc8d372ac3)) | .NET SDK 10.0 |
| Plutigo CEK (Go) | v0.13.6 ([391dc48](https://github.com/blinklabs-io/plutigo/commit/391dc48653fb2aeac41394fac8921140058626cd)) | Go 1.27.3 |
| blaze-plutus CEK (TypeScript / Bun JSC) | main@127231b ([127231b](https://github.com/butaneprotocol/blaze-cardano/commit/127231bd78256f2a58f9f3d33fa86b6b027efe00)) | Bun 1.5.0 |
| blaze-plutus CEK (TypeScript / Node V8) | main@127231b ([127231b](https://github.com/butaneprotocol/blaze-cardano/commit/127231bd78256f2a58f9f3d33fa86b6b027efe00)) | Node.js 24 |
| opshin CEK (Python / CPython) | 1.4.0 ([e9db6b1](https://github.com/OpShin/uplc/commit/e9db6b15d307340a376eb85e5d517a5db868a880)) | Python 3.14 |

*Measurement caveats: llvm-uplc and Scalus JIT report execution after JIT compilation; llvm-uplc's per-script compilation time is retained only in the raw JSON. Scalus JIT, Scalus CEK, Julc and Chrysalis use three measurement samples, and their raw framework output should be consulted for uncertainty.*

## Full tier: decode and evaluate

Each iteration decodes the whole .flat file, including its Data arguments, and evaluates it.

### Summary (geometric mean across all scripts)

*Note: VMs that fail or skip a script are assigned the slowest competitor's time for that script.*

| VM | Language | Geo Mean | vs Fastest |
|---|---|---|---|
| **Plutigo CEK (Go)** | Go | 353.67 us | 1.00x |
| **Amaru UPLC CEK (Rust)** | Rust | 362.34 us | 1.02x |
| **Scalus CEK (Scala / JVM)** | Scala / JVM | 452.95 us | 1.28x |
| **Bean CEK (Java / JVM)** | Java / JVM | 551.72 us | 1.56x |
| **Plutuz CEK (Zig)** | Zig | 659.66 us | 1.87x |
| **Chrysalis CEK (C# / .NET)** | C# / .NET | 704.99 us | 1.99x |
| **Chrysalis CEK (C# / .NET AOT)** | C# / .NET AOT | 731.21 us | 2.07x |
| **plutus-core CEK (Haskell / GHC)** | Haskell / GHC | 772.94 us | 2.19x |
| **blaze-plutus CEK (TypeScript / Node V8)** | TypeScript / Node V8 | 2.15 ms | 6.07x |
| **blaze-plutus CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 2.78 ms | 7.85x |
| **Aiken UPLC CEK (Rust)** | Rust | 2.94 ms | 8.32x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 9.64 ms | 27.26x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT)** | TypeScript / Bun AOT | 9.99 ms | 28.26x |
| **opshin CEK (Python / CPython)** | Python / CPython | 233.35 ms | 659.79x |

#### Script Coverage

| VM | Passed | Failed | Missing | Total |
|---|---|---|---|---|
| Plutigo CEK (Go) | 89 | 0 | 0 | 89 |
| Amaru UPLC CEK (Rust) | 89 | 0 | 0 | 89 |
| Scalus CEK (Scala / JVM) | 89 | 0 | 0 | 89 |
| Bean CEK (Java / JVM) | 89 | 0 | 0 | 89 |
| Plutuz CEK (Zig) | 89 | 0 | 0 | 89 |
| Chrysalis CEK (C# / .NET) | 89 | 0 | 0 | 89 |
| Chrysalis CEK (C# / .NET AOT) | 89 | 0 | 0 | 89 |
| plutus-core CEK (Haskell / GHC) | 89 | 0 | 0 | 89 |
| blaze-plutus CEK (TypeScript / Node V8) | 89 | 0 | 0 | 89 |
| blaze-plutus CEK (TypeScript / Bun JSC) | 89 | 0 | 0 | 89 |
| Aiken UPLC CEK (Rust) | 89 | 0 | 0 | 89 |
| Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | 89 | 0 | 0 | 89 |
| Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | 89 | 0 | 0 | 89 |
| opshin CEK (Python / CPython) | 89 | 0 | 0 | 89 |

### Per-Script Results

| Script | plutus-core CEK (Haskell / GHC) | Scalus CEK (Scala / JVM) | Bean CEK (Java / JVM) | Amaru UPLC CEK (Rust) | Aiken UPLC CEK (Rust) | Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | Plutuz CEK (Zig) | Chrysalis CEK (C# / .NET) | Chrysalis CEK (C# / .NET AOT) | Plutigo CEK (Go) | blaze-plutus CEK (TypeScript / Bun JSC) | blaze-plutus CEK (TypeScript / Node V8) | opshin CEK (Python / CPython) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| auction_1-1 | 401.58 us | 237.63 us | 262.34 us | 182.89 us | 1.72 ms | 4.05 ms | 4.23 ms | 334.03 us | 331.21 us | 338.72 us | **168.96 us** | 1.27 ms | 1.04 ms | 111.93 ms |
| auction_1-2 | 1.15 ms | 754.46 us | 902.86 us | 589.38 us | 4.60 ms | 8.76 ms | 11.44 ms | 1.04 ms | 1.16 ms | 1.31 ms | **573.16 us** | 3.97 ms | 2.87 ms | 394.23 ms |
| auction_1-3 | 1.28 ms | 742.31 us | 875.11 us | 585.83 us | 4.57 ms | 11.61 ms | 11.46 ms | 1.02 ms | 1.17 ms | 1.22 ms | **562.47 us** | 3.92 ms | 2.99 ms | 395.28 ms |
| auction_1-4 | 449.12 us | 276.53 us | 321.30 us | 211.65 us | 1.82 ms | 7.98 ms | 8.35 ms | 396.11 us | 397.44 us | 413.85 us | **203.66 us** | 1.53 ms | 1.31 ms | 132.73 ms |
| auction_2-1 | 400.64 us | 239.06 us | 262.47 us | 186.27 us | 1.71 ms | 6.09 ms | 6.37 ms | 333.12 us | 333.05 us | 334.50 us | **168.75 us** | 1.23 ms | 999.70 us | 111.51 ms |
| auction_2-2 | 1.15 ms | 756.35 us | 903.73 us | 590.30 us | 4.58 ms | 11.83 ms | 12.31 ms | 1.04 ms | 1.18 ms | 1.25 ms | **575.62 us** | 3.81 ms | 2.85 ms | 395.54 ms |
| auction_2-3 | 1.42 ms | 930.21 us | 1.10 ms | 710.83 us | 5.16 ms | 14.69 ms | 14.71 ms | 1.26 ms | 1.49 ms | 1.57 ms | **692.26 us** | 4.82 ms | 3.59 ms | 501.84 ms |
| auction_2-4 | 1.29 ms | 752.85 us | 877.60 us | 589.27 us | 4.58 ms | 12.27 ms | 12.72 ms | 1.02 ms | 1.16 ms | 1.22 ms | **561.98 us** | 3.81 ms | 2.88 ms | 396.62 ms |
| auction_2-5 | 451.47 us | 279.12 us | 326.28 us | 217.65 us | 1.82 ms | 8.08 ms | 8.11 ms | 396.12 us | 406.13 us | 405.90 us | **198.32 us** | 1.51 ms | 1.20 ms | 133.50 ms |
| coop-1 | 363.18 us | 267.02 us | 341.79 us | **168.59 us** | 1.30 ms | 8.42 ms | 8.81 ms | 352.42 us | 342.31 us | 363.09 us | 190.98 us | 1.78 ms | 1.36 ms | 118.90 ms |
| coop-2 | 1.09 ms | 831.12 us | 1.08 ms | **497.40 us** | 3.24 ms | 25.86 ms | 27.11 ms | 965.74 us | 1.17 ms | 1.17 ms | 586.36 us | 5.53 ms | 4.03 ms | 349.27 ms |
| coop-3 | 2.28 ms | 2.28 ms | 3.05 ms | **1.30 ms** | 6.57 ms | 33.64 ms | 34.71 ms | 2.53 ms | 3.78 ms | 3.66 ms | 1.67 ms | 14.21 ms | 9.95 ms | 1.15 s |
| coop-4 | 1.30 ms | 1.02 ms | 1.33 ms | **617.44 us** | 3.87 ms | 23.91 ms | 24.17 ms | 1.19 ms | 1.48 ms | 1.47 ms | 718.90 us | 6.56 ms | 4.83 ms | 446.20 ms |
| coop-5 | 779.01 us | 510.89 us | 645.96 us | **330.64 us** | 2.63 ms | 13.13 ms | 13.58 ms | 615.03 us | 679.31 us | 710.57 us | 364.82 us | 2.91 ms | 2.31 ms | 218.96 ms |
| coop-6 | 847.44 us | 720.70 us | 974.12 us | **414.77 us** | 2.49 ms | 24.48 ms | 25.43 ms | 916.97 us | 964.38 us | 1.00 ms | 517.14 us | 4.94 ms | 3.64 ms | 308.67 ms |
| coop-7 | 488.57 us | 360.65 us | 475.01 us | **227.75 us** | 1.66 ms | 11.94 ms | 12.48 ms | 492.18 us | 482.71 us | 499.65 us | 259.35 us | 2.51 ms | 1.84 ms | 161.20 ms |
| crowdfunding-success-1 | 486.63 us | 285.75 us | 304.71 us | 205.38 us | 2.06 ms | 7.50 ms | 7.79 ms | 385.35 us | 383.67 us | 387.32 us | **200.71 us** | 1.58 ms | 1.17 ms | 132.85 ms |
| crowdfunding-success-2 | 489.31 us | 285.06 us | 304.67 us | 202.64 us | 2.06 ms | 7.52 ms | 7.74 ms | 384.52 us | 382.96 us | 387.29 us | **200.34 us** | 1.53 ms | 1.17 ms | 133.12 ms |
| crowdfunding-success-3 | 485.66 us | 282.74 us | 302.22 us | 203.89 us | 2.06 ms | 7.55 ms | 7.77 ms | 385.14 us | 377.70 us | 388.09 us | **203.34 us** | 1.56 ms | 1.17 ms | 133.30 ms |
| currency-1 | 499.10 us | 323.71 us | 363.35 us | 238.19 us | 2.11 ms | 6.23 ms | 6.35 ms | 429.12 us | 471.61 us | 512.78 us | **234.33 us** | 1.78 ms | 1.30 ms | 163.48 ms |
| escrow-redeem_1-1 | 714.88 us | 434.67 us | 485.41 us | 320.92 us | 2.83 ms | 9.43 ms | 9.46 ms | 579.29 us | 631.98 us | 669.37 us | **319.84 us** | 2.42 ms | 1.80 ms | 217.97 ms |
| escrow-redeem_1-2 | 709.55 us | 437.38 us | 482.96 us | **319.29 us** | 2.80 ms | 9.42 ms | 9.54 ms | 579.95 us | 649.35 us | 675.27 us | 319.46 us | 2.41 ms | 1.79 ms | 218.19 ms |
| escrow-redeem_2-1 | 751.98 us | 485.70 us | 557.55 us | **353.64 us** | 2.97 ms | 10.31 ms | 11.08 ms | 642.81 us | 732.64 us | 770.34 us | 355.17 us | 2.77 ms | 2.03 ms | 246.31 ms |
| escrow-redeem_2-2 | 773.16 us | 479.03 us | 547.36 us | **356.08 us** | 2.95 ms | 10.66 ms | 11.24 ms | 642.39 us | 731.90 us | 791.47 us | 364.00 us | 2.75 ms | 2.02 ms | 246.47 ms |
| escrow-redeem_2-3 | 754.02 us | 480.54 us | 560.30 us | **355.15 us** | 3.03 ms | 10.77 ms | 11.29 ms | 650.93 us | 721.05 us | 764.75 us | 355.66 us | 2.77 ms | 2.02 ms | 249.55 ms |
| escrow-refund-1 | 530.71 us | 255.93 us | 258.66 us | 199.10 us | 2.37 ms | 5.91 ms | 5.95 ms | 380.00 us | 341.49 us | 349.63 us | **185.14 us** | 1.35 ms | 996.10 us | 123.45 ms |
| future-increase-margin-1 | 514.83 us | 289.54 us | 364.03 us | 239.26 us | 2.10 ms | 6.13 ms | 6.57 ms | 429.94 us | 481.10 us | 514.31 us | **233.67 us** | 1.81 ms | 1.30 ms | 163.44 ms |
| future-increase-margin-2 | 865.66 us | 536.89 us | 717.10 us | **437.11 us** | 3.26 ms | 12.97 ms | 13.42 ms | 787.78 us | 952.35 us | 987.91 us | 442.87 us | 3.58 ms | 2.56 ms | 314.65 ms |
| future-increase-margin-3 | 866.13 us | 536.40 us | 729.33 us | **435.61 us** | 3.31 ms | 13.02 ms | 13.37 ms | 787.61 us | 955.24 us | 990.31 us | 441.01 us | 3.62 ms | 2.55 ms | 315.71 ms |
| future-increase-margin-4 | 1.35 ms | 652.31 us | 742.61 us | 543.28 us | 4.97 ms | 11.19 ms | 11.02 ms | 965.09 us | 1.03 ms | 1.07 ms | **511.29 us** | 3.68 ms | 2.65 ms | 339.52 ms |
| future-increase-margin-5 | 1.61 ms | 885.50 us | 1.12 ms | 788.64 us | 5.78 ms | 14.64 ms | 14.58 ms | 1.51 ms | 1.58 ms | 1.65 ms | **688.05 us** | 6.38 ms | 6.12 ms | 473.96 ms |
| future-pay-out-1 | 498.14 us | 288.68 us | 370.97 us | 239.78 us | 2.09 ms | 5.93 ms | 6.07 ms | 429.47 us | 477.14 us | 500.58 us | **233.35 us** | 1.79 ms | 1.32 ms | 165.72 ms |
| future-pay-out-2 | 884.09 us | 538.09 us | 717.12 us | **436.14 us** | 3.34 ms | 12.18 ms | 12.70 ms | 786.54 us | 938.99 us | 986.06 us | 460.10 us | 3.61 ms | 2.56 ms | 316.45 ms |
| future-pay-out-3 | 867.70 us | 543.58 us | 715.89 us | **445.18 us** | 3.28 ms | 12.33 ms | 12.80 ms | 787.85 us | 985.48 us | 986.17 us | 493.44 us | 3.56 ms | 2.57 ms | 323.10 ms |
| future-pay-out-4 | 1.61 ms | 884.04 us | 1.12 ms | 785.79 us | 5.53 ms | 14.49 ms | 15.02 ms | 1.51 ms | 1.59 ms | 1.73 ms | **713.99 us** | 6.12 ms | 6.03 ms | 473.62 ms |
| future-settle-early-1 | 498.17 us | 289.04 us | 364.51 us | **240.84 us** | 2.11 ms | 5.73 ms | 5.94 ms | 427.98 us | 481.34 us | 501.31 us | 241.00 us | 1.80 ms | 1.30 ms | 163.51 ms |
| future-settle-early-2 | 867.00 us | 546.11 us | 733.66 us | **438.13 us** | 3.27 ms | 12.31 ms | 12.63 ms | 787.51 us | 950.37 us | 983.65 us | 443.56 us | 3.56 ms | 2.62 ms | 314.61 ms |
| future-settle-early-3 | 870.51 us | 538.58 us | 745.79 us | **436.59 us** | 3.33 ms | 12.00 ms | 12.62 ms | 791.15 us | 986.24 us | 989.22 us | 444.15 us | 3.58 ms | 2.56 ms | 315.41 ms |
| future-settle-early-4 | 1.42 ms | 755.02 us | 894.41 us | 631.08 us | 5.13 ms | 11.99 ms | 12.70 ms | 1.23 ms | 1.22 ms | 1.34 ms | **553.22 us** | 5.02 ms | 5.24 ms | 370.54 ms |
| game-sm-success_1-1 | 1.00 ms | 530.14 us | 578.46 us | 426.24 us | 3.97 ms | 9.87 ms | 10.12 ms | 753.23 us | 763.86 us | 800.52 us | **401.38 us** | 2.87 ms | 2.13 ms | 262.29 ms |
| game-sm-success_1-2 | 382.99 us | 211.63 us | 280.09 us | 184.13 us | 1.60 ms | 6.74 ms | 6.82 ms | 340.21 us | 336.25 us | 332.43 us | **174.76 us** | 1.37 ms | 1.09 ms | 116.18 ms |
| game-sm-success_1-3 | 1.18 ms | 676.85 us | 885.68 us | **581.04 us** | 4.50 ms | 12.87 ms | 13.22 ms | 1.03 ms | 1.16 ms | 1.20 ms | 613.11 us | 4.19 ms | 3.16 ms | 399.28 ms |
| game-sm-success_1-4 | 415.16 us | 238.93 us | 312.53 us | 211.91 us | 1.65 ms | 7.60 ms | 7.83 ms | 381.01 us | 377.06 us | 379.57 us | **201.40 us** | 1.56 ms | 1.24 ms | 130.23 ms |
| game-sm-success_2-1 | 1.01 ms | 521.87 us | 589.78 us | **418.60 us** | 3.96 ms | 9.75 ms | 9.93 ms | 757.88 us | 755.61 us | 804.03 us | 424.55 us | 2.81 ms | 2.14 ms | 262.86 ms |
| game-sm-success_2-2 | 382.57 us | 211.37 us | 272.39 us | 183.69 us | 1.60 ms | 6.71 ms | 6.89 ms | 340.10 us | 334.90 us | 333.37 us | **172.52 us** | 1.36 ms | 1.09 ms | 116.43 ms |
| game-sm-success_2-3 | 1.18 ms | 700.54 us | 887.35 us | 589.50 us | 4.48 ms | 12.95 ms | 13.21 ms | 1.04 ms | 1.15 ms | 1.20 ms | **562.68 us** | 4.15 ms | 3.15 ms | 392.86 ms |
| game-sm-success_2-4 | 414.52 us | 233.95 us | 323.70 us | 204.52 us | 1.66 ms | 7.79 ms | 7.81 ms | 378.64 us | 372.04 us | 378.83 us | **193.81 us** | 1.66 ms | 1.24 ms | 130.70 ms |
| game-sm-success_2-5 | 1.18 ms | 673.73 us | 879.26 us | 578.60 us | 4.50 ms | 12.99 ms | 13.45 ms | 1.03 ms | 1.15 ms | 1.22 ms | **563.54 us** | 4.29 ms | 3.15 ms | 392.69 ms |
| game-sm-success_2-6 | 414.26 us | 236.95 us | 315.13 us | 201.75 us | 1.69 ms | 7.60 ms | 7.90 ms | 379.06 us | 377.15 us | 380.87 us | **192.15 us** | 1.62 ms | 1.24 ms | 130.20 ms |
| guardrail-sorted-large | 619.51 us | 470.84 us | 689.57 us | **351.18 us** | 2.12 ms | 10.82 ms | 12.07 ms | 563.22 us | 704.70 us | 745.23 us | 404.45 us | 4.48 ms | 2.63 ms | 222.66 ms |
| guardrail-sorted-small | 204.97 us | 119.96 us | 122.26 us | 95.06 us | 778.72 us | 1.38 ms | 1.54 ms | 158.32 us | 163.31 us | 171.42 us | **94.40 us** | 725.90 us | 514.70 us | 48.69 ms |
| guardrail-unsorted-large | 747.29 us | 624.10 us | 946.41 us | **436.96 us** | 2.40 ms | 12.59 ms | 13.52 ms | 730.90 us | 1.05 ms | 1.02 ms | 530.37 us | 5.53 ms | 3.37 ms | 308.28 ms |
| guardrail-unsorted-small | 204.57 us | 116.94 us | 120.09 us | 94.00 us | 775.80 us | 1.38 ms | 1.52 ms | 167.96 us | 158.99 us | 168.17 us | **92.44 us** | 703.00 us | 502.10 us | 47.46 ms |
| multisig-sm-01 | 1.09 ms | 553.98 us | 609.04 us | 451.77 us | 4.27 ms | 9.68 ms | 9.55 ms | 814.71 us | 805.19 us | 854.80 us | **429.49 us** | 2.93 ms | 2.20 ms | 287.60 ms |
| multisig-sm-02 | 1.09 ms | 544.67 us | 585.03 us | 444.25 us | 4.36 ms | 9.49 ms | 9.74 ms | 796.11 us | 792.01 us | 824.18 us | **432.11 us** | 2.94 ms | 2.19 ms | 271.82 ms |
| multisig-sm-03 | 1.10 ms | 556.52 us | 597.26 us | 444.33 us | 4.25 ms | 9.65 ms | 9.97 ms | 794.04 us | 798.98 us | 821.03 us | **428.70 us** | 2.94 ms | 2.20 ms | 274.94 ms |
| multisig-sm-04 | 1.09 ms | 563.11 us | 600.44 us | 449.92 us | 4.26 ms | 9.45 ms | 10.10 ms | 805.60 us | 815.52 us | 833.12 us | **429.99 us** | 3.00 ms | 2.22 ms | 276.45 ms |
| multisig-sm-05 | 1.22 ms | 655.16 us | 806.92 us | 571.01 us | 4.61 ms | 10.80 ms | 11.64 ms | 985.88 us | 1.12 ms | 1.17 ms | **530.24 us** | 3.77 ms | 2.86 ms | 360.56 ms |
| multisig-sm-06 | 1.10 ms | 554.15 us | 612.25 us | 450.75 us | 4.28 ms | 9.63 ms | 9.93 ms | 806.74 us | 823.11 us | 853.23 us | **429.54 us** | 2.97 ms | 2.20 ms | 278.31 ms |
| multisig-sm-07 | 1.08 ms | 537.50 us | 591.80 us | 445.25 us | 4.25 ms | 9.64 ms | 10.03 ms | 796.25 us | 804.82 us | 817.76 us | **422.81 us** | 2.95 ms | 2.19 ms | 275.27 ms |
| multisig-sm-08 | 1.09 ms | 554.39 us | 594.23 us | 444.80 us | 4.40 ms | 9.74 ms | 9.85 ms | 794.85 us | 785.21 us | 821.72 us | **427.82 us** | 2.90 ms | 2.20 ms | 275.26 ms |
| multisig-sm-09 | 1.10 ms | 553.18 us | 600.42 us | 445.83 us | 4.25 ms | 9.80 ms | 10.02 ms | 807.12 us | 802.65 us | 840.85 us | **429.86 us** | 2.99 ms | 2.22 ms | 282.92 ms |
| multisig-sm-10 | 1.21 ms | 658.43 us | 806.57 us | 560.15 us | 4.59 ms | 11.18 ms | 11.52 ms | 987.93 us | 1.07 ms | 1.14 ms | **529.95 us** | 3.90 ms | 2.87 ms | 361.16 ms |
| ping-pong-1 | 901.73 us | 462.33 us | 492.83 us | 384.74 us | 3.65 ms | 8.25 ms | 8.51 ms | 674.07 us | 673.72 us | 695.87 us | **353.29 us** | 2.45 ms | 1.84 ms | 233.54 ms |
| ping-pong-2 | 912.27 us | 463.18 us | 506.09 us | 372.67 us | 3.66 ms | 8.35 ms | 8.42 ms | 688.49 us | 676.51 us | 697.12 us | **360.74 us** | 2.47 ms | 1.85 ms | 234.19 ms |
| ping-pong_2-1 | 786.53 us | 361.81 us | 342.96 us | 281.68 us | 3.35 ms | 6.32 ms | 6.70 ms | 509.39 us | 467.55 us | 494.80 us | **261.16 us** | 1.80 ms | 1.33 ms | 172.80 ms |
| prism-1 | 343.50 us | 191.21 us | 233.29 us | 161.07 us | 1.46 ms | 5.61 ms | 5.64 ms | 297.75 us | 289.29 us | 291.57 us | **149.35 us** | 1.20 ms | 934.30 us | 100.68 ms |
| prism-2 | 1.06 ms | 540.44 us | 623.02 us | 431.20 us | 3.99 ms | 10.66 ms | 10.88 ms | 787.53 us | 819.99 us | 833.16 us | **414.12 us** | 2.90 ms | 2.26 ms | 274.17 ms |
| prism-3 | 613.30 us | 378.80 us | 518.73 us | 325.55 us | 2.42 ms | 9.27 ms | 9.79 ms | 577.32 us | 645.46 us | 685.15 us | **312.66 us** | 2.44 ms | 1.86 ms | 214.85 ms |
| pubkey-1 | 329.68 us | 176.09 us | 202.72 us | 144.89 us | 1.51 ms | 4.88 ms | 4.99 ms | 269.11 us | 253.14 us | 252.67 us | **135.27 us** | 1.09 ms | 811.90 us | 90.81 ms |
| stablecoin_1-1 | 2.08 ms | 1.08 ms | 1.26 ms | 977.01 us | 6.36 ms | 16.48 ms | 17.20 ms | 1.75 ms | 1.82 ms | 1.94 ms | **779.99 us** | 7.61 ms | 9.46 ms | 475.47 ms |
| stablecoin_1-2 | 379.69 us | 208.30 us | 273.75 us | 182.14 us | 1.62 ms | 6.82 ms | 6.91 ms | 335.17 us | 331.65 us | 327.73 us | **169.11 us** | 1.41 ms | 1.07 ms | 114.64 ms |
| stablecoin_1-3 | 2.15 ms | 1.18 ms | 1.44 ms | 1.11 ms | 6.74 ms | 18.46 ms | 18.02 ms | 1.93 ms | 2.03 ms | 2.16 ms | **876.26 us** | 8.40 ms | 9.94 ms | 538.99 ms |
| stablecoin_1-4 | 391.06 us | 219.30 us | 289.57 us | 193.72 us | 1.66 ms | 7.06 ms | 7.28 ms | 349.19 us | 341.71 us | 361.00 us | **177.36 us** | 1.48 ms | 1.13 ms | 119.43 ms |
| stablecoin_1-5 | 2.44 ms | 1.40 ms | 1.77 ms | 1.37 ms | 7.14 ms | 21.79 ms | 21.89 ms | 2.41 ms | 2.51 ms | 2.63 ms | **1.09 ms** | 10.19 ms | 11.39 ms | 651.08 ms |
| stablecoin_1-6 | 436.22 us | 250.52 us | 349.65 us | 223.94 us | 1.78 ms | 8.69 ms | 9.17 ms | 405.13 us | 403.90 us | 420.08 us | **206.95 us** | 1.78 ms | 1.34 ms | 140.63 ms |
| stablecoin_2-1 | 2.01 ms | 1.09 ms | 1.24 ms | 984.25 us | 6.32 ms | 16.60 ms | 16.80 ms | 1.75 ms | 1.80 ms | 1.87 ms | **787.49 us** | 7.56 ms | 9.19 ms | 475.31 ms |
| stablecoin_2-2 | 379.60 us | 207.90 us | 274.67 us | 183.04 us | 1.58 ms | 6.51 ms | 6.95 ms | 337.77 us | 331.23 us | 329.93 us | **169.84 us** | 1.42 ms | 1.17 ms | 114.18 ms |
| stablecoin_2-3 | 2.15 ms | 1.18 ms | 1.42 ms | 1.10 ms | 6.79 ms | 18.06 ms | 18.28 ms | 1.99 ms | 2.11 ms | 2.12 ms | **878.85 us** | 8.24 ms | 10.55 ms | 532.27 ms |
| stablecoin_2-4 | 390.99 us | 219.47 us | 285.63 us | 190.04 us | 1.67 ms | 7.11 ms | 7.42 ms | 350.53 us | 348.50 us | 357.38 us | **176.85 us** | 1.48 ms | 1.14 ms | 120.86 ms |
| token-account-1 | 449.36 us | 243.59 us | 292.33 us | 205.19 us | 1.95 ms | 5.01 ms | 5.28 ms | 363.91 us | 383.61 us | 396.49 us | **194.13 us** | 1.45 ms | 1.07 ms | 133.51 ms |
| token-account-2 | 555.70 us | 331.66 us | 461.95 us | **282.31 us** | 2.21 ms | 8.11 ms | 8.36 ms | 510.92 us | 577.93 us | 609.28 us | 283.29 us | 2.26 ms | 1.65 ms | 201.78 ms |
| uniswap-1 | 615.58 us | 389.02 us | 570.08 us | **330.02 us** | 2.49 ms | 7.88 ms | 8.12 ms | 604.39 us | 760.88 us | 792.88 us | 341.23 us | 2.76 ms | 1.97 ms | 257.08 ms |
| uniswap-2 | 485.19 us | 269.05 us | 332.50 us | 226.84 us | 2.04 ms | 6.60 ms | 6.73 ms | 406.79 us | 423.19 us | 443.97 us | **216.57 us** | 1.65 ms | 1.23 ms | 144.55 ms |
| uniswap-3 | 2.53 ms | 1.51 ms | 2.07 ms | **1.30 ms** | 7.35 ms | 25.23 ms | 26.02 ms | 2.49 ms | 2.75 ms | 3.02 ms | 1.42 ms | 10.78 ms | 8.16 ms | 889.34 ms |
| uniswap-4 | 526.74 us | 316.89 us | 448.85 us | 276.65 us | 1.98 ms | 11.15 ms | 11.76 ms | 512.37 us | 535.86 us | 551.48 us | **263.07 us** | 2.14 ms | 1.75 ms | 179.26 ms |
| uniswap-5 | 1.95 ms | 1.16 ms | 1.50 ms | **923.87 us** | 6.21 ms | 21.09 ms | 21.78 ms | 1.66 ms | 1.95 ms | 2.02 ms | 957.60 us | 7.72 ms | 5.70 ms | 611.06 ms |
| uniswap-6 | 511.92 us | 307.88 us | 432.26 us | 263.44 us | 1.94 ms | 10.57 ms | 11.24 ms | 493.62 us | 524.60 us | 524.18 us | **254.53 us** | 2.20 ms | 1.68 ms | 179.87 ms |
| vesting-1 | 706.85 us | 392.78 us | 497.99 us | **325.74 us** | 2.86 ms | 7.68 ms | 8.05 ms | 577.48 us | 656.42 us | 691.62 us | 329.43 us | 2.42 ms | 1.76 ms | 222.54 ms |

## Eval tier: evaluate a decoded program

The program is decoded before timing; each iteration evaluates it. JIT VMs compile before timing too.

### Summary (geometric mean across all scripts)

*Note: VMs that fail or skip a script are assigned the slowest competitor's time for that script.*

| VM | Language | Geo Mean | vs Fastest |
|---|---|---|---|
| **llvm-uplc post-JIT execution (C++ / LLVM)** | C++ / LLVM | 162.78 us | 1.00x |
| **Scalus UPLC→JVM JIT (Scala / JVM)** | Scala / JVM | 187.46 us | 1.15x |
| **Amaru UPLC CEK (Rust)** | Rust | 248.04 us | 1.52x |
| **Plutigo CEK (Go)** | Go | 251.49 us | 1.54x |
| **Scalus CEK (Scala / JVM)** | Scala / JVM | 305.69 us | 1.88x |
| **plutus-core CEK (Haskell / GHC)** | Haskell / GHC | 306.66 us | 1.88x |
| **Bean CEK (Java / JVM)** | Java / JVM | 412.89 us | 2.54x |
| **Plutuz CEK (Zig)** | Zig | 451.54 us | 2.77x |
| **Chrysalis CEK (C# / .NET)** | C# / .NET | 501.52 us | 3.08x |
| **Chrysalis CEK (C# / .NET AOT)** | C# / .NET AOT | 525.92 us | 3.23x |
| **Aiken UPLC CEK (Rust)** | Rust | 794.48 us | 4.88x |
| **Julc CEK (Java / GraalVM)** | Java / GraalVM | 1.02 ms | 6.28x |
| **blaze-plutus CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 1.68 ms | 10.29x |
| **blaze-plutus CEK (TypeScript / Node V8)** | TypeScript / Node V8 | 1.78 ms | 10.95x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT)** | TypeScript / Bun AOT | 7.95 ms | 48.82x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 8.08 ms | 49.61x |
| **opshin CEK (Python / CPython)** | Python / CPython | 204.18 ms | 1254.34x |

#### Script Coverage

| VM | Passed | Failed | Missing | Total |
|---|---|---|---|---|
| llvm-uplc post-JIT execution (C++ / LLVM) | 89 | 0 | 0 | 89 |
| Scalus UPLC→JVM JIT (Scala / JVM) | 89 | 0 | 0 | 89 |
| Amaru UPLC CEK (Rust) | 89 | 0 | 0 | 89 |
| Plutigo CEK (Go) | 89 | 0 | 0 | 89 |
| Scalus CEK (Scala / JVM) | 89 | 0 | 0 | 89 |
| plutus-core CEK (Haskell / GHC) | 89 | 0 | 0 | 89 |
| Bean CEK (Java / JVM) | 89 | 0 | 0 | 89 |
| Plutuz CEK (Zig) | 89 | 0 | 0 | 89 |
| Chrysalis CEK (C# / .NET) | 89 | 0 | 0 | 89 |
| Chrysalis CEK (C# / .NET AOT) | 89 | 0 | 0 | 89 |
| Aiken UPLC CEK (Rust) | 89 | 0 | 0 | 89 |
| Julc CEK (Java / GraalVM) | 78 | 11 | 0 | 89 |
| blaze-plutus CEK (TypeScript / Bun JSC) | 89 | 0 | 0 | 89 |
| blaze-plutus CEK (TypeScript / Node V8) | 89 | 0 | 0 | 89 |
| Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | 89 | 0 | 0 | 89 |
| Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | 89 | 0 | 0 | 89 |
| opshin CEK (Python / CPython) | 89 | 0 | 0 | 89 |

### Per-Script Results

| Script | plutus-core CEK (Haskell / GHC) | Scalus UPLC→JVM JIT (Scala / JVM) | Scalus CEK (Scala / JVM) | Julc CEK (Java / GraalVM) | Bean CEK (Java / JVM) | llvm-uplc post-JIT execution (C++ / LLVM) | Amaru UPLC CEK (Rust) | Aiken UPLC CEK (Rust) | Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | Plutuz CEK (Zig) | Chrysalis CEK (C# / .NET) | Chrysalis CEK (C# / .NET AOT) | Plutigo CEK (Go) | blaze-plutus CEK (TypeScript / Bun JSC) | blaze-plutus CEK (TypeScript / Node V8) | opshin CEK (Python / CPython) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| auction_1-1 | 136.19 us | **65.61 us** | 119.12 us | 236.01 us | 177.75 us | 69.96 us | 116.94 us | 372.34 us | 3.63 ms | 3.71 ms | 214.16 us | 218.40 us | 227.62 us | 110.52 us | 738.30 us | 881.50 us | 95.71 ms |
| auction_1-2 | 469.11 us | 1.35 ms | 432.04 us | 771.84 us | 717.27 us | **273.62 us** | 422.31 us | 1.37 ms | 6.90 ms | 6.32 ms | 741.11 us | 859.75 us | 952.47 us | 432.30 us | 2.51 ms | 2.60 ms | 355.05 ms |
| auction_1-3 | 458.63 us | 1.10 ms | 426.56 us | 788.51 us | 713.00 us | **268.87 us** | 427.33 us | 1.36 ms | 7.44 ms | 6.70 ms | 729.77 us | 868.40 us | 964.19 us | 424.54 us | 2.56 ms | 2.60 ms | 354.49 ms |
| auction_1-4 | 173.85 us | **45.79 us** | 149.91 us | 285.00 us | 230.26 us | 87.45 us | 143.50 us | 458.87 us | 5.30 ms | 5.00 ms | 276.48 us | 275.55 us | 280.91 us | 138.76 us | 997.40 us | 1.08 ms | 116.32 ms |
| auction_2-1 | 137.55 us | **40.68 us** | 117.56 us | 232.65 us | 179.62 us | 71.64 us | 114.67 us | 365.48 us | 3.85 ms | 3.62 ms | 213.41 us | 213.06 us | 225.12 us | 110.76 us | 776.00 us | 839.20 us | 94.96 ms |
| auction_2-2 | 463.31 us | 1.09 ms | 439.00 us | 786.52 us | 701.05 us | **275.61 us** | 418.26 us | 1.38 ms | 8.61 ms | 6.44 ms | 732.40 us | 876.10 us | 952.77 us | 440.86 us | 2.60 ms | 2.56 ms | 353.86 ms |
| auction_2-3 | 589.26 us | 1.02 ms | 547.85 us | 980.26 us | 926.26 us | **343.07 us** | 545.24 us | 1.79 ms | 12.83 ms | 8.24 ms | 949.13 us | 1.17 ms | 1.25 ms | 550.27 us | 3.44 ms | 3.35 ms | 455.55 ms |
| auction_2-4 | 460.44 us | 771.17 us | 423.55 us | 780.42 us | 703.70 us | **268.35 us** | 416.51 us | 1.38 ms | 10.55 ms | 7.02 ms | 722.37 us | 867.11 us | 952.39 us | 423.43 us | 2.67 ms | 2.77 ms | 361.62 ms |
| auction_2-5 | 173.29 us | **43.42 us** | 152.18 us | 289.76 us | 227.74 us | 86.84 us | 147.12 us | 461.65 us | 7.32 ms | 5.16 ms | 276.50 us | 273.78 us | 281.23 us | 139.11 us | 1.01 ms | 1.07 ms | 116.03 ms |
| coop-1 | 176.81 us | **41.38 us** | 180.08 us | FAIL | 251.03 us | 92.38 us | 119.52 us | 403.56 us | 8.57 ms | 6.02 ms | 287.69 us | 258.77 us | 277.83 us | 147.97 us | 1.08 ms | 1.23 ms | 109.53 ms |
| coop-2 | 573.65 us | **156.44 us** | 586.12 us | FAIL | 829.17 us | 290.63 us | 373.20 us | 1.31 ms | 28.34 ms | 19.28 ms | 794.97 us | 832.04 us | 878.92 us | 474.82 us | 3.25 ms | 3.79 ms | 325.97 ms |
| coop-3 | 1.54 ms | **687.85 us** | 1.91 ms | FAIL | 2.77 ms | 934.68 us | 1.20 ms | 4.59 ms | 36.86 ms | 24.38 ms | 2.37 ms | 2.95 ms | 3.13 ms | 1.55 ms | 9.96 ms | 9.47 ms | 1.13 s |
| coop-4 | 721.72 us | **242.24 us** | 754.25 us | FAIL | 1.04 ms | 387.74 us | 476.05 us | 1.73 ms | 24.01 ms | 17.03 ms | 968.19 us | 1.10 ms | 1.13 ms | 598.70 us | 4.33 ms | 4.37 ms | 411.47 ms |
| coop-5 | 312.86 us | **88.63 us** | 320.65 us | FAIL | 443.98 us | 168.65 us | 209.50 us | 757.99 us | 12.35 ms | 8.53 ms | 440.61 us | 451.55 us | 484.25 us | 252.30 us | 1.94 ms | 1.95 ms | 197.76 ms |
| coop-6 | 530.04 us | **142.95 us** | 551.66 us | FAIL | 773.96 us | 263.35 us | 347.33 us | 1.24 ms | 26.41 ms | 18.49 ms | 822.47 us | 744.52 us | 789.03 us | 441.59 us | 3.44 ms | 3.48 ms | 301.08 ms |
| coop-7 | 251.02 us | **53.32 us** | 254.03 us | FAIL | 322.06 us | 126.71 us | 166.36 us | 576.29 us | 12.08 ms | 9.53 ms | 413.02 us | 355.98 us | 372.67 us | 208.20 us | 1.66 ms | 1.67 ms | 148.90 ms |
| crowdfunding-success-1 | 166.09 us | **36.51 us** | 137.88 us | 261.18 us | 205.63 us | 84.90 us | 125.18 us | 434.46 us | 6.38 ms | 6.41 ms | 238.65 us | 263.40 us | 254.60 us | 129.97 us | 946.10 us | 941.50 us | 111.75 ms |
| crowdfunding-success-2 | 163.81 us | **39.05 us** | 137.75 us | 263.63 us | 207.78 us | 85.02 us | 124.52 us | 431.05 us | 6.30 ms | 6.42 ms | 238.09 us | 252.51 us | 254.58 us | 130.85 us | 947.10 us | 936.50 us | 111.70 ms |
| crowdfunding-success-3 | 163.88 us | **39.49 us** | 138.32 us | 261.67 us | 205.68 us | 84.94 us | 126.29 us | 429.64 us | 6.43 ms | 6.30 ms | 238.60 us | 252.70 us | 250.04 us | 130.35 us | 956.00 us | 939.90 us | 111.28 ms |
| currency-1 | 182.44 us | **57.02 us** | 172.91 us | 315.46 us | 277.07 us | 107.29 us | 160.57 us | 544.13 us | 5.31 ms | 5.10 ms | 284.73 us | 348.83 us | 361.05 us | 166.62 us | 1.09 ms | 1.07 ms | 143.13 ms |
| escrow-redeem_1-1 | 261.33 us | **86.74 us** | 233.72 us | 421.47 us | 366.19 us | 148.25 us | 217.02 us | 750.75 us | 8.06 ms | 7.85 ms | 386.26 us | 450.26 us | 474.87 us | 230.85 us | 1.36 ms | 1.47 ms | 191.36 ms |
| escrow-redeem_1-2 | 261.24 us | **88.99 us** | 233.62 us | 422.23 us | 372.26 us | 151.37 us | 214.31 us | 743.06 us | 8.03 ms | 7.74 ms | 387.40 us | 447.73 us | 474.33 us | 231.67 us | 1.38 ms | 1.47 ms | 190.44 ms |
| escrow-redeem_2-1 | 310.24 us | **99.59 us** | 272.89 us | 474.00 us | 441.42 us | 170.65 us | 247.82 us | 872.89 us | 9.21 ms | 8.67 ms | 448.65 us | 526.90 us | 551.67 us | 266.45 us | 1.63 ms | 1.70 ms | 220.12 ms |
| escrow-redeem_2-2 | 300.08 us | **101.81 us** | 271.05 us | 475.40 us | 426.63 us | 169.39 us | 246.46 us | 861.88 us | 9.12 ms | 9.00 ms | 451.51 us | 537.52 us | 558.11 us | 266.51 us | 1.62 ms | 1.70 ms | 221.57 ms |
| escrow-redeem_2-3 | 299.78 us | **106.21 us** | 270.54 us | 478.50 us | 430.07 us | 169.20 us | 248.06 us | 855.46 us | 9.21 ms | 9.10 ms | 458.86 us | 542.09 us | 554.89 us | 266.30 us | 1.63 ms | 1.70 ms | 219.34 ms |
| escrow-refund-1 | 123.14 us | **34.25 us** | 102.22 us | 231.86 us | 157.68 us | 67.48 us | 95.25 us | 334.69 us | 4.35 ms | 4.37 ms | 180.30 us | 185.10 us | 189.49 us | 100.16 us | 633.80 us | 695.60 us | 95.83 ms |
| future-increase-margin-1 | 180.81 us | **57.36 us** | 172.82 us | 315.45 us | 277.81 us | 107.63 us | 160.14 us | 542.77 us | 4.71 ms | 4.54 ms | 286.84 us | 344.89 us | 367.14 us | 166.60 us | 1.04 ms | 1.07 ms | 143.25 ms |
| future-increase-margin-2 | 389.49 us | **182.69 us** | 376.18 us | 627.30 us | 583.45 us | 219.85 us | 327.46 us | 1.17 ms | 11.64 ms | 11.35 ms | 591.41 us | 719.16 us | 758.29 us | 350.70 us | 2.20 ms | 2.21 ms | 289.36 ms |
| future-increase-margin-3 | 388.32 us | **163.11 us** | 387.25 us | 612.84 us | 590.37 us | 219.91 us | 330.95 us | 1.15 ms | 11.60 ms | 12.39 ms | 590.59 us | 704.15 us | 758.54 us | 350.39 us | 2.21 ms | 2.21 ms | 288.35 ms |
| future-increase-margin-4 | 356.60 us | 633.11 us | 379.76 us | 659.93 us | 553.17 us | **217.78 us** | 341.72 us | 1.08 ms | 8.82 ms | 9.38 ms | 591.67 us | 677.86 us | 713.67 us | 337.38 us | 1.99 ms | 2.01 ms | 286.76 ms |
| future-increase-margin-5 | 611.63 us | 1.66 ms | 711.72 us | 1.08 ms | 922.28 us | **382.11 us** | 589.40 us | 1.70 ms | 12.14 ms | 12.90 ms | 1.14 ms | 1.17 ms | 1.27 ms | 515.45 us | 3.70 ms | 5.30 ms | 422.33 ms |
| future-pay-out-1 | 181.06 us | **60.64 us** | 177.54 us | 317.06 us | 283.75 us | 106.50 us | 162.63 us | 541.43 us | 4.96 ms | 5.03 ms | 286.89 us | 346.32 us | 366.65 us | 166.16 us | 1.08 ms | 1.06 ms | 143.17 ms |
| future-pay-out-2 | 391.28 us | **175.41 us** | 380.67 us | 623.34 us | 572.79 us | 223.19 us | 326.91 us | 1.13 ms | 10.85 ms | 11.44 ms | 591.04 us | 720.16 us | 760.57 us | 349.97 us | 2.27 ms | 2.21 ms | 288.52 ms |
| future-pay-out-3 | 390.59 us | **154.20 us** | 373.22 us | 608.56 us | 564.52 us | 223.09 us | 326.30 us | 1.14 ms | 10.83 ms | 11.36 ms | 592.00 us | 698.01 us | 758.02 us | 350.09 us | 2.29 ms | 2.21 ms | 288.69 ms |
| future-pay-out-4 | 600.92 us | 1.66 ms | 571.45 us | 1.08 ms | 908.09 us | **381.20 us** | 578.38 us | 1.69 ms | 12.29 ms | 12.60 ms | 1.16 ms | 1.18 ms | 1.26 ms | 518.41 us | 3.76 ms | 5.29 ms | 421.45 ms |
| future-settle-early-1 | 181.52 us | **56.34 us** | 175.56 us | 316.17 us | 275.73 us | 107.55 us | 159.66 us | 541.20 us | 4.81 ms | 4.76 ms | 286.79 us | 343.98 us | 365.20 us | 169.58 us | 1.02 ms | 1.06 ms | 143.62 ms |
| future-settle-early-2 | 392.28 us | **165.79 us** | 371.06 us | 625.03 us | 573.44 us | 222.38 us | 324.71 us | 1.14 ms | 10.85 ms | 11.12 ms | 590.86 us | 717.37 us | 757.72 us | 351.95 us | 2.16 ms | 2.22 ms | 295.19 ms |
| future-settle-early-3 | 390.36 us | **148.32 us** | 392.39 us | 639.79 us | 582.17 us | 220.56 us | 334.28 us | 1.14 ms | 11.02 ms | 11.30 ms | 591.66 us | 728.75 us | 764.28 us | 350.61 us | 2.18 ms | 2.20 ms | 288.28 ms |
| future-settle-early-4 | 470.09 us | 1.48 ms | 483.75 us | 861.56 us | 685.65 us | **299.93 us** | 436.87 us | 1.30 ms | 10.10 ms | 10.40 ms | 812.39 us | 858.71 us | 918.74 us | 382.04 us | 2.84 ms | 4.58 ms | 318.50 ms |
| game-sm-success_1-1 | 295.77 us | 395.91 us | 351.16 us | 518.29 us | 414.05 us | **170.97 us** | 254.86 us | 827.00 us | 7.64 ms | 7.87 ms | 456.95 us | 500.74 us | 534.38 us | 263.06 us | 1.57 ms | 1.62 ms | 219.41 ms |
| game-sm-success_1-2 | 159.23 us | **35.03 us** | 148.61 us | 251.41 us | 202.73 us | 76.12 us | 125.12 us | 413.22 us | 5.85 ms | 6.12 ms | 235.54 us | 249.59 us | 245.93 us | 120.44 us | 852.20 us | 926.30 us | 101.30 ms |
| game-sm-success_1-3 | 506.89 us | 723.82 us | 518.21 us | 775.28 us | 711.71 us | **270.90 us** | 413.35 us | 1.36 ms | 10.49 ms | 10.88 ms | 732.43 us | 866.38 us | 925.71 us | 423.60 us | 2.64 ms | 2.58 ms | 349.64 ms |
| game-sm-success_1-4 | 212.42 us | **39.60 us** | 203.88 us | 283.20 us | 233.89 us | 86.75 us | 143.87 us | 473.34 us | 7.01 ms | 7.19 ms | 273.40 us | 277.58 us | 303.78 us | 140.12 us | 954.40 us | 1.08 ms | 114.99 ms |
| game-sm-success_2-1 | 320.20 us | 372.71 us | 310.60 us | 516.00 us | 413.15 us | **171.00 us** | 257.21 us | 823.86 us | 7.43 ms | 8.13 ms | 457.57 us | 514.62 us | 531.51 us | 264.28 us | 1.52 ms | 1.60 ms | 218.91 ms |
| game-sm-success_2-2 | 180.17 us | **34.37 us** | 150.41 us | 249.21 us | 197.50 us | 76.17 us | 125.00 us | 391.28 us | 5.80 ms | 6.44 ms | 244.57 us | 235.68 us | 245.37 us | 120.44 us | 838.30 us | 923.90 us | 101.19 ms |
| game-sm-success_2-3 | 547.27 us | 662.07 us | 490.46 us | 772.54 us | 687.27 us | **269.87 us** | 414.59 us | 1.36 ms | 10.55 ms | 11.63 ms | 729.42 us | 868.96 us | 935.54 us | 438.49 us | 2.54 ms | 2.57 ms | 348.87 ms |
| game-sm-success_2-4 | 236.40 us | **40.58 us** | 288.83 us | 285.98 us | 236.77 us | 87.18 us | 144.08 us | 455.15 us | 7.06 ms | 7.47 ms | 272.71 us | 282.14 us | 284.67 us | 139.90 us | 986.20 us | 1.08 ms | 114.94 ms |
| game-sm-success_2-5 | 557.31 us | 688.62 us | 880.29 us | 778.04 us | 695.83 us | **276.00 us** | 415.17 us | 1.35 ms | 10.63 ms | 11.01 ms | 729.42 us | 874.45 us | 938.81 us | 428.38 us | 2.60 ms | 2.56 ms | 354.39 ms |
| game-sm-success_2-6 | 217.49 us | **40.65 us** | 322.79 us | 285.45 us | 225.82 us | 88.36 us | 145.25 us | 451.26 us | 6.82 ms | 7.24 ms | 272.45 us | 279.00 us | 289.63 us | 140.23 us | 994.20 us | 1.07 ms | 115.10 ms |
| guardrail-sorted-large | 376.82 us | **229.69 us** | 753.46 us | FAIL | 529.43 us | 309.05 us | 236.87 us | 840.36 us | 10.59 ms | 11.60 ms | 444.94 us | 554.87 us | 611.14 us | 290.42 us | 2.14 ms | 2.12 ms | 205.31 ms |
| guardrail-sorted-small | 72.79 us | 82.83 us | 92.05 us | FAIL | 85.94 us | **26.02 us** | 44.68 us | 164.74 us | 785.33 us | 823.06 us | 79.10 us | 93.12 us | 93.99 us | 50.71 us | 367.80 us | 363.40 us | 37.70 ms |
| guardrail-unsorted-large | 1.04 ms | **297.22 us** | 594.44 us | FAIL | 751.41 us | 372.91 us | 319.69 us | 1.14 ms | 12.39 ms | 13.34 ms | 607.17 us | 826.35 us | 859.17 us | 417.93 us | 3.14 ms | 2.92 ms | 291.30 ms |
| guardrail-unsorted-small | 114.93 us | 81.40 us | 112.73 us | FAIL | 80.20 us | **25.20 us** | 44.74 us | 161.22 us | 738.26 us | 801.90 us | 76.55 us | 79.18 us | 90.64 us | 49.32 us | 365.80 us | 353.50 us | 36.96 ms |
| multisig-sm-01 | 606.61 us | 464.50 us | 310.47 us | 535.06 us | 434.16 us | **182.27 us** | 275.09 us | 867.20 us | 7.24 ms | 7.53 ms | 474.40 us | 544.53 us | 571.86 us | 278.32 us | 1.72 ms | 1.64 ms | 232.91 ms |
| multisig-sm-02 | 463.30 us | 622.09 us | 532.44 us | 522.59 us | 428.08 us | **173.24 us** | 265.95 us | 869.48 us | 7.13 ms | 7.53 ms | 460.72 us | 510.82 us | 554.41 us | 273.31 us | 1.67 ms | 1.60 ms | 228.66 ms |
| multisig-sm-03 | 334.18 us | 642.04 us | 505.08 us | 533.54 us | 433.60 us | **174.61 us** | 272.09 us | 856.60 us | 7.33 ms | 7.50 ms | 478.10 us | 531.26 us | 555.89 us | 283.57 us | 1.68 ms | 1.61 ms | 228.62 ms |
| multisig-sm-04 | 345.87 us | 672.55 us | 367.18 us | 527.88 us | 432.11 us | **176.95 us** | 270.47 us | 858.97 us | 7.37 ms | 7.71 ms | 467.50 us | 532.53 us | 568.51 us | 278.30 us | 1.71 ms | 1.63 ms | 229.73 ms |
| multisig-sm-05 | 444.95 us | 996.24 us | 442.58 us | 744.84 us | 626.03 us | **243.71 us** | 383.41 us | 1.22 ms | 9.00 ms | 9.44 ms | 651.17 us | 785.11 us | 830.51 us | 379.84 us | 2.41 ms | 2.26 ms | 315.83 ms |
| multisig-sm-06 | 302.78 us | 487.15 us | 312.36 us | 537.98 us | 446.00 us | **176.51 us** | 274.67 us | 870.30 us | 7.14 ms | 7.63 ms | 472.35 us | 549.23 us | 568.27 us | 277.52 us | 1.71 ms | 1.63 ms | 232.69 ms |
| multisig-sm-07 | 295.74 us | 612.99 us | 296.81 us | 529.35 us | 423.61 us | **173.70 us** | 264.97 us | 848.03 us | 7.27 ms | 7.57 ms | 458.56 us | 494.66 us | 558.40 us | 273.05 us | 1.70 ms | 1.60 ms | 230.39 ms |
| multisig-sm-08 | 304.09 us | 611.74 us | 313.15 us | 534.10 us | 429.83 us | **175.62 us** | 273.50 us | 853.21 us | 7.00 ms | 7.68 ms | 465.43 us | 527.62 us | 559.78 us | 274.93 us | 1.68 ms | 1.61 ms | 228.70 ms |
| multisig-sm-09 | 302.09 us | 655.58 us | 314.27 us | 545.33 us | 435.31 us | **183.19 us** | 275.89 us | 866.30 us | 7.49 ms | 7.67 ms | 469.46 us | 545.38 us | 562.96 us | 277.95 us | 1.71 ms | 1.63 ms | 230.90 ms |
| multisig-sm-10 | 409.71 us | 1.05 ms | 421.77 us | 720.85 us | 624.30 us | **243.90 us** | 386.89 us | 1.23 ms | 9.00 ms | 9.30 ms | 659.07 us | 783.34 us | 833.66 us | 379.41 us | 2.42 ms | 2.26 ms | 315.76 ms |
| ping-pong-1 | 257.61 us | 258.34 us | 264.11 us | 440.13 us | 351.15 us | **146.74 us** | 217.07 us | 716.76 us | 5.96 ms | 6.35 ms | 397.94 us | 437.32 us | 459.68 us | 226.10 us | 1.44 ms | 1.36 ms | 193.91 ms |
| ping-pong-2 | 246.88 us | 290.16 us | 262.71 us | 446.47 us | 337.31 us | **150.31 us** | 219.06 us | 727.62 us | 6.10 ms | 6.44 ms | 390.38 us | 422.66 us | 462.11 us | 225.81 us | 1.31 ms | 1.36 ms | 193.95 ms |
| ping-pong_2-1 | 153.55 us | **90.14 us** | 156.50 us | 301.89 us | 208.06 us | 93.64 us | 131.30 us | 445.36 us | 4.71 ms | 4.76 ms | 231.91 us | 260.43 us | 263.61 us | 137.63 us | 812.20 us | 866.80 us | 132.43 ms |
| prism-1 | 125.97 us | **30.59 us** | 133.32 us | 213.80 us | 167.35 us | 64.99 us | 103.80 us | 325.41 us | 4.89 ms | 5.00 ms | 197.46 us | 201.27 us | 205.92 us | 100.89 us | 698.70 us | 773.30 us | 86.02 ms |
| prism-2 | 312.32 us | 375.66 us | 327.22 us | 552.66 us | 427.69 us | **182.58 us** | 270.32 us | 862.15 us | 8.38 ms | 8.89 ms | 490.21 us | 549.85 us | 577.32 us | 279.23 us | 1.66 ms | 1.73 ms | 233.79 ms |
| prism-3 | 271.32 us | **94.01 us** | 276.83 us | 448.97 us | 402.07 us | 155.31 us | 240.30 us | 765.50 us | 8.20 ms | 8.69 ms | 435.04 us | 488.53 us | 519.71 us | 241.30 us | 1.55 ms | 1.60 ms | 195.66 ms |
| pubkey-1 | 109.49 us | **25.13 us** | 112.54 us | 186.43 us | 139.34 us | 56.59 us | 87.21 us | 292.97 us | 4.19 ms | 4.42 ms | 167.12 us | 166.53 us | 169.28 us | 85.80 us | 645.70 us | 654.50 us | 76.29 ms |
| stablecoin_1-1 | 746.79 us | 2.65 ms | 792.98 us | 1.39 ms | 1.02 ms | **437.26 us** | 718.31 us | 1.71 ms | 13.06 ms | 14.68 ms | 1.26 ms | 1.39 ms | 1.39 ms | 575.32 us | 4.76 ms | 8.24 ms | 420.72 ms |
| stablecoin_1-2 | 148.54 us | **34.52 us** | 142.49 us | 239.72 us | 195.97 us | 77.95 us | 122.20 us | 384.22 us | 5.84 ms | 6.49 ms | 230.87 us | 236.22 us | 234.69 us | 117.67 us | 836.50 us | 900.60 us | 99.09 ms |
| stablecoin_1-3 | 841.54 us | 2.79 ms | 886.34 us | 1.60 ms | 1.19 ms | **476.13 us** | 845.14 us | 1.96 ms | 15.19 ms | 15.79 ms | 1.48 ms | 1.77 ms | 1.62 ms | 666.77 us | 4.98 ms | 9.08 ms | 468.28 ms |
| stablecoin_1-4 | 156.57 us | **36.38 us** | 150.88 us | 257.37 us | 202.35 us | 81.48 us | 133.91 us | 409.19 us | 6.51 ms | 6.77 ms | 245.54 us | 246.78 us | 256.19 us | 125.10 us | 915.80 us | 957.60 us | 104.42 ms |
| stablecoin_1-5 | 1.05 ms | 2.86 ms | 1.12 ms | 2.02 ms | 1.52 ms | **565.24 us** | 1.12 ms | 2.48 ms | 18.72 ms | 19.54 ms | 1.96 ms | 2.02 ms | 2.14 ms | 858.35 us | 6.62 ms | 10.47 ms | 585.13 ms |
| stablecoin_1-6 | 191.56 us | **43.08 us** | 186.37 us | 305.36 us | 252.46 us | 100.34 us | 156.21 us | 495.33 us | 8.12 ms | 8.38 ms | 301.03 us | 300.47 us | 309.21 us | 157.00 us | 1.16 ms | 1.18 ms | 125.23 ms |
| stablecoin_2-1 | 748.11 us | 2.68 ms | 779.50 us | 1.39 ms | 983.96 us | **437.22 us** | 734.41 us | 1.71 ms | 13.74 ms | 14.53 ms | 1.26 ms | 1.44 ms | 1.39 ms | 574.60 us | 4.67 ms | 8.17 ms | 409.19 ms |
| stablecoin_2-2 | 148.06 us | **34.59 us** | 144.78 us | 244.26 us | 197.99 us | 77.77 us | 123.12 us | 385.44 us | 6.06 ms | 6.49 ms | 231.36 us | 233.94 us | 237.61 us | 119.21 us | 885.40 us | 907.00 us | 99.45 ms |
| stablecoin_2-3 | 842.93 us | 2.76 ms | 884.59 us | 1.58 ms | 1.16 ms | **474.79 us** | 859.80 us | 1.95 ms | 15.18 ms | 15.75 ms | 1.48 ms | 1.56 ms | 1.63 ms | 668.65 us | 5.33 ms | 8.94 ms | 468.07 ms |
| stablecoin_2-4 | 156.70 us | **35.23 us** | 151.65 us | 262.66 us | 208.65 us | 81.66 us | 133.15 us | 406.25 us | 6.25 ms | 6.85 ms | 245.01 us | 251.39 us | 256.57 us | 124.94 us | 953.80 us | 959.30 us | 108.81 ms |
| token-account-1 | 142.67 us | **45.80 us** | 147.50 us | 258.84 us | 207.71 us | 83.69 us | 137.46 us | 414.97 us | 3.98 ms | 4.24 ms | 221.35 us | 256.58 us | 266.96 us | 126.09 us | 858.30 us | 826.60 us | 109.62 ms |
| token-account-2 | 245.95 us | **70.37 us** | 252.36 us | 390.92 us | 365.93 us | 140.79 us | 221.92 us | 706.22 us | 7.03 ms | 7.22 ms | 376.55 us | 451.87 us | 476.80 us | 219.27 us | 1.53 ms | 1.62 ms | 183.88 ms |
| uniswap-1 | 278.01 us | **96.46 us** | 304.86 us | 485.28 us | 467.51 us | 169.48 us | 482.13 us | 917.07 us | 6.73 ms | 6.98 ms | 458.45 us | 568.08 us | 638.64 us | 271.38 us | 1.71 ms | 1.87 ms | 238.23 ms |
| uniswap-2 | 167.43 us | **50.87 us** | 171.00 us | 294.69 us | 230.12 us | 95.96 us | 157.50 us | 464.11 us | 5.39 ms | 5.56 ms | 264.88 us | 303.40 us | 314.46 us | 146.39 us | 911.60 us | 1.01 ms | 124.44 ms |
| uniswap-3 | 1.24 ms | 1.04 ms | 1.30 ms | 1.96 ms | 1.88 ms | **609.53 us** | 1.11 ms | 3.31 ms | 23.01 ms | 23.58 ms | 2.09 ms | 2.34 ms | 2.53 ms | 1.18 ms | 7.17 ms | 7.31 ms | 847.51 ms |
| uniswap-4 | 245.38 us | **58.36 us** | 246.67 us | 388.86 us | 315.26 us | 129.01 us | 205.83 us | 631.89 us | 10.75 ms | 11.42 ms | 394.06 us | 419.51 us | 411.67 us | 207.16 us | 1.46 ms | 1.55 ms | 160.59 ms |
| uniswap-5 | 857.82 us | 805.78 us | 888.08 us | 1.33 ms | 1.23 ms | **421.74 us** | 705.22 us | 2.17 ms | 18.41 ms | 19.20 ms | 1.29 ms | 1.47 ms | 1.60 ms | 772.43 us | 4.89 ms | 4.90 ms | 557.20 ms |
| uniswap-6 | 256.69 us | **54.43 us** | 235.98 us | 376.17 us | 314.06 us | 124.01 us | 196.54 us | 613.17 us | 10.06 ms | 10.60 ms | 377.89 us | 396.44 us | 396.39 us | 195.97 us | 1.40 ms | 1.48 ms | 156.63 ms |
| vesting-1 | 295.68 us | 195.10 us | 265.97 us | 428.02 us | 369.16 us | **156.24 us** | 217.61 us | 753.76 us | 6.50 ms | 6.64 ms | 383.71 us | 462.39 us | 496.07 us | 240.33 us | 1.48 ms | 1.42 ms | 200.22 ms |

---
*Generated by [cardano-plutus-vm-benchmark](https://github.com/blinklabs-io/cardano-plutus-vm-benchmark)*