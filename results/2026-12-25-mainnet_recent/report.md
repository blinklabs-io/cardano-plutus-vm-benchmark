# Cardano Plutus VM Benchmark Results

**Date:** 2026-12-25

**Corpus:** Mainnet validators (`mainnet_recent`): every script of 40 of 522 transactions (102 of 1360 programs), selected with seed 1. The per-script tables list every program measured.

## Environment
```
date: 2026-12-25T00:19:41+00:00
kernel: 6.8.0-155-generic
cpu: Intel(R) Core(TM) i7-6700 CPU @ 3.40GHz (x86_64)
cores: 8
memory: 15Gi
corpus: mainnet_recent (102 of 1360 programs from 40 of 522 transactions, sample 40, seed 1; list in corpus.txt)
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

### Per transaction (geometric mean of 40 transaction totals)

*Each VM's time for a transaction is the sum of its times for every script the transaction runs. A VM that fails any script fails the transaction, which is assigned the slowest competitor's total.*

| VM | Language | Geo Mean | vs Fastest | Failed transactions |
|---|---|---|---|---|
| **Plutigo CEK (Go)** | Go | 340.09 us | 1.00x | 0 |
| **Amaru UPLC CEK (Rust)** | Rust | 340.65 us | 1.00x | 0 |
| **Bean CEK (Java / JVM)** | Java / JVM | 393.51 us | 1.16x | 0 |
| **Scalus CEK (Scala / JVM)** | Scala / JVM | 406.57 us | 1.20x | 0 |
| **Chrysalis CEK (C# / .NET)** | C# / .NET | 526.75 us | 1.55x | 0 |
| **Chrysalis CEK (C# / .NET AOT)** | C# / .NET AOT | 542.15 us | 1.59x | 0 |
| **Plutuz CEK (Zig)** | Zig | 846.34 us | 2.49x | 0 |
| **plutus-core CEK (Haskell / GHC)** | Haskell / GHC | 907.54 us | 2.67x | 0 |
| **blaze-plutus CEK (TypeScript / Node V8)** | TypeScript / Node V8 | 1.66 ms | 4.87x | 0 |
| **blaze-plutus CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 2.06 ms | 6.06x | 0 |
| **Aiken UPLC CEK (Rust)** | Rust | 3.88 ms | 11.40x | 0 |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 9.28 ms | 27.28x | 0 |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT)** | TypeScript / Bun AOT | 9.44 ms | 27.76x | 0 |
| **opshin CEK (Python / CPython)** | Python / CPython | 133.51 ms | 392.56x | 1 |

### Summary (geometric mean across all scripts)

*Note: VMs that fail or skip a script are assigned the slowest competitor's time for that script.*

| VM | Language | Geo Mean | vs Fastest |
|---|---|---|---|
| **Plutigo CEK (Go)** | Go | 132.73 us | 1.00x |
| **Bean CEK (Java / JVM)** | Java / JVM | 133.43 us | 1.01x |
| **Amaru UPLC CEK (Rust)** | Rust | 138.29 us | 1.04x |
| **Scalus CEK (Scala / JVM)** | Scala / JVM | 165.40 us | 1.25x |
| **Chrysalis CEK (C# / .NET)** | C# / .NET | 204.57 us | 1.54x |
| **Chrysalis CEK (C# / .NET AOT)** | C# / .NET AOT | 209.08 us | 1.58x |
| **Plutuz CEK (Zig)** | Zig | 285.70 us | 2.15x |
| **plutus-core CEK (Haskell / GHC)** | Haskell / GHC | 397.34 us | 2.99x |
| **blaze-plutus CEK (TypeScript / Node V8)** | TypeScript / Node V8 | 594.22 us | 4.48x |
| **blaze-plutus CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 783.35 us | 5.90x |
| **Aiken UPLC CEK (Rust)** | Rust | 1.88 ms | 14.16x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 3.61 ms | 27.18x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT)** | TypeScript / Bun AOT | 3.68 ms | 27.70x |
| **opshin CEK (Python / CPython)** | Python / CPython | 57.77 ms | 435.23x |

#### Script Coverage

| VM | Passed | Failed | Missing | Total |
|---|---|---|---|---|
| Plutigo CEK (Go) | 102 | 0 | 0 | 102 |
| Bean CEK (Java / JVM) | 102 | 0 | 0 | 102 |
| Amaru UPLC CEK (Rust) | 102 | 0 | 0 | 102 |
| Scalus CEK (Scala / JVM) | 102 | 0 | 0 | 102 |
| Chrysalis CEK (C# / .NET) | 102 | 0 | 0 | 102 |
| Chrysalis CEK (C# / .NET AOT) | 102 | 0 | 0 | 102 |
| Plutuz CEK (Zig) | 102 | 0 | 0 | 102 |
| plutus-core CEK (Haskell / GHC) | 102 | 0 | 0 | 102 |
| blaze-plutus CEK (TypeScript / Node V8) | 102 | 0 | 0 | 102 |
| blaze-plutus CEK (TypeScript / Bun JSC) | 102 | 0 | 0 | 102 |
| Aiken UPLC CEK (Rust) | 102 | 0 | 0 | 102 |
| Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | 102 | 0 | 0 | 102 |
| Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | 102 | 0 | 0 | 102 |
| opshin CEK (Python / CPython) | 101 | 1 | 0 | 102 |

### Per-Script Results

| Script | plutus-core CEK (Haskell / GHC) | Scalus CEK (Scala / JVM) | Bean CEK (Java / JVM) | Amaru UPLC CEK (Rust) | Aiken UPLC CEK (Rust) | Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | Plutuz CEK (Zig) | Chrysalis CEK (C# / .NET) | Chrysalis CEK (C# / .NET AOT) | Plutigo CEK (Go) | blaze-plutus CEK (TypeScript / Bun JSC) | blaze-plutus CEK (TypeScript / Node V8) | opshin CEK (Python / CPython) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 04cb6786e24f2690d94e908b31b02213b0befe91ac58923ac57951726df25cc9-spend-1 | 30.30 us | 13.34 us | **10.13 us** | 11.45 us | 194.32 us | 258.17 us | 267.44 us | 27.98 us | 15.43 us | 14.97 us | 10.66 us | 53.10 us | 39.00 us | 3.33 ms |
| 0fc112573cf010b19921588bbc2b86a62e66b980e891ef482fd3e310c6d4ace8-spend-0 | 30.21 us | 13.25 us | **10.35 us** | 11.59 us | 194.61 us | 261.44 us | 282.22 us | 27.73 us | 15.41 us | 15.19 us | 10.50 us | 51.00 us | 36.70 us | 3.33 ms |
| 1fa35fdb02def65d70348c4a0a1a3b749a93c8f267dc8b531347936388028a18-spend-0 | 1.45 ms | 663.28 us | 742.41 us | 591.91 us | 5.45 ms | 11.45 ms | 14.38 ms | 1.99 ms | 980.79 us | 1.10 ms | **555.82 us** | 3.68 ms | 3.46 ms | 269.66 ms |
| 1fa35fdb02def65d70348c4a0a1a3b749a93c8f267dc8b531347936388028a18-spend-2 | 88.54 us | 37.25 us | **28.40 us** | 32.13 us | 548.96 us | 1.01 ms | 1.00 ms | 37.30 us | 42.10 us | 42.08 us | 29.80 us | 166.30 us | 102.50 us | 9.64 ms |
| 1fa35fdb02def65d70348c4a0a1a3b749a93c8f267dc8b531347936388028a18-spend-3 | 86.84 us | 36.82 us | **28.65 us** | 31.76 us | 543.37 us | 1.01 ms | 1.01 ms | 37.30 us | 41.53 us | 41.94 us | 29.84 us | 160.90 us | 102.50 us | 9.98 ms |
| 206ac25b32f1ff0becac4a4ca788f833910b0fc2ad0ed3507577f89ed40a1f3d-spend-0 | 1.20 ms | 715.14 us | 860.93 us | **561.94 us** | 4.13 ms | 14.98 ms | 15.44 ms | 1.87 ms | 963.60 us | 1.03 ms | 669.91 us | 4.12 ms | 3.69 ms | 261.86 ms |
| 206ac25b32f1ff0becac4a4ca788f833910b0fc2ad0ed3507577f89ed40a1f3d-spend-1 | 153.90 us | 56.82 us | **35.72 us** | 53.20 us | 944.02 us | 1.35 ms | 1.37 ms | 107.38 us | 63.94 us | 64.66 us | 46.71 us | 261.90 us | 169.40 us | 18.49 ms |
| 316b997bb14d86e3fa1af6dc4898b307f4ff182c1d511462cd3f455362836e47-spend-0 | 773.51 us | 257.14 us | **175.71 us** | 212.69 us | 3.19 ms | 3.57 ms | 3.98 ms | 398.07 us | 333.55 us | 359.78 us | 191.36 us | 993.50 us | 746.20 us | 97.16 ms |
| 316b997bb14d86e3fa1af6dc4898b307f4ff182c1d511462cd3f455362836e47-withdraw-0 | 1.15 ms | 720.23 us | 676.09 us | **509.89 us** | 3.69 ms | 10.18 ms | 10.58 ms | 824.46 us | 813.01 us | 838.48 us | 612.92 us | 3.86 ms | 3.08 ms | 187.91 ms |
| 3598b54af22fda534e594138b0703ff7971c24c75a63190ec303a3ce497ab244-spend-0 | 30.29 us | 13.34 us | **10.21 us** | 11.33 us | 198.01 us | 342.46 us | 333.92 us | 30.23 us | 15.36 us | 15.47 us | 10.55 us | 57.40 us | 38.70 us | 3.34 ms |
| 37a68e7227267dc3ee41b94949c45a84a5c2a8d01cb1dc646333618af9eaee63-spend-0 | 79.01 us | 32.81 us | **27.11 us** | 29.13 us | 493.32 us | 904.74 us | 899.79 us | 35.76 us | 39.55 us | 38.66 us | 27.57 us | 152.30 us | 107.80 us | 9.33 ms |
| 37a68e7227267dc3ee41b94949c45a84a5c2a8d01cb1dc646333618af9eaee63-spend-1 | 1.30 ms | 570.87 us | 588.13 us | 480.59 us | 5.22 ms | 11.41 ms | 11.61 ms | 1.71 ms | 776.63 us | 846.99 us | **460.59 us** | 2.91 ms | 2.52 ms | 227.59 ms |
| 3cff44e46e2d4712017a72cd2fe5272270af0f55745fec48b74442fd017df379-spend-0 | 473.55 us | 254.74 us | 299.32 us | **203.31 us** | 2.07 ms | 7.41 ms | 7.49 ms | 627.08 us | 344.79 us | 351.10 us | 220.42 us | 1.43 ms | 1.17 ms | 99.02 ms |
| 3e3b0282bf031ff6fc34d7706ecba6c2dfb7676cf53d7d54f5fb9c1c5991753c-spend-1 | 1.31 ms | 571.86 us | 590.09 us | 478.66 us | 5.22 ms | 11.37 ms | 11.81 ms | 1.71 ms | 764.87 us | 808.64 us | **462.02 us** | 2.91 ms | 2.49 ms | 226.44 ms |
| 3e3b0282bf031ff6fc34d7706ecba6c2dfb7676cf53d7d54f5fb9c1c5991753c-spend-2 | 80.74 us | 32.86 us | **26.98 us** | 29.35 us | 491.73 us | 888.98 us | 909.79 us | 36.25 us | 39.57 us | 40.73 us | 27.89 us | 151.10 us | 108.40 us | 9.35 ms |
| 43dfbfbefaa184ed1010ecd05c2f5b96dd29bc062d08bc97f26187a1bd30738f-spend-0 | 74.86 us | 23.79 us | **19.99 us** | 24.46 us | 376.11 us | 554.42 us | 550.32 us | 34.88 us | 33.25 us | 33.39 us | 22.73 us | 117.60 us | 88.20 us | 10.03 ms |
| 4d0688efbb6c86bed339d4e32c6d6bac32cd12f7b58a3f05ed6c1946c6abaa7f-spend-0 | 1.20 ms | 584.73 us | 674.92 us | **505.69 us** | 4.31 ms | 18.81 ms | 19.22 ms | 1.03 ms | 879.29 us | 894.57 us | 525.29 us | 3.36 ms | 2.83 ms | 248.98 ms |
| 4d0688efbb6c86bed339d4e32c6d6bac32cd12f7b58a3f05ed6c1946c6abaa7f-spend-1 | 1.58 ms | 608.04 us | 613.74 us | 540.45 us | 5.41 ms | 18.07 ms | 18.03 ms | 1.15 ms | 937.67 us | 946.55 us | **502.52 us** | 3.14 ms | 2.58 ms | 263.79 ms |
| 4d0688efbb6c86bed339d4e32c6d6bac32cd12f7b58a3f05ed6c1946c6abaa7f-spend-3 | 530.72 us | 295.21 us | 354.35 us | **256.25 us** | 2.10 ms | 10.22 ms | 10.27 ms | 559.25 us | 423.57 us | 419.39 us | 256.31 us | 1.72 ms | 1.39 ms | 111.86 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-0 | 376.64 us | 149.79 us | **91.93 us** | 112.93 us | 2.06 ms | 2.73 ms | 2.78 ms | 209.65 us | 158.93 us | 164.60 us | 102.38 us | 609.10 us | 437.80 us | 52.68 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-1 | 374.80 us | 149.88 us | **91.52 us** | 112.52 us | 2.07 ms | 2.72 ms | 2.80 ms | 209.33 us | 158.86 us | 162.35 us | 104.02 us | 608.50 us | 442.50 us | 52.71 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-2 | 374.71 us | 149.23 us | **91.66 us** | 112.46 us | 2.06 ms | 2.70 ms | 2.81 ms | 209.51 us | 156.77 us | 163.46 us | 102.53 us | 600.50 us | 439.00 us | 53.78 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-4 | 267.39 us | 93.20 us | **53.29 us** | 81.02 us | 1.58 ms | 1.98 ms | 1.99 ms | 145.10 us | 108.69 us | 108.46 us | 74.92 us | 401.60 us | 287.20 us | 35.73 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-withdraw-0 | 2.42 ms | 1.25 ms | 1.57 ms | **1.11 ms** | 7.35 ms | 37.74 ms | 38.02 ms | 4.04 ms | 1.92 ms | 1.97 ms | 1.21 ms | 7.98 ms | 6.79 ms | 481.37 ms |
| 5580e04420083bd288188d7eef5c40398d334a4fba8b066a7f1b91e89c57e478-spend-0 | 1.72 ms | 715.44 us | 672.71 us | 581.89 us | 6.15 ms | 15.43 ms | 15.54 ms | 1.33 ms | 853.98 us | 882.43 us | **556.71 us** | 3.25 ms | 2.83 ms | 253.22 ms |
| 5580e04420083bd288188d7eef5c40398d334a4fba8b066a7f1b91e89c57e478-spend-1 | 216.68 us | 73.82 us | **43.43 us** | 66.54 us | 1.28 ms | 1.27 ms | 1.36 ms | 108.86 us | 88.10 us | 89.92 us | 58.46 us | 324.40 us | 229.40 us | 30.44 ms |
| 5580e04420083bd288188d7eef5c40398d334a4fba8b066a7f1b91e89c57e478-withdraw-0 | 79.54 us | 36.36 us | **29.83 us** | 30.10 us | 470.77 us | 1.26 ms | 1.26 ms | 35.76 us | 40.40 us | 40.67 us | 30.28 us | 167.70 us | 116.80 us | 9.14 ms |
| 56c90a79fb6c5d5fcdfa7306c93f458ce90b97a8d4109b271a0c2d21e987b345-spend-1 | 331.53 us | 161.95 us | 201.57 us | **140.94 us** | 1.46 ms | 6.36 ms | 6.39 ms | 327.79 us | 220.11 us | 226.90 us | 154.73 us | 975.70 us | 795.00 us | 64.19 ms |
| 56c90a79fb6c5d5fcdfa7306c93f458ce90b97a8d4109b271a0c2d21e987b345-spend-3 | 186.46 us | 78.07 us | 95.87 us | 75.03 us | 943.36 us | 2.60 ms | 2.61 ms | 134.50 us | 111.14 us | 110.40 us | **73.98 us** | 479.80 us | 368.60 us | 31.91 ms |
| 5c86af86bef9773d582ed641789add4c32df3dbd442a2d7a523239006e721928-spend-0 | 237.14 us | 80.79 us | **44.94 us** | 70.87 us | 1.39 ms | 1.46 ms | 1.49 ms | 136.01 us | 93.12 us | 96.97 us | 63.84 us | 345.30 us | 248.00 us | 32.18 ms |
| 5c86af86bef9773d582ed641789add4c32df3dbd442a2d7a523239006e721928-spend-2 | 348.18 us | 135.10 us | **85.26 us** | 102.53 us | 1.90 ms | 2.26 ms | 2.28 ms | 200.59 us | 144.96 us | 153.67 us | 94.29 us | 541.50 us | 404.60 us | 51.07 ms |
| 5c86af86bef9773d582ed641789add4c32df3dbd442a2d7a523239006e721928-withdraw-0 | 1.80 ms | 774.62 us | 806.74 us | **646.04 us** | 6.44 ms | 18.84 ms | 19.07 ms | 1.90 ms | 1.01 ms | 1.06 ms | 651.35 us | 4.26 ms | 3.42 ms | 291.88 ms |
| 5cf5f0fb43ef1f8664b037e06b8265b51b6857ab2e8c626fc2fa10a4157f9cdb-spend-0 | 348.85 us | 135.53 us | **86.65 us** | 103.99 us | 1.91 ms | 2.27 ms | 2.33 ms | 201.37 us | 147.00 us | 155.72 us | 92.65 us | 560.70 us | 406.90 us | 50.90 ms |
| 5cf5f0fb43ef1f8664b037e06b8265b51b6857ab2e8c626fc2fa10a4157f9cdb-spend-1 | 237.40 us | 78.85 us | **46.10 us** | 70.72 us | 1.40 ms | 1.50 ms | 1.54 ms | 136.67 us | 94.31 us | 92.67 us | 64.19 us | 357.50 us | 252.50 us | 32.34 ms |
| 5cf5f0fb43ef1f8664b037e06b8265b51b6857ab2e8c626fc2fa10a4157f9cdb-withdraw-0 | 1.87 ms | 788.88 us | 828.58 us | **647.63 us** | 6.30 ms | 19.34 ms | 19.46 ms | 1.99 ms | 1.03 ms | 1.09 ms | 660.74 us | 4.27 ms | 3.47 ms | 298.64 ms |
| 5e1d902963b3cef77bd9bff968f8f93229853319bc7e606302094a80ac4e8bbc-spend-1 | 30.28 us | 13.49 us | **10.31 us** | 11.03 us | 193.78 us | 340.16 us | 342.80 us | 29.90 us | 15.31 us | 15.05 us | 10.49 us | 56.40 us | 38.70 us | 3.33 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-0 | 378.69 us | 149.98 us | **93.77 us** | 113.18 us | 2.09 ms | 2.80 ms | 2.85 ms | 209.31 us | 171.21 us | 165.38 us | 102.26 us | 632.50 us | 439.70 us | 53.00 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-2 | 266.93 us | 95.73 us | **53.87 us** | 81.35 us | 1.60 ms | 1.99 ms | 2.10 ms | 145.11 us | 106.15 us | 107.09 us | 75.04 us | 424.20 us | 289.70 us | 34.15 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-3 | 377.93 us | 152.10 us | **93.08 us** | 114.12 us | 2.09 ms | 2.79 ms | 2.84 ms | 209.21 us | 159.86 us | 162.31 us | 102.51 us | 621.60 us | 441.40 us | 52.85 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-4 | 378.40 us | 151.04 us | **93.37 us** | 114.48 us | 2.07 ms | 2.87 ms | 2.86 ms | 209.08 us | 160.65 us | 164.18 us | 102.35 us | 599.20 us | 439.20 us | 56.31 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-withdraw-0 | 2.37 ms | 1.22 ms | 1.62 ms | **1.09 ms** | 7.36 ms | 37.32 ms | 37.42 ms | 4.06 ms | 1.89 ms | 1.94 ms | 1.21 ms | 8.01 ms | 6.76 ms | 476.77 ms |
| 81af9388c7fb7f1a557c802069ab2f8cae1b441dc46e3755d98e10c825a672f4-spend-0 | 732.55 us | 237.51 us | **161.86 us** | 197.66 us | 2.94 ms | 3.13 ms | 3.24 ms | 386.90 us | 311.17 us | 313.60 us | 174.90 us | 931.40 us | 694.40 us | 94.67 ms |
| 81af9388c7fb7f1a557c802069ab2f8cae1b441dc46e3755d98e10c825a672f4-withdraw-0 | 1.08 ms | 701.25 us | 663.56 us | **503.45 us** | 3.45 ms | 9.67 ms | 9.74 ms | 822.51 us | 806.07 us | 838.82 us | 595.34 us | 3.81 ms | 3.03 ms | 186.77 ms |
| 8524a1608a92eeb70d670b153789a0344de435bf46ffa21720cae67355d70c08-spend-1 | 349.45 us | 136.09 us | **84.72 us** | 105.64 us | 1.90 ms | 2.24 ms | 2.30 ms | 201.58 us | 146.99 us | 151.10 us | 92.14 us | 559.10 us | 404.60 us | 51.03 ms |
| 8524a1608a92eeb70d670b153789a0344de435bf46ffa21720cae67355d70c08-spend-2 | 236.25 us | 80.04 us | **45.06 us** | 69.93 us | 1.38 ms | 1.46 ms | 1.51 ms | 136.61 us | 92.55 us | 96.52 us | 63.73 us | 357.50 us | 246.00 us | 32.17 ms |
| 8524a1608a92eeb70d670b153789a0344de435bf46ffa21720cae67355d70c08-withdraw-0 | 1.80 ms | 770.53 us | 795.49 us | **642.16 us** | 6.30 ms | 18.73 ms | 19.14 ms | 1.90 ms | 1.03 ms | 1.05 ms | 653.84 us | 4.22 ms | 3.43 ms | 291.62 ms |
| 8864ea90e54f74150e7f58d4680e9b9a0959ace4d7048a942cd7a2adfb0a3e3d-spend-0 | 89.45 us | 33.54 us | **28.27 us** | 31.05 us | 467.95 us | 904.53 us | 920.33 us | 60.58 us | 44.03 us | 43.98 us | 30.60 us | 165.70 us | 114.20 us | 11.66 ms |
| 8864ea90e54f74150e7f58d4680e9b9a0959ace4d7048a942cd7a2adfb0a3e3d-withdraw-0 | 338.96 us | 169.56 us | 200.58 us | **142.65 us** | 1.36 ms | 4.26 ms | 4.36 ms | 355.04 us | 236.00 us | 238.42 us | 150.16 us | 906.30 us | 748.60 us | 66.88 ms |
| 89553182a5487bd6705877584384095e764058416d9561ebd6ae9b7701ed9b01-spend-0 | 237.93 us | 79.37 us | **44.50 us** | 70.31 us | 1.44 ms | 1.47 ms | 1.52 ms | 135.76 us | 95.65 us | 98.21 us | 63.91 us | 350.00 us | 245.20 us | 32.13 ms |
| 89553182a5487bd6705877584384095e764058416d9561ebd6ae9b7701ed9b01-spend-1 | 348.48 us | 135.02 us | **84.51 us** | 105.58 us | 1.89 ms | 2.27 ms | 2.37 ms | 200.42 us | 145.47 us | 149.64 us | 92.25 us | 567.70 us | 402.10 us | 50.84 ms |
| 89553182a5487bd6705877584384095e764058416d9561ebd6ae9b7701ed9b01-withdraw-0 | 1.80 ms | 784.12 us | 802.62 us | **638.88 us** | 6.36 ms | 18.94 ms | 18.47 ms | 1.91 ms | 1.01 ms | 1.06 ms | 670.82 us | 4.13 ms | 3.44 ms | 291.72 ms |
| 8d8b269e8998bbc54b0a770089ee9f36bf5a48eff7c1cdc7c92872b928c0d7c8-spend-1 | 1.72 ms | 739.41 us | 691.20 us | 594.28 us | 6.23 ms | 16.26 ms | 16.40 ms | 1.39 ms | 849.12 us | 875.53 us | **575.51 us** | 3.42 ms | 2.95 ms | 258.59 ms |
| 8d8b269e8998bbc54b0a770089ee9f36bf5a48eff7c1cdc7c92872b928c0d7c8-spend-2 | 218.99 us | 76.14 us | **44.61 us** | 66.41 us | 1.30 ms | 1.33 ms | 1.36 ms | 109.36 us | 90.48 us | 90.86 us | 58.85 us | 336.20 us | 232.60 us | 30.70 ms |
| 8d8b269e8998bbc54b0a770089ee9f36bf5a48eff7c1cdc7c92872b928c0d7c8-withdraw-0 | 83.05 us | 37.24 us | 32.34 us | **30.80 us** | 475.32 us | 1.34 ms | 1.35 ms | 37.45 us | 43.23 us | 43.53 us | 31.76 us | 181.50 us | 125.40 us | 9.77 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-0 | 377.06 us | 149.97 us | **92.94 us** | 112.84 us | 2.12 ms | 2.81 ms | 2.84 ms | 209.25 us | 157.98 us | 165.34 us | 102.34 us | 620.60 us | 440.90 us | 54.84 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-1 | 389.16 us | 153.04 us | **93.89 us** | 116.61 us | 2.09 ms | 2.81 ms | 2.86 ms | 209.19 us | 159.83 us | 164.74 us | 102.41 us | 620.00 us | 445.50 us | 53.98 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-2 | 266.72 us | 96.11 us | **52.54 us** | 81.43 us | 1.60 ms | 2.02 ms | 2.04 ms | 145.00 us | 117.21 us | 112.17 us | 75.17 us | 426.10 us | 285.00 us | 34.07 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-3 | 378.41 us | 151.21 us | **93.54 us** | 112.93 us | 2.09 ms | 2.81 ms | 2.86 ms | 208.81 us | 159.68 us | 165.84 us | 102.52 us | 622.10 us | 441.60 us | 53.05 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-withdraw-0 | 2.46 ms | 1.24 ms | 1.54 ms | **1.10 ms** | 7.38 ms | 36.52 ms | 36.50 ms | 3.93 ms | 1.86 ms | 1.95 ms | 1.18 ms | 8.00 ms | 6.74 ms | 475.06 ms |
| 9821e1defa09d0e9407e4ce6622ead240125df3df75fba63539c55afd841d6f8-spend-1 | 30.19 us | 13.25 us | **10.22 us** | 11.44 us | 193.41 us | 341.31 us | 338.30 us | 30.14 us | 15.53 us | 15.10 us | 10.50 us | 57.30 us | 38.70 us | 3.33 ms |
| 9b456b77cfc279bd3d80822b553952720e452fddc05c47cac387f1d4f6da6700-spend-1 | 29.99 us | 13.12 us | **10.21 us** | 11.15 us | 198.88 us | 336.05 us | 334.32 us | 30.09 us | 15.40 us | 15.28 us | 10.69 us | 52.70 us | 38.70 us | 3.33 ms |
| 9d61863e3a770cc83ec05bccd87b25c28eba22f423a0a63acbeea17fa23e5499-spend-0 | 722.53 us | 238.78 us | **162.10 us** | 205.32 us | 2.96 ms | 3.19 ms | 3.39 ms | 388.85 us | 316.28 us | 316.27 us | 175.60 us | 875.20 us | 701.30 us | 94.38 ms |
| 9d61863e3a770cc83ec05bccd87b25c28eba22f423a0a63acbeea17fa23e5499-withdraw-0 | 1.04 ms | 621.67 us | 592.77 us | **457.22 us** | 3.43 ms | 9.43 ms | 9.48 ms | 753.34 us | 734.60 us | 765.53 us | 533.05 us | 2.93 ms | 2.63 ms | 175.40 ms |
| a640b437d8b74eb832e1eb42b537419ef29ae4a7f027781817810ab3891217cf-spend-0 | 345.89 us | 134.07 us | **84.56 us** | 102.70 us | 1.89 ms | 2.31 ms | 2.32 ms | 202.86 us | 143.71 us | 149.12 us | 92.41 us | 520.50 us | 405.50 us | 51.00 ms |
| a640b437d8b74eb832e1eb42b537419ef29ae4a7f027781817810ab3891217cf-spend-2 | 235.78 us | 79.96 us | **45.32 us** | 70.51 us | 1.39 ms | 1.47 ms | 1.51 ms | 136.59 us | 95.42 us | 98.19 us | 63.77 us | 355.70 us | 246.00 us | 32.21 ms |
| a640b437d8b74eb832e1eb42b537419ef29ae4a7f027781817810ab3891217cf-withdraw-0 | 1.85 ms | 777.54 us | 801.44 us | **639.22 us** | 6.33 ms | 18.81 ms | 19.22 ms | 1.90 ms | 1.01 ms | 1.06 ms | 657.88 us | 4.16 ms | 3.43 ms | 294.13 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-spend-0 | 249.00 us | 85.98 us | **48.53 us** | 74.19 us | 1.49 ms | 1.62 ms | 1.68 ms | 140.22 us | 98.96 us | 102.15 us | 68.25 us | 372.00 us | 259.80 us | 32.80 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-spend-1 | 357.23 us | 144.05 us | **89.43 us** | 109.44 us | 1.95 ms | 2.41 ms | 2.45 ms | 206.54 us | 148.18 us | 157.41 us | 96.59 us | 580.20 us | 413.70 us | 51.34 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-spend-3 | 246.92 us | 85.57 us | **48.10 us** | 74.68 us | 1.46 ms | 1.62 ms | 1.68 ms | 140.12 us | 99.25 us | 102.71 us | 67.90 us | 370.90 us | 262.00 us | 32.73 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-withdraw-0 | 1.95 ms | 873.01 us | 969.51 us | **743.75 us** | 6.57 ms | 22.62 ms | 23.12 ms | 2.24 ms | 1.17 ms | 1.21 ms | 751.81 us | 4.60 ms | 4.12 ms | 326.89 ms |
| b045c8789a4d7d250c7971e12d4bd0a7e423015e18489e91b1d42967c0c1aea6-spend-0 | 510.98 us | 237.42 us | 293.45 us | **185.21 us** | 1.88 ms | 5.19 ms | 5.10 ms | 348.86 us | 352.17 us | 363.71 us | 203.35 us | 1.46 ms | 1.16 ms | FAIL |
| beaa9d1683d7bdde24a920f2561b0b9dbe90b652c18b3e59154cfd222c5f696f-spend-1 | 199.08 us | 89.76 us | 111.72 us | **83.71 us** | 979.31 us | 3.19 ms | 3.21 ms | 152.54 us | 127.15 us | 133.08 us | 87.17 us | 548.30 us | 451.50 us | 37.18 ms |
| beaa9d1683d7bdde24a920f2561b0b9dbe90b652c18b3e59154cfd222c5f696f-spend-3 | 341.73 us | 164.28 us | 200.30 us | **142.51 us** | 1.46 ms | 6.47 ms | 6.60 ms | 365.24 us | 223.22 us | 237.81 us | 156.97 us | 1.00 ms | 805.30 us | 65.72 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-mint-0 | 541.37 us | 196.56 us | **147.32 us** | 172.32 us | 2.47 ms | 3.25 ms | 3.38 ms | 271.22 us | 265.85 us | 270.84 us | 153.58 us | 796.60 us | 610.90 us | 88.13 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-mint-1 | 441.91 us | 214.56 us | 234.66 us | 185.49 us | 1.89 ms | 7.22 ms | 7.19 ms | 332.55 us | 309.76 us | 311.26 us | **177.97 us** | 1.18 ms | 918.50 us | 84.47 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-spend-0 | 2.08 ms | 999.84 us | 1.11 ms | 865.64 us | 6.18 ms | 34.08 ms | 32.60 ms | 1.72 ms | 1.53 ms | 1.54 ms | **856.72 us** | 5.62 ms | 4.64 ms | 368.78 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-spend-2 | 1.85 ms | 897.53 us | 955.01 us | 766.48 us | 5.85 ms | 31.04 ms | 30.52 ms | 1.56 ms | 1.32 ms | 1.37 ms | **736.48 us** | 4.95 ms | 4.01 ms | 332.71 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-spend-3 | 476.93 us | 246.77 us | 288.24 us | 211.22 us | 1.94 ms | 9.75 ms | 9.67 ms | 459.22 us | 350.83 us | 351.64 us | **209.94 us** | 1.38 ms | 1.08 ms | 94.24 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-0 | 256.84 us | 89.95 us | **51.60 us** | 77.72 us | 1.51 ms | 1.79 ms | 1.84 ms | 142.88 us | 107.94 us | 107.03 us | 71.79 us | 399.30 us | 269.30 us | 33.22 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-1 | 256.57 us | 90.39 us | **51.15 us** | 77.33 us | 1.51 ms | 1.79 ms | 1.83 ms | 142.78 us | 108.97 us | 111.37 us | 71.50 us | 397.70 us | 267.70 us | 33.20 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-2 | 384.73 us | 148.13 us | **90.39 us** | 110.37 us | 2.00 ms | 2.55 ms | 2.61 ms | 207.15 us | 159.96 us | 162.47 us | 102.20 us | 600.50 us | 426.80 us | 51.91 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-4 | 255.47 us | 90.10 us | **51.17 us** | 77.48 us | 1.52 ms | 1.79 ms | 1.83 ms | 142.44 us | 107.97 us | 110.50 us | 72.07 us | 389.30 us | 268.40 us | 33.25 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-withdraw-0 | 2.06 ms | 963.66 us | 1.10 ms | **838.38 us** | 6.77 ms | 25.69 ms | 26.06 ms | 2.55 ms | 1.36 ms | 1.38 ms | 843.20 us | 5.66 ms | 4.96 ms | 358.16 ms |
| c6aa9ec93c2e4fe6396240b1fae8ed4a1e5960403af40ae1d52d0753beced05c-spend-2 | 270.44 us | 132.19 us | 148.94 us | 107.54 us | 1.28 ms | 3.39 ms | 3.47 ms | 191.70 us | 184.58 us | 193.41 us | **104.46 us** | 748.60 us | 645.70 us | 61.86 ms |
| c6aa9ec93c2e4fe6396240b1fae8ed4a1e5960403af40ae1d52d0753beced05c-spend-3 | 1.85 ms | 1.05 ms | 1.40 ms | 1.03 ms | 5.76 ms | 20.71 ms | 20.62 ms | 1.78 ms | 1.90 ms | 2.01 ms | **901.46 us** | 7.15 ms | 5.94 ms | 535.84 ms |
| d07abba71f61a3da474a8559df90d5403498c99d3bad640e4e413e97adbf5f45-spend-2 | 730.12 us | 252.70 us | **170.75 us** | 214.52 us | 2.97 ms | 3.20 ms | 3.42 ms | 410.12 us | 314.02 us | 310.74 us | 178.91 us | 944.20 us | 712.00 us | 100.62 ms |
| d07abba71f61a3da474a8559df90d5403498c99d3bad640e4e413e97adbf5f45-withdraw-0 | 194.25 us | 66.99 us | 65.50 us | **65.28 us** | 932.14 us | 1.59 ms | 1.60 ms | 186.27 us | 103.20 us | 94.15 us | 66.89 us | 358.30 us | 277.90 us | 29.34 ms |
| d07abba71f61a3da474a8559df90d5403498c99d3bad640e4e413e97adbf5f45-withdraw-1 | 1.06 ms | 676.40 us | 631.52 us | **476.38 us** | 3.57 ms | 9.55 ms | 9.53 ms | 791.99 us | 759.70 us | 798.50 us | 566.88 us | 3.47 ms | 2.85 ms | 181.49 ms |
| dfcf1fe2a0bca423b0e7260a24922c0437785c894ecb27fef5587c2d4d5f1227-spend-0 | 347.92 us | 136.18 us | **85.04 us** | 103.96 us | 1.90 ms | 2.26 ms | 2.32 ms | 201.88 us | 143.77 us | 148.03 us | 92.39 us | 516.40 us | 408.60 us | 50.90 ms |
| dfcf1fe2a0bca423b0e7260a24922c0437785c894ecb27fef5587c2d4d5f1227-spend-1 | 238.20 us | 79.82 us | **45.73 us** | 71.22 us | 1.41 ms | 1.47 ms | 1.50 ms | 136.60 us | 95.33 us | 98.24 us | 64.13 us | 348.10 us | 252.70 us | 32.14 ms |
| dfcf1fe2a0bca423b0e7260a24922c0437785c894ecb27fef5587c2d4d5f1227-withdraw-0 | 1.80 ms | 777.23 us | 805.98 us | **646.49 us** | 6.30 ms | 18.75 ms | 19.23 ms | 1.92 ms | 1.02 ms | 1.06 ms | 665.77 us | 3.94 ms | 3.45 ms | 292.62 ms |
| e03d515e7ff1e5754c4545babdecf3ef754e1b787db0f03cfede7e3dc2d6b826-spend-0 | 235.92 us | 79.86 us | **45.08 us** | 70.74 us | 1.39 ms | 1.46 ms | 1.49 ms | 136.07 us | 95.77 us | 99.02 us | 63.71 us | 332.40 us | 247.40 us | 32.08 ms |
| e03d515e7ff1e5754c4545babdecf3ef754e1b787db0f03cfede7e3dc2d6b826-spend-2 | 346.94 us | 135.35 us | **85.48 us** | 103.62 us | 1.91 ms | 2.24 ms | 2.31 ms | 200.50 us | 150.00 us | 148.35 us | 92.49 us | 547.20 us | 401.40 us | 50.95 ms |
| e03d515e7ff1e5754c4545babdecf3ef754e1b787db0f03cfede7e3dc2d6b826-withdraw-0 | 1.80 ms | 781.42 us | 798.55 us | **636.07 us** | 6.26 ms | 18.69 ms | 19.19 ms | 1.90 ms | 1.01 ms | 1.05 ms | 650.67 us | 4.09 ms | 3.44 ms | 291.54 ms |
| e2fbfa2be7dc3f978d4131f60a99085b888b8b7a2123d41400dc4697d6a84df7-spend-0 | 79.50 us | 32.94 us | **26.89 us** | 29.13 us | 503.67 us | 898.56 us | 901.23 us | 35.90 us | 39.60 us | 38.37 us | 26.97 us | 163.50 us | 107.90 us | 9.32 ms |
| e2fbfa2be7dc3f978d4131f60a99085b888b8b7a2123d41400dc4697d6a84df7-spend-1 | 1.32 ms | 572.57 us | 584.24 us | 481.29 us | 5.22 ms | 11.53 ms | 11.75 ms | 1.72 ms | 764.11 us | 822.27 us | **460.81 us** | 3.08 ms | 2.51 ms | 229.12 ms |
| f401f24221c086d2b5cac02a40dc568b40cdec2acc38326c0204db4958c1e57e-spend-0 | 219.88 us | 76.01 us | **43.66 us** | 66.56 us | 1.30 ms | 1.33 ms | 1.35 ms | 109.88 us | 88.78 us | 91.25 us | 58.96 us | 338.00 us | 237.10 us | 30.75 ms |
| f401f24221c086d2b5cac02a40dc568b40cdec2acc38326c0204db4958c1e57e-spend-2 | 1.71 ms | 733.64 us | 700.12 us | 602.06 us | 6.22 ms | 16.32 ms | 16.73 ms | 1.40 ms | 863.78 us | 891.88 us | **575.56 us** | 3.39 ms | 2.96 ms | 259.90 ms |
| f401f24221c086d2b5cac02a40dc568b40cdec2acc38326c0204db4958c1e57e-withdraw-0 | 82.83 us | 37.25 us | 32.50 us | **30.72 us** | 489.25 us | 1.34 ms | 1.34 ms | 37.38 us | 43.17 us | 42.31 us | 31.65 us | 181.40 us | 125.40 us | 9.78 ms |
| f72cc6d135256d2dcb98b13d5ea222ca234bdae2b3540e446e1331cc50660edd-spend-1 | 347.24 us | 136.75 us | **84.42 us** | 102.72 us | 1.89 ms | 2.32 ms | 2.32 ms | 201.55 us | 151.79 us | 150.24 us | 92.22 us | 548.30 us | 401.30 us | 50.83 ms |
| f72cc6d135256d2dcb98b13d5ea222ca234bdae2b3540e446e1331cc50660edd-spend-2 | 237.13 us | 79.22 us | **44.71 us** | 69.97 us | 1.38 ms | 1.47 ms | 1.51 ms | 136.26 us | 94.26 us | 97.68 us | 65.21 us | 341.40 us | 246.20 us | 32.16 ms |
| f72cc6d135256d2dcb98b13d5ea222ca234bdae2b3540e446e1331cc50660edd-withdraw-0 | 1.82 ms | 771.85 us | 779.01 us | **637.41 us** | 6.33 ms | 19.10 ms | 19.14 ms | 1.89 ms | 1.01 ms | 1.06 ms | 663.93 us | 4.10 ms | 3.43 ms | 290.92 ms |

## Eval tier: evaluate a decoded program

The program is decoded before timing; each iteration evaluates it. JIT VMs compile before timing too.

### Per transaction (geometric mean of 40 transaction totals)

*Each VM's time for a transaction is the sum of its times for every script the transaction runs. A VM that fails any script fails the transaction, which is assigned the slowest competitor's total.*

| VM | Language | Geo Mean | vs Fastest | Failed transactions |
|---|---|---|---|---|
| **Scalus UPLC→JVM JIT (Scala / JVM)** | Scala / JVM | 101.21 us | 1.00x | 0 |
| **plutus-core CEK (Haskell / GHC)** | Haskell / GHC | 149.25 us | 1.47x | 0 |
| **Scalus CEK (Scala / JVM)** | Scala / JVM | 149.30 us | 1.48x | 0 |
| **Amaru UPLC CEK (Rust)** | Rust | 150.64 us | 1.49x | 0 |
| **Plutigo CEK (Go)** | Go | 159.02 us | 1.57x | 0 |
| **llvm-uplc post-JIT execution (C++ / LLVM)** | C++ / LLVM | 162.87 us | 1.61x | 0 |
| **Bean CEK (Java / JVM)** | Java / JVM | 201.21 us | 1.99x | 0 |
| **Chrysalis CEK (C# / .NET)** | C# / .NET | 251.15 us | 2.48x | 0 |
| **Chrysalis CEK (C# / .NET AOT)** | C# / .NET AOT | 258.82 us | 2.56x | 0 |
| **Aiken UPLC CEK (Rust)** | Rust | 355.81 us | 3.52x | 0 |
| **Julc CEK (Java / GraalVM)** | Java / GraalVM | 372.52 us | 3.68x | 0 |
| **Plutuz CEK (Zig)** | Zig | 522.57 us | 5.16x | 0 |
| **blaze-plutus CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 856.00 us | 8.46x | 0 |
| **blaze-plutus CEK (TypeScript / Node V8)** | TypeScript / Node V8 | 986.42 us | 9.75x | 0 |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 6.25 ms | 61.80x | 0 |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT)** | TypeScript / Bun AOT | 6.33 ms | 62.59x | 0 |
| **opshin CEK (Python / CPython)** | Python / CPython | 92.39 ms | 912.84x | 1 |

### Summary (geometric mean across all scripts)

*Note: VMs that fail or skip a script are assigned the slowest competitor's time for that script.*

| VM | Language | Geo Mean | vs Fastest |
|---|---|---|---|
| **Scalus UPLC→JVM JIT (Scala / JVM)** | Scala / JVM | 13.06 us | 1.00x |
| **plutus-core CEK (Haskell / GHC)** | Haskell / GHC | 29.79 us | 2.28x |
| **Scalus CEK (Scala / JVM)** | Scala / JVM | 30.17 us | 2.31x |
| **Amaru UPLC CEK (Rust)** | Rust | 30.94 us | 2.37x |
| **Plutigo CEK (Go)** | Go | 32.28 us | 2.47x |
| **Bean CEK (Java / JVM)** | Java / JVM | 39.71 us | 3.04x |
| **Chrysalis CEK (C# / .NET)** | C# / .NET | 55.28 us | 4.23x |
| **Chrysalis CEK (C# / .NET AOT)** | C# / .NET AOT | 56.68 us | 4.34x |
| **llvm-uplc post-JIT execution (C++ / LLVM)** | C++ / LLVM | 63.31 us | 4.85x |
| **Aiken UPLC CEK (Rust)** | Rust | 88.63 us | 6.79x |
| **Plutuz CEK (Zig)** | Zig | 102.69 us | 7.86x |
| **Julc CEK (Java / GraalVM)** | Java / GraalVM | 109.03 us | 8.35x |
| **blaze-plutus CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 183.05 us | 14.01x |
| **blaze-plutus CEK (TypeScript / Node V8)** | TypeScript / Node V8 | 206.83 us | 15.83x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 2.08 ms | 159.49x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT)** | TypeScript / Bun AOT | 2.10 ms | 160.87x |
| **opshin CEK (Python / CPython)** | Python / CPython | 35.58 ms | 2724.20x |

#### Script Coverage

| VM | Passed | Failed | Missing | Total |
|---|---|---|---|---|
| Scalus UPLC→JVM JIT (Scala / JVM) | 102 | 0 | 0 | 102 |
| plutus-core CEK (Haskell / GHC) | 102 | 0 | 0 | 102 |
| Scalus CEK (Scala / JVM) | 102 | 0 | 0 | 102 |
| Amaru UPLC CEK (Rust) | 102 | 0 | 0 | 102 |
| Plutigo CEK (Go) | 102 | 0 | 0 | 102 |
| Bean CEK (Java / JVM) | 102 | 0 | 0 | 102 |
| Chrysalis CEK (C# / .NET) | 102 | 0 | 0 | 102 |
| Chrysalis CEK (C# / .NET AOT) | 102 | 0 | 0 | 102 |
| llvm-uplc post-JIT execution (C++ / LLVM) | 102 | 0 | 0 | 102 |
| Aiken UPLC CEK (Rust) | 102 | 0 | 0 | 102 |
| Plutuz CEK (Zig) | 102 | 0 | 0 | 102 |
| Julc CEK (Java / GraalVM) | 102 | 0 | 0 | 102 |
| blaze-plutus CEK (TypeScript / Bun JSC) | 102 | 0 | 0 | 102 |
| blaze-plutus CEK (TypeScript / Node V8) | 102 | 0 | 0 | 102 |
| Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | 102 | 0 | 0 | 102 |
| Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | 102 | 0 | 0 | 102 |
| opshin CEK (Python / CPython) | 101 | 1 | 0 | 102 |

### Per-Script Results

| Script | plutus-core CEK (Haskell / GHC) | Scalus UPLC→JVM JIT (Scala / JVM) | Scalus CEK (Scala / JVM) | Julc CEK (Java / GraalVM) | Bean CEK (Java / JVM) | llvm-uplc post-JIT execution (C++ / LLVM) | Amaru UPLC CEK (Rust) | Aiken UPLC CEK (Rust) | Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | Plutuz CEK (Zig) | Chrysalis CEK (C# / .NET) | Chrysalis CEK (C# / .NET AOT) | Plutigo CEK (Go) | blaze-plutus CEK (TypeScript / Bun JSC) | blaze-plutus CEK (TypeScript / Node V8) | opshin CEK (Python / CPython) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 04cb6786e24f2690d94e908b31b02213b0befe91ac58923ac57951726df25cc9-spend-1 | 2.70 us | **461 ns** | 2.32 us | 10.65 us | 2.82 us | 6.84 us | 3.20 us | 14.31 us | 165.52 us | 161.96 us | 19.09 us | 6.22 us | 5.82 us | 2.59 us | 13.50 us | 16.60 us | 1.92 ms |
| 0fc112573cf010b19921588bbc2b86a62e66b980e891ef482fd3e310c6d4ace8-spend-0 | 2.69 us | **418 ns** | 2.29 us | 10.62 us | 2.82 us | 6.74 us | 3.33 us | 14.44 us | 160.50 us | 155.96 us | 19.08 us | 6.22 us | 5.77 us | 2.59 us | 13.80 us | 16.80 us | 2.04 ms |
| 1fa35fdb02def65d70348c4a0a1a3b749a93c8f267dc8b531347936388028a18-spend-0 | 342.22 us | 550.02 us | 325.09 us | 716.06 us | 483.51 us | **248.96 us** | 340.32 us | 679.48 us | 7.85 ms | 7.89 ms | 1.64 ms | 545.75 us | 585.41 us | 340.06 us | 1.97 ms | 2.32 ms | 202.67 ms |
| 1fa35fdb02def65d70348c4a0a1a3b749a93c8f267dc8b531347936388028a18-spend-2 | 4.46 us | **1.52 us** | 4.39 us | 16.78 us | 6.42 us | 28.63 us | 5.32 us | 21.56 us | 515.80 us | 498.10 us | 8.32 us | 10.18 us | 10.26 us | 4.71 us | 29.00 us | 31.90 us | 5.00 ms |
| 1fa35fdb02def65d70348c4a0a1a3b749a93c8f267dc8b531347936388028a18-spend-3 | 4.43 us | **1.46 us** | 4.33 us | 16.93 us | 6.08 us | 29.49 us | 5.30 us | 21.25 us | 507.03 us | 506.44 us | 8.39 us | 10.25 us | 10.32 us | 4.70 us | 29.20 us | 32.20 us | 5.01 ms |
| 206ac25b32f1ff0becac4a4ca788f833910b0fc2ad0ed3507577f89ed40a1f3d-spend-0 | 444.04 us | **294.58 us** | 462.30 us | 784.44 us | 622.67 us | 305.17 us | 381.82 us | 862.97 us | 8.88 ms | 9.01 ms | 1.53 ms | 693.89 us | 749.21 us | 498.08 us | 2.65 ms | 2.86 ms | 222.13 ms |
| 206ac25b32f1ff0becac4a4ca788f833910b0fc2ad0ed3507577f89ed40a1f3d-spend-1 | 3.64 us | **1.10 us** | 3.42 us | 21.97 us | 5.10 us | 35.99 us | 4.75 us | 21.16 us | 558.48 us | 567.42 us | 40.47 us | 9.65 us | 8.90 us | 4.33 us | 24.40 us | 24.20 us | 9.37 ms |
| 316b997bb14d86e3fa1af6dc4898b307f4ff182c1d511462cd3f455362836e47-spend-0 | 17.19 us | **9.05 us** | 17.09 us | 123.03 us | 19.36 us | 59.37 us | 15.15 us | 46.23 us | 1.11 ms | 1.10 ms | 76.06 us | 25.95 us | 25.80 us | 16.86 us | 98.40 us | 105.00 us | 48.84 ms |
| 316b997bb14d86e3fa1af6dc4898b307f4ff182c1d511462cd3f455362836e47-withdraw-0 | 327.71 us | 427.18 us | 464.06 us | 694.42 us | 466.14 us | **295.31 us** | 302.68 us | 554.49 us | 5.79 ms | 5.77 ms | 499.12 us | 457.35 us | 477.37 us | 408.51 us | 2.16 ms | 2.43 ms | 140.68 ms |
| 3598b54af22fda534e594138b0703ff7971c24c75a63190ec303a3ce497ab244-spend-0 | 2.69 us | **444 ns** | 2.30 us | 10.42 us | 2.79 us | 8.70 us | 3.21 us | 14.02 us | 180.99 us | 180.36 us | 21.14 us | 6.22 us | 5.96 us | 2.62 us | 14.70 us | 15.70 us | 1.93 ms |
| 37a68e7227267dc3ee41b94949c45a84a5c2a8d01cb1dc646333618af9eaee63-spend-0 | 5.40 us | **1.93 us** | 5.38 us | 18.11 us | 7.67 us | 24.66 us | 5.98 us | 23.62 us | 463.35 us | 467.06 us | 9.85 us | 12.28 us | 12.00 us | 5.68 us | 36.70 us | 39.10 us | 5.38 ms |
| 37a68e7227267dc3ee41b94949c45a84a5c2a8d01cb1dc646333618af9eaee63-spend-1 | 246.28 us | 463.17 us | 236.88 us | 524.49 us | 348.53 us | **183.20 us** | 241.27 us | 506.26 us | 5.96 ms | 6.07 ms | 1.22 ms | 383.56 us | 409.77 us | 250.50 us | 1.45 ms | 1.62 ms | 163.67 ms |
| 3cff44e46e2d4712017a72cd2fe5272270af0f55745fec48b74442fd017df379-spend-0 | 128.18 us | **36.94 us** | 122.91 us | 243.74 us | 173.85 us | 111.46 us | 110.03 us | 264.94 us | 4.73 ms | 4.86 ms | 465.67 us | 189.71 us | 199.37 us | 138.88 us | 707.30 us | 818.20 us | 77.38 ms |
| 3e3b0282bf031ff6fc34d7706ecba6c2dfb7676cf53d7d54f5fb9c1c5991753c-spend-1 | 244.97 us | 449.19 us | 238.12 us | 545.87 us | 348.55 us | **187.83 us** | 245.51 us | 517.21 us | 5.93 ms | 6.07 ms | 1.22 ms | 389.12 us | 408.61 us | 247.54 us | 1.34 ms | 1.60 ms | 162.98 ms |
| 3e3b0282bf031ff6fc34d7706ecba6c2dfb7676cf53d7d54f5fb9c1c5991753c-spend-2 | 5.38 us | **1.88 us** | 5.31 us | 18.27 us | 7.68 us | 24.70 us | 6.49 us | 23.36 us | 473.37 us | 471.93 us | 9.77 us | 12.18 us | 12.08 us | 5.68 us | 36.10 us | 38.80 us | 5.44 ms |
| 43dfbfbefaa184ed1010ecd05c2f5b96dd29bc062d08bc97f26187a1bd30738f-spend-0 | 4.08 us | **1.57 us** | 5.18 us | 21.46 us | 5.16 us | 12.52 us | 5.19 us | 19.06 us | 268.52 us | 273.30 us | 7.66 us | 10.10 us | 9.71 us | 4.60 us | 27.90 us | 31.70 us | 5.84 ms |
| 4d0688efbb6c86bed339d4e32c6d6bac32cd12f7b58a3f05ed6c1946c6abaa7f-spend-0 | 286.76 us | **177.06 us** | 354.33 us | 739.65 us | 424.69 us | 254.19 us | 289.69 us | 693.47 us | 12.40 ms | 12.66 ms | 640.53 us | 485.57 us | 484.62 us | 326.27 us | 1.81 ms | 2.07 ms | 189.38 ms |
| 4d0688efbb6c86bed339d4e32c6d6bac32cd12f7b58a3f05ed6c1946c6abaa7f-spend-1 | 212.62 us | **172.58 us** | 263.77 us | 651.31 us | 313.73 us | 224.48 us | 245.69 us | 458.76 us | 10.82 ms | 10.98 ms | 601.30 us | 364.78 us | 379.78 us | 233.03 us | 1.33 ms | 1.54 ms | 177.68 ms |
| 4d0688efbb6c86bed339d4e32c6d6bac32cd12f7b58a3f05ed6c1946c6abaa7f-spend-3 | 141.10 us | **65.04 us** | 172.40 us | 372.39 us | 211.23 us | 158.28 us | 150.06 us | 299.28 us | 6.91 ms | 7.19 ms | 395.58 us | 250.52 us | 242.44 us | 156.63 us | 903.60 us | 1.03 ms | 86.75 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-0 | 13.54 us | **3.64 us** | 13.54 us | 59.53 us | 18.20 us | 53.04 us | 13.83 us | 44.83 us | 1.13 ms | 1.14 ms | 43.20 us | 26.02 us | 26.82 us | 14.50 us | 90.50 us | 101.60 us | 28.58 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-1 | 13.55 us | **3.57 us** | 13.48 us | 59.23 us | 18.09 us | 53.82 us | 13.59 us | 43.11 us | 1.16 ms | 1.15 ms | 43.10 us | 26.03 us | 26.67 us | 14.34 us | 91.20 us | 101.80 us | 28.71 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-2 | 13.68 us | **3.55 us** | 13.53 us | 60.09 us | 18.23 us | 55.36 us | 13.57 us | 43.41 us | 1.13 ms | 1.15 ms | 43.09 us | 25.53 us | 26.90 us | 14.04 us | 92.50 us | 101.60 us | 28.95 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-4 | 4.39 us | **1.23 us** | 4.52 us | 34.67 us | 5.69 us | 45.67 us | 5.13 us | 20.08 us | 757.01 us | 749.34 us | 26.00 us | 10.95 us | 10.43 us | 5.25 us | 28.20 us | 31.50 us | 16.83 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-withdraw-0 | 820.27 us | **474.26 us** | 769.01 us | 1.60 ms | 1.21 ms | 565.99 us | 795.40 us | 1.50 ms | 25.61 ms | 26.31 ms | 3.41 ms | 1.29 ms | 1.37 ms | 919.33 us | 4.78 ms | 5.54 ms | 401.20 ms |
| 5580e04420083bd288188d7eef5c40398d334a4fba8b066a7f1b91e89c57e478-spend-0 | 266.18 us | 439.54 us | 262.49 us | 639.91 us | 372.43 us | **236.81 us** | 288.78 us | 508.73 us | 8.71 ms | 9.01 ms | 742.44 us | 414.31 us | 433.85 us | 286.34 us | 1.47 ms | 1.75 ms | 173.79 ms |
| 5580e04420083bd288188d7eef5c40398d334a4fba8b066a7f1b91e89c57e478-spend-1 | 5.13 us | **1.38 us** | 5.06 us | 34.45 us | 6.71 us | 23.23 us | 6.22 us | 21.82 us | 495.58 us | 503.35 us | 10.24 us | 11.17 us | 11.47 us | 5.52 us | 33.60 us | 38.50 us | 15.76 ms |
| 5580e04420083bd288188d7eef5c40398d334a4fba8b066a7f1b91e89c57e478-withdraw-0 | 7.13 us | **2.41 us** | 7.30 us | 20.17 us | 9.00 us | 23.14 us | 7.54 us | 24.61 us | 788.74 us | 799.39 us | 12.88 us | 14.91 us | 14.95 us | 8.60 us | 47.10 us | 52.60 us | 5.68 ms |
| 56c90a79fb6c5d5fcdfa7306c93f458ce90b97a8d4109b271a0c2d21e987b345-spend-1 | 84.37 us | **32.00 us** | 82.11 us | 175.41 us | 121.14 us | 84.08 us | 77.87 us | 180.74 us | 4.43 ms | 4.47 ms | 218.43 us | 133.83 us | 135.95 us | 91.35 us | 505.10 us | 578.20 us | 49.73 ms |
| 56c90a79fb6c5d5fcdfa7306c93f458ce90b97a8d4109b271a0c2d21e987b345-spend-3 | 33.51 us | **11.65 us** | 31.02 us | 74.56 us | 42.09 us | 42.85 us | 30.36 us | 82.01 us | 1.75 ms | 1.78 ms | 71.34 us | 52.74 us | 56.54 us | 34.73 us | 198.00 us | 237.00 us | 23.46 ms |
| 5c86af86bef9773d582ed641789add4c32df3dbd442a2d7a523239006e721928-spend-0 | 4.51 us | **1.19 us** | 4.42 us | 32.21 us | 5.61 us | 24.96 us | 5.11 us | 20.05 us | 526.85 us | 520.56 us | 25.88 us | 10.02 us | 10.20 us | 5.34 us | 29.00 us | 31.30 us | 16.25 ms |
| 5c86af86bef9773d582ed641789add4c32df3dbd442a2d7a523239006e721928-spend-2 | 13.51 us | **3.58 us** | 13.63 us | 60.47 us | 18.23 us | 32.65 us | 13.63 us | 42.92 us | 918.32 us | 949.87 us | 42.93 us | 26.86 us | 26.73 us | 14.07 us | 93.40 us | 101.90 us | 28.50 ms |
| 5c86af86bef9773d582ed641789add4c32df3dbd442a2d7a523239006e721928-withdraw-0 | 351.36 us | 345.92 us | 332.88 us | 738.50 us | 506.35 us | **261.75 us** | 343.28 us | 657.17 us | 13.88 ms | 14.18 ms | 1.31 ms | 556.68 us | 579.95 us | 382.30 us | 1.99 ms | 2.29 ms | 213.93 ms |
| 5cf5f0fb43ef1f8664b037e06b8265b51b6857ab2e8c626fc2fa10a4157f9cdb-spend-0 | 14.04 us | **3.51 us** | 13.54 us | 59.19 us | 18.34 us | 32.16 us | 13.58 us | 43.04 us | 1.20 ms | 1.08 ms | 43.10 us | 25.81 us | 26.71 us | 14.03 us | 92.50 us | 101.50 us | 28.41 ms |
| 5cf5f0fb43ef1f8664b037e06b8265b51b6857ab2e8c626fc2fa10a4157f9cdb-spend-1 | 4.41 us | **1.23 us** | 4.49 us | 34.91 us | 5.79 us | 29.86 us | 5.05 us | 19.74 us | 631.38 us | 661.11 us | 25.81 us | 10.08 us | 10.20 us | 5.25 us | 29.10 us | 31.30 us | 16.15 ms |
| 5cf5f0fb43ef1f8664b037e06b8265b51b6857ab2e8c626fc2fa10a4157f9cdb-withdraw-0 | 359.00 us | 307.64 us | 336.86 us | 754.87 us | 518.44 us | **274.41 us** | 356.67 us | 674.37 us | 13.85 ms | 14.41 ms | 1.40 ms | 542.03 us | 604.40 us | 387.99 us | 2.00 ms | 2.34 ms | 218.20 ms |
| 5e1d902963b3cef77bd9bff968f8f93229853319bc7e606302094a80ac4e8bbc-spend-1 | 2.69 us | **427 ns** | 2.30 us | 10.43 us | 2.77 us | 7.04 us | 3.28 us | 14.09 us | 235.46 us | 238.45 us | 21.24 us | 6.26 us | 5.79 us | 2.58 us | 13.30 us | 15.80 us | 1.93 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-0 | 13.43 us | **3.59 us** | 13.62 us | 60.63 us | 18.20 us | 52.42 us | 13.68 us | 44.05 us | 1.54 ms | 1.44 ms | 43.82 us | 25.62 us | 28.51 us | 13.95 us | 88.10 us | 101.40 us | 28.63 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-2 | 4.36 us | **1.22 us** | 4.54 us | 35.01 us | 5.66 us | 40.52 us | 4.95 us | 19.86 us | 954.92 us | 1.03 ms | 27.78 us | 10.03 us | 10.15 us | 5.21 us | 27.80 us | 31.20 us | 16.31 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-3 | 13.47 us | **3.50 us** | 13.55 us | 60.26 us | 19.02 us | 54.05 us | 14.54 us | 42.99 us | 1.39 ms | 1.45 ms | 43.23 us | 25.35 us | 27.03 us | 14.03 us | 89.50 us | 101.70 us | 28.62 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-4 | 13.46 us | **3.50 us** | 13.51 us | 64.16 us | 18.04 us | 53.69 us | 13.77 us | 42.93 us | 1.42 ms | 1.45 ms | 43.18 us | 26.13 us | 26.77 us | 14.46 us | 87.30 us | 101.40 us | 28.64 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-withdraw-0 | 801.19 us | **475.28 us** | 762.82 us | 1.57 ms | 1.17 ms | 566.28 us | 798.29 us | 1.46 ms | 32.22 ms | 33.35 ms | 3.35 ms | 1.25 ms | 1.37 ms | 901.18 us | 4.64 ms | 5.41 ms | 403.04 ms |
| 81af9388c7fb7f1a557c802069ab2f8cae1b441dc46e3755d98e10c825a672f4-spend-0 | 17.05 us | **9.20 us** | 16.89 us | 124.17 us | 19.07 us | 33.13 us | 14.55 us | 45.94 us | 1.04 ms | 998.60 us | 76.05 us | 26.12 us | 25.98 us | 16.83 us | 92.90 us | 103.80 us | 48.68 ms |
| 81af9388c7fb7f1a557c802069ab2f8cae1b441dc46e3755d98e10c825a672f4-withdraw-0 | 327.88 us | 413.88 us | 462.60 us | 693.09 us | 461.22 us | **280.62 us** | 308.71 us | 622.41 us | 6.80 ms | 7.28 ms | 500.39 us | 456.68 us | 481.82 us | 413.20 us | 2.13 ms | 2.43 ms | 140.56 ms |
| 8524a1608a92eeb70d670b153789a0344de435bf46ffa21720cae67355d70c08-spend-1 | 13.51 us | **3.39 us** | 13.69 us | 59.61 us | 18.36 us | 32.75 us | 13.50 us | 42.85 us | 1.11 ms | 1.12 ms | 42.82 us | 26.80 us | 26.61 us | 14.02 us | 90.10 us | 101.90 us | 28.46 ms |
| 8524a1608a92eeb70d670b153789a0344de435bf46ffa21720cae67355d70c08-spend-2 | 4.49 us | **1.21 us** | 4.41 us | 34.55 us | 5.78 us | 25.23 us | 5.01 us | 19.96 us | 657.18 us | 638.75 us | 25.80 us | 10.18 us | 10.19 us | 5.23 us | 28.50 us | 31.20 us | 16.14 ms |
| 8524a1608a92eeb70d670b153789a0344de435bf46ffa21720cae67355d70c08-withdraw-0 | 348.47 us | 356.25 us | 327.78 us | 736.68 us | 517.26 us | **266.83 us** | 343.29 us | 655.49 us | 14.36 ms | 14.12 ms | 1.31 ms | 542.59 us | 575.13 us | 382.02 us | 1.98 ms | 2.28 ms | 213.38 ms |
| 8864ea90e54f74150e7f58d4680e9b9a0959ace4d7048a942cd7a2adfb0a3e3d-spend-0 | 5.82 us | **2.54 us** | 7.66 us | 24.83 us | 7.70 us | 18.78 us | 7.01 us | 23.30 us | 615.55 us | 639.48 us | 28.70 us | 12.93 us | 12.88 us | 7.76 us | 41.10 us | 45.80 us | 6.69 ms |
| 8864ea90e54f74150e7f58d4680e9b9a0959ace4d7048a942cd7a2adfb0a3e3d-withdraw-0 | 79.62 us | **36.41 us** | 91.13 us | 198.18 us | 106.39 us | 72.30 us | 74.50 us | 179.95 us | 3.78 ms | 3.54 ms | 241.61 us | 126.01 us | 125.68 us | 85.18 us | 459.40 us | 518.60 us | 49.21 ms |
| 89553182a5487bd6705877584384095e764058416d9561ebd6ae9b7701ed9b01-spend-0 | 4.44 us | **1.16 us** | 4.45 us | 34.67 us | 5.61 us | 24.60 us | 5.19 us | 20.12 us | 613.67 us | 643.92 us | 25.86 us | 9.81 us | 10.19 us | 5.26 us | 28.50 us | 31.20 us | 16.22 ms |
| 89553182a5487bd6705877584384095e764058416d9561ebd6ae9b7701ed9b01-spend-1 | 13.92 us | **3.51 us** | 13.65 us | 60.41 us | 18.69 us | 31.94 us | 13.63 us | 43.66 us | 1.07 ms | 1.12 ms | 43.02 us | 25.54 us | 26.59 us | 14.25 us | 92.70 us | 101.40 us | 28.49 ms |
| 89553182a5487bd6705877584384095e764058416d9561ebd6ae9b7701ed9b01-withdraw-0 | 348.92 us | 326.41 us | 328.55 us | 752.30 us | 498.90 us | **263.14 us** | 350.39 us | 651.56 us | 13.78 ms | 13.50 ms | 1.31 ms | 535.68 us | 570.82 us | 388.95 us | 2.00 ms | 2.28 ms | 214.06 ms |
| 8d8b269e8998bbc54b0a770089ee9f36bf5a48eff7c1cdc7c92872b928c0d7c8-spend-1 | 281.09 us | 420.65 us | 277.30 us | 657.08 us | 397.60 us | **246.93 us** | 305.36 us | 534.48 us | 11.59 ms | 11.83 ms | 806.52 us | 442.16 us | 460.23 us | 301.81 us | 1.59 ms | 1.86 ms | 179.16 ms |
| 8d8b269e8998bbc54b0a770089ee9f36bf5a48eff7c1cdc7c92872b928c0d7c8-spend-2 | 5.09 us | **1.48 us** | 5.16 us | 32.06 us | 6.55 us | 24.36 us | 6.10 us | 22.25 us | 636.58 us | 645.55 us | 10.28 us | 11.32 us | 11.42 us | 5.51 us | 36.00 us | 38.50 us | 15.77 ms |
| 8d8b269e8998bbc54b0a770089ee9f36bf5a48eff7c1cdc7c92872b928c0d7c8-withdraw-0 | 7.74 us | **2.72 us** | 8.04 us | 21.84 us | 10.39 us | 25.24 us | 8.33 us | 27.09 us | 1.06 ms | 1.02 ms | 14.15 us | 15.65 us | 16.75 us | 9.47 us | 53.60 us | 59.20 us | 6.25 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-0 | 13.76 us | **3.43 us** | 13.61 us | 59.51 us | 18.23 us | 52.11 us | 13.70 us | 43.04 us | 1.43 ms | 1.47 ms | 45.49 us | 26.42 us | 26.67 us | 14.03 us | 91.80 us | 101.70 us | 28.65 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-1 | 13.58 us | **3.65 us** | 13.48 us | 64.54 us | 18.72 us | 51.56 us | 13.64 us | 42.97 us | 1.42 ms | 1.44 ms | 43.31 us | 26.33 us | 27.48 us | 14.06 us | 93.30 us | 101.20 us | 28.63 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-2 | 4.42 us | **1.17 us** | 4.46 us | 31.02 us | 5.74 us | 39.43 us | 5.30 us | 19.91 us | 994.86 us | 979.89 us | 25.70 us | 10.13 us | 10.26 us | 5.27 us | 28.90 us | 31.20 us | 16.35 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-3 | 13.58 us | **3.49 us** | 13.52 us | 60.31 us | 17.78 us | 51.40 us | 13.54 us | 43.80 us | 1.40 ms | 1.45 ms | 43.00 us | 25.80 us | 26.57 us | 14.01 us | 92.30 us | 101.40 us | 28.68 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-withdraw-0 | 802.92 us | **488.44 us** | 749.70 us | 1.56 ms | 1.19 ms | 579.22 us | 786.38 us | 1.50 ms | 32.49 ms | 33.39 ms | 3.31 ms | 1.27 ms | 1.34 ms | 892.32 us | 4.76 ms | 5.37 ms | 401.05 ms |
| 9821e1defa09d0e9407e4ce6622ead240125df3df75fba63539c55afd841d6f8-spend-1 | 2.69 us | **442 ns** | 2.33 us | 10.71 us | 2.83 us | 7.04 us | 3.30 us | 14.37 us | 229.23 us | 251.48 us | 21.21 us | 6.29 us | 5.75 us | 2.58 us | 14.20 us | 15.70 us | 1.93 ms |
| 9b456b77cfc279bd3d80822b553952720e452fddc05c47cac387f1d4f6da6700-spend-1 | 2.69 us | **436 ns** | 2.33 us | 10.54 us | 2.84 us | 7.05 us | 3.23 us | 14.34 us | 242.18 us | 238.75 us | 21.31 us | 6.69 us | 5.75 us | 2.65 us | 14.00 us | 15.70 us | 1.93 ms |
| 9d61863e3a770cc83ec05bccd87b25c28eba22f423a0a63acbeea17fa23e5499-spend-0 | 17.07 us | **8.39 us** | 16.86 us | 124.14 us | 18.99 us | 38.79 us | 14.80 us | 45.02 us | 1.13 ms | 1.05 ms | 75.71 us | 26.00 us | 26.81 us | 16.88 us | 95.20 us | 103.50 us | 48.73 ms |
| 9d61863e3a770cc83ec05bccd87b25c28eba22f423a0a63acbeea17fa23e5499-withdraw-0 | 291.23 us | 300.97 us | 380.66 us | 605.61 us | 401.64 us | **242.80 us** | 256.16 us | 505.19 us | 6.71 ms | 7.13 ms | 421.08 us | 392.77 us | 410.57 us | 353.11 us | 1.80 ms | 2.01 ms | 130.01 ms |
| a640b437d8b74eb832e1eb42b537419ef29ae4a7f027781817810ab3891217cf-spend-0 | 13.59 us | **3.45 us** | 13.57 us | 60.01 us | 17.92 us | 33.53 us | 13.54 us | 43.08 us | 1.16 ms | 1.12 ms | 42.88 us | 25.50 us | 26.56 us | 14.10 us | 89.10 us | 101.30 us | 28.52 ms |
| a640b437d8b74eb832e1eb42b537419ef29ae4a7f027781817810ab3891217cf-spend-2 | 4.38 us | **1.18 us** | 4.44 us | 31.51 us | 5.61 us | 25.16 us | 5.16 us | 20.14 us | 623.69 us | 659.33 us | 25.75 us | 9.90 us | 10.19 us | 5.21 us | 27.10 us | 31.20 us | 16.43 ms |
| a640b437d8b74eb832e1eb42b537419ef29ae4a7f027781817810ab3891217cf-withdraw-0 | 351.60 us | 336.40 us | 335.59 us | 744.88 us | 515.28 us | **268.89 us** | 347.28 us | 659.67 us | 13.73 ms | 14.26 ms | 1.31 ms | 541.89 us | 571.69 us | 381.61 us | 1.90 ms | 2.30 ms | 215.50 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-spend-0 | 4.39 us | **1.16 us** | 4.42 us | 34.19 us | 5.73 us | 29.91 us | 5.24 us | 19.62 us | 728.81 us | 758.97 us | 26.02 us | 10.00 us | 10.26 us | 5.24 us | 27.80 us | 31.30 us | 16.26 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-spend-1 | 13.71 us | **3.52 us** | 13.47 us | 60.39 us | 17.98 us | 36.86 us | 13.69 us | 42.88 us | 1.28 ms | 1.19 ms | 43.17 us | 26.02 us | 26.77 us | 14.01 us | 88.20 us | 101.90 us | 28.65 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-spend-3 | 4.43 us | **1.16 us** | 4.37 us | 35.30 us | 5.82 us | 29.82 us | 5.05 us | 19.67 us | 738.39 us | 737.33 us | 25.95 us | 9.90 us | 10.20 us | 5.22 us | 27.20 us | 31.20 us | 16.30 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-withdraw-0 | 443.14 us | 353.03 us | 420.92 us | 922.06 us | 638.95 us | **328.16 us** | 445.51 us | 829.80 us | 17.98 ms | 18.80 ms | 1.61 ms | 693.22 us | 734.23 us | 475.36 us | 2.45 ms | 2.95 ms | 248.54 ms |
| b045c8789a4d7d250c7971e12d4bd0a7e423015e18489e91b1d42967c0c1aea6-spend-0 | 136.05 us | **34.68 us** | 135.42 us | 256.51 us | 163.29 us | 78.73 us | 90.19 us | 300.53 us | 4.23 ms | 4.22 ms | 186.73 us | 195.80 us | 203.59 us | 115.33 us | 737.70 us | 830.70 us | FAIL |
| beaa9d1683d7bdde24a920f2561b0b9dbe90b652c18b3e59154cfd222c5f696f-spend-1 | 43.06 us | **15.96 us** | 40.49 us | 92.49 us | 60.29 us | 52.53 us | 40.06 us | 104.83 us | 2.77 ms | 2.75 ms | 88.53 us | 70.51 us | 73.81 us | 46.38 us | 264.10 us | 306.90 us | 28.03 ms |
| beaa9d1683d7bdde24a920f2561b0b9dbe90b652c18b3e59154cfd222c5f696f-spend-3 | 88.58 us | **31.26 us** | 85.57 us | 178.50 us | 118.26 us | 82.35 us | 78.88 us | 182.72 us | 6.09 ms | 5.61 ms | 255.51 us | 132.13 us | 141.30 us | 94.79 us | 499.80 us | 579.70 us | 51.02 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-mint-0 | 20.65 us | **11.95 us** | 25.23 us | 117.78 us | 29.44 us | 43.42 us | 21.90 us | 61.97 us | 1.58 ms | 1.61 ms | 38.37 us | 37.24 us | 37.90 us | 23.71 us | 134.50 us | 151.80 us | 44.45 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-mint-1 | 76.01 us | **40.05 us** | 95.70 us | 244.85 us | 110.77 us | 97.94 us | 85.63 us | 182.07 us | 5.86 ms | 5.89 ms | 183.94 us | 135.16 us | 139.45 us | 81.67 us | 510.80 us | 587.40 us | 59.73 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-spend-0 | 489.95 us | 1.73 ms | 589.81 us | 1.32 ms | 715.06 us | **414.52 us** | 540.36 us | 1.05 ms | 29.61 ms | 28.61 ms | 1.13 ms | 834.33 us | 847.09 us | 545.89 us | 2.95 ms | 3.52 ms | 282.54 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-spend-2 | 418.78 us | 982.09 us | 515.26 us | 1.10 ms | 593.66 us | **364.15 us** | 456.25 us | 900.38 us | 27.92 ms | 27.99 ms | 1.02 ms | 710.07 us | 707.57 us | 451.05 us | 2.54 ms | 3.17 ms | 251.68 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-spend-3 | 100.24 us | **52.99 us** | 123.56 us | 292.23 us | 145.20 us | 116.77 us | 106.91 us | 228.31 us | 8.15 ms | 8.45 ms | 297.12 us | 169.23 us | 174.19 us | 110.89 us | 658.40 us | 800.20 us | 70.92 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-0 | 4.40 us | **1.23 us** | 4.53 us | 34.57 us | 5.69 us | 34.92 us | 5.08 us | 19.89 us | 837.98 us | 860.25 us | 26.07 us | 10.12 us | 10.15 us | 5.20 us | 28.30 us | 31.20 us | 16.69 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-1 | 4.34 us | **1.22 us** | 4.39 us | 34.66 us | 5.85 us | 34.64 us | 5.08 us | 19.51 us | 800.61 us | 807.16 us | 26.18 us | 10.09 us | 10.15 us | 5.28 us | 28.60 us | 31.40 us | 17.42 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-2 | 13.62 us | **3.56 us** | 13.79 us | 60.60 us | 18.38 us | 43.06 us | 13.55 us | 43.16 us | 1.28 ms | 1.27 ms | 43.27 us | 26.09 us | 26.90 us | 14.18 us | 91.90 us | 101.60 us | 28.63 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-4 | 4.43 us | **1.18 us** | 4.46 us | 34.40 us | 5.63 us | 34.97 us | 5.12 us | 20.17 us | 815.03 us | 842.33 us | 26.23 us | 10.01 us | 10.26 us | 5.32 us | 28.70 us | 31.10 us | 16.27 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-withdraw-0 | 527.23 us | 413.12 us | 497.89 us | 1.09 ms | 773.74 us | **392.09 us** | 545.33 us | 963.36 us | 21.67 ms | 21.95 ms | 1.92 ms | 833.33 us | 880.63 us | 558.02 us | 3.01 ms | 3.49 ms | 281.03 ms |
| c6aa9ec93c2e4fe6396240b1fae8ed4a1e5960403af40ae1d52d0753beced05c-spend-2 | 65.85 us | **18.38 us** | 55.53 us | 122.23 us | 83.97 us | 48.91 us | 52.29 us | 160.86 us | 3.12 ms | 3.08 ms | 99.98 us | 106.01 us | 116.87 us | 54.38 us | 370.40 us | 398.20 us | 49.44 ms |
| c6aa9ec93c2e4fe6396240b1fae8ed4a1e5960403af40ae1d52d0753beced05c-spend-3 | 762.57 us | 1.60 ms | 730.51 us | 1.44 ms | 1.17 ms | **439.77 us** | 786.19 us | 1.78 ms | 17.94 ms | 18.47 ms | 1.35 ms | 1.46 ms | 1.57 ms | 701.66 us | 4.43 ms | 4.78 ms | 484.24 ms |
| d07abba71f61a3da474a8559df90d5403498c99d3bad640e4e413e97adbf5f45-spend-2 | 20.54 us | **10.74 us** | 20.80 us | 130.09 us | 22.64 us | 38.47 us | 17.03 us | 50.36 us | 1.17 ms | 1.12 ms | 96.24 us | 29.77 us | 30.65 us | 20.14 us | 116.20 us | 123.60 us | 49.98 ms |
| d07abba71f61a3da474a8559df90d5403498c99d3bad640e4e413e97adbf5f45-withdraw-0 | 17.97 us | **8.13 us** | 17.75 us | 55.56 us | 21.45 us | 30.45 us | 14.66 us | 47.45 us | 1.05 ms | 1.08 ms | 109.07 us | 26.92 us | 27.42 us | 20.89 us | 99.50 us | 108.20 us | 16.27 ms |
| d07abba71f61a3da474a8559df90d5403498c99d3bad640e4e413e97adbf5f45-withdraw-1 | 312.02 us | 383.54 us | 421.28 us | 663.05 us | 440.10 us | **272.53 us** | 286.18 us | 567.78 us | 6.89 ms | 7.20 ms | 473.64 us | 419.56 us | 450.91 us | 385.18 us | 1.99 ms | 2.23 ms | 135.08 ms |
| dfcf1fe2a0bca423b0e7260a24922c0437785c894ecb27fef5587c2d4d5f1227-spend-0 | 13.53 us | **3.45 us** | 13.48 us | 60.18 us | 18.08 us | 34.57 us | 13.60 us | 43.24 us | 1.16 ms | 1.13 ms | 43.70 us | 25.42 us | 26.75 us | 14.10 us | 96.50 us | 101.60 us | 28.51 ms |
| dfcf1fe2a0bca423b0e7260a24922c0437785c894ecb27fef5587c2d4d5f1227-spend-1 | 4.38 us | **1.19 us** | 4.48 us | 34.70 us | 5.77 us | 27.49 us | 5.11 us | 20.46 us | 668.99 us | 681.17 us | 27.83 us | 10.17 us | 10.18 us | 5.25 us | 29.30 us | 31.30 us | 16.18 ms |
| dfcf1fe2a0bca423b0e7260a24922c0437785c894ecb27fef5587c2d4d5f1227-withdraw-0 | 355.32 us | 333.74 us | 329.54 us | 747.77 us | 515.68 us | **279.20 us** | 348.75 us | 660.87 us | 14.83 ms | 14.85 ms | 1.34 ms | 547.38 us | 575.84 us | 384.76 us | 2.14 ms | 2.30 ms | 214.55 ms |
| e03d515e7ff1e5754c4545babdecf3ef754e1b787db0f03cfede7e3dc2d6b826-spend-0 | 4.45 us | **1.20 us** | 4.47 us | 34.64 us | 5.71 us | 26.64 us | 4.94 us | 19.81 us | 651.19 us | 698.43 us | 25.93 us | 10.08 us | 10.17 us | 5.31 us | 27.40 us | 31.10 us | 16.16 ms |
| e03d515e7ff1e5754c4545babdecf3ef754e1b787db0f03cfede7e3dc2d6b826-spend-2 | 13.49 us | **3.43 us** | 13.69 us | 64.20 us | 18.02 us | 35.38 us | 13.65 us | 44.41 us | 1.20 ms | 1.16 ms | 43.07 us | 25.50 us | 27.05 us | 14.15 us | 88.30 us | 101.60 us | 28.51 ms |
| e03d515e7ff1e5754c4545babdecf3ef754e1b787db0f03cfede7e3dc2d6b826-withdraw-0 | 351.41 us | 331.87 us | 326.29 us | 748.51 us | 512.16 us | **266.30 us** | 345.05 us | 654.32 us | 14.24 ms | 14.55 ms | 1.31 ms | 552.36 us | 599.92 us | 381.43 us | 1.90 ms | 2.28 ms | 213.38 ms |
| e2fbfa2be7dc3f978d4131f60a99085b888b8b7a2123d41400dc4697d6a84df7-spend-0 | 5.46 us | **1.98 us** | 5.28 us | 18.45 us | 7.68 us | 23.81 us | 5.92 us | 23.36 us | 608.62 us | 654.44 us | 9.86 us | 11.72 us | 12.06 us | 5.69 us | 33.60 us | 38.90 us | 5.43 ms |
| e2fbfa2be7dc3f978d4131f60a99085b888b8b7a2123d41400dc4697d6a84df7-spend-1 | 245.63 us | 393.65 us | 239.41 us | 533.45 us | 349.46 us | **189.14 us** | 239.86 us | 505.26 us | 8.11 ms | 8.15 ms | 1.22 ms | 389.45 us | 407.72 us | 249.80 us | 1.36 ms | 1.60 ms | 167.36 ms |
| f401f24221c086d2b5cac02a40dc568b40cdec2acc38326c0204db4958c1e57e-spend-0 | 5.28 us | **1.47 us** | 5.06 us | 34.50 us | 6.46 us | 26.44 us | 6.03 us | 21.67 us | 625.39 us | 646.67 us | 10.31 us | 11.10 us | 11.46 us | 5.47 us | 33.10 us | 38.50 us | 16.16 ms |
| f401f24221c086d2b5cac02a40dc568b40cdec2acc38326c0204db4958c1e57e-spend-2 | 280.08 us | 438.46 us | 277.96 us | 681.38 us | 386.81 us | **245.92 us** | 305.06 us | 533.14 us | 12.21 ms | 12.25 ms | 827.82 us | 440.75 us | 481.20 us | 301.12 us | 1.54 ms | 1.86 ms | 179.72 ms |
| f401f24221c086d2b5cac02a40dc568b40cdec2acc38326c0204db4958c1e57e-withdraw-0 | 7.65 us | **2.55 us** | 8.13 us | 22.18 us | 10.29 us | 25.81 us | 7.94 us | 28.07 us | 1.06 ms | 1.09 ms | 14.18 us | 16.07 us | 16.30 us | 9.51 us | 51.90 us | 59.10 us | 6.27 ms |
| f72cc6d135256d2dcb98b13d5ea222ca234bdae2b3540e446e1331cc50660edd-spend-1 | 13.70 us | **3.45 us** | 13.68 us | 60.31 us | 18.12 us | 34.10 us | 14.09 us | 42.75 us | 1.11 ms | 1.09 ms | 42.80 us | 26.25 us | 26.79 us | 14.13 us | 89.90 us | 101.50 us | 28.55 ms |
| f72cc6d135256d2dcb98b13d5ea222ca234bdae2b3540e446e1331cc50660edd-spend-2 | 4.40 us | **1.21 us** | 4.45 us | 34.48 us | 5.62 us | 26.98 us | 5.11 us | 19.90 us | 658.49 us | 652.68 us | 25.73 us | 10.01 us | 10.19 us | 5.21 us | 27.20 us | 31.20 us | 16.16 ms |
| f72cc6d135256d2dcb98b13d5ea222ca234bdae2b3540e446e1331cc50660edd-withdraw-0 | 350.20 us | 315.41 us | 330.91 us | 751.68 us | 505.46 us | **276.65 us** | 344.16 us | 650.51 us | 14.05 ms | 14.73 ms | 1.31 ms | 540.52 us | 583.24 us | 394.31 us | 1.90 ms | 2.29 ms | 215.86 ms |

---
*Generated by [cardano-plutus-vm-benchmark](https://github.com/blinklabs-io/cardano-plutus-vm-benchmark)*