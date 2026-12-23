# Cardano Plutus VM Benchmark Results

**Date:** 2026-12-23

**Corpus:** Mainnet validators (`mainnet_recent`): every script of 40 of 522 transactions (102 of 1360 programs), selected with seed 1. The per-script tables list every program measured.

## Environment
```
date: 2026-12-23T05:24:02+00:00
kernel: 6.8.0-155-generic
cpu: Intel(R) Core(TM) i7-6700 CPU @ 3.40GHz (x86_64)
cores: 8
memory: 15Gi
corpus: mainnet_recent (102 of 1360 programs from 40 of 522 transactions, sample 40, seed 1; list in corpus.txt)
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

### Per transaction (geometric mean of 40 transaction totals)

*Each VM's time for a transaction is the sum of its times for every script the transaction runs. A VM that fails any script fails the transaction, which is assigned the slowest competitor's total.*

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

### Summary (geometric mean across all scripts)

*Note: VMs that fail or skip a script are assigned the slowest competitor's time for that script.*

| VM | Language | Geo Mean | vs Fastest |
|---|---|---|---|
| **Plutigo CEK (Go)** | Go | 132.66 us | 1.00x |
| **Amaru UPLC CEK (Rust)** | Rust | 138.23 us | 1.04x |
| **Scalus CEK (Scala / JVM)** | Scala / JVM | 165.67 us | 1.25x |
| **Chrysalis CEK (C# / .NET)** | C# / .NET | 204.13 us | 1.54x |
| **Chrysalis CEK (C# / .NET AOT)** | C# / .NET AOT | 208.98 us | 1.58x |
| **Plutuz CEK (Zig)** | Zig | 286.70 us | 2.16x |
| **plutus-core CEK (Haskell / GHC)** | Haskell / GHC | 420.37 us | 3.17x |
| **blaze-plutus CEK (TypeScript / Node V8)** | TypeScript / Node V8 | 592.04 us | 4.46x |
| **blaze-plutus CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 781.98 us | 5.89x |
| **Aiken UPLC CEK (Rust)** | Rust | 1.88 ms | 14.16x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 3.61 ms | 27.24x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT)** | TypeScript / Bun AOT | 3.72 ms | 28.04x |
| **opshin CEK (Python / CPython)** | Python / CPython | 57.12 ms | 430.58x |

#### Script Coverage

| VM | Passed | Failed | Missing | Total |
|---|---|---|---|---|
| Plutigo CEK (Go) | 102 | 0 | 0 | 102 |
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

| Script | plutus-core CEK (Haskell / GHC) | Scalus CEK (Scala / JVM) | Amaru UPLC CEK (Rust) | Aiken UPLC CEK (Rust) | Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | Plutuz CEK (Zig) | Chrysalis CEK (C# / .NET) | Chrysalis CEK (C# / .NET AOT) | Plutigo CEK (Go) | blaze-plutus CEK (TypeScript / Bun JSC) | blaze-plutus CEK (TypeScript / Node V8) | opshin CEK (Python / CPython) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 04cb6786e24f2690d94e908b31b02213b0befe91ac58923ac57951726df25cc9-spend-1 | 31.52 us | 13.36 us | 11.30 us | 195.57 us | 258.85 us | 338.99 us | 28.05 us | 15.27 us | 15.26 us | **10.72 us** | 52.50 us | 39.10 us | 3.54 ms |
| 0fc112573cf010b19921588bbc2b86a62e66b980e891ef482fd3e310c6d4ace8-spend-0 | 31.77 us | 13.24 us | 11.24 us | 194.32 us | 261.07 us | 327.99 us | 27.78 us | 15.31 us | 15.00 us | **10.70 us** | 53.70 us | 36.70 us | 3.49 ms |
| 1fa35fdb02def65d70348c4a0a1a3b749a93c8f267dc8b531347936388028a18-spend-0 | 1.56 ms | 671.38 us | 591.04 us | 5.46 ms | 12.14 ms | 14.76 ms | 1.98 ms | 928.74 us | 996.41 us | **556.18 us** | 3.74 ms | 3.42 ms | 261.66 ms |
| 1fa35fdb02def65d70348c4a0a1a3b749a93c8f267dc8b531347936388028a18-spend-2 | 89.61 us | 37.33 us | 31.89 us | 553.65 us | 1.01 ms | 1.00 ms | 37.66 us | 41.69 us | 42.22 us | **29.92 us** | 160.00 us | 101.00 us | 9.71 ms |
| 1fa35fdb02def65d70348c4a0a1a3b749a93c8f267dc8b531347936388028a18-spend-3 | 89.73 us | 37.07 us | 31.71 us | 543.83 us | 992.36 us | 1.00 ms | 37.28 us | 41.78 us | 42.09 us | **30.62 us** | 166.20 us | 100.70 us | 9.87 ms |
| 206ac25b32f1ff0becac4a4ca788f833910b0fc2ad0ed3507577f89ed40a1f3d-spend-0 | 1.28 ms | 711.29 us | **565.66 us** | 4.21 ms | 15.35 ms | 14.94 ms | 1.91 ms | 986.20 us | 1.03 ms | 668.71 us | 4.10 ms | 3.69 ms | 261.07 ms |
| 206ac25b32f1ff0becac4a4ca788f833910b0fc2ad0ed3507577f89ed40a1f3d-spend-1 | 165.41 us | 57.09 us | 52.92 us | 946.15 us | 1.36 ms | 1.38 ms | 108.38 us | 63.36 us | 65.58 us | **47.12 us** | 246.60 us | 185.20 us | 18.68 ms |
| 316b997bb14d86e3fa1af6dc4898b307f4ff182c1d511462cd3f455362836e47-spend-0 | 813.16 us | 257.94 us | 211.40 us | 3.16 ms | 3.76 ms | 3.92 ms | 398.71 us | 333.29 us | 346.29 us | **191.32 us** | 983.70 us | 746.80 us | 93.68 ms |
| 316b997bb14d86e3fa1af6dc4898b307f4ff182c1d511462cd3f455362836e47-withdraw-0 | 1.21 ms | 733.06 us | **506.53 us** | 3.68 ms | 10.28 ms | 10.43 ms | 825.55 us | 818.05 us | 837.64 us | 611.77 us | 3.75 ms | 3.22 ms | 182.58 ms |
| 3598b54af22fda534e594138b0703ff7971c24c75a63190ec303a3ce497ab244-spend-0 | 32.05 us | 13.44 us | 11.55 us | 193.05 us | 345.06 us | 330.12 us | 30.24 us | 15.30 us | 15.36 us | **10.74 us** | 51.10 us | 40.50 us | 3.45 ms |
| 37a68e7227267dc3ee41b94949c45a84a5c2a8d01cb1dc646333618af9eaee63-spend-0 | 82.44 us | 33.11 us | 29.50 us | 495.36 us | 903.89 us | 890.32 us | 35.97 us | 38.97 us | 38.47 us | **27.01 us** | 157.00 us | 109.10 us | 9.86 ms |
| 37a68e7227267dc3ee41b94949c45a84a5c2a8d01cb1dc646333618af9eaee63-spend-1 | 1.41 ms | 570.11 us | 484.24 us | 5.27 ms | 11.48 ms | 11.91 ms | 1.72 ms | 777.19 us | 821.65 us | **461.32 us** | 2.89 ms | 2.53 ms | 221.40 ms |
| 3cff44e46e2d4712017a72cd2fe5272270af0f55745fec48b74442fd017df379-spend-0 | 521.06 us | 254.76 us | **200.29 us** | 2.11 ms | 7.42 ms | 7.56 ms | 631.25 us | 324.55 us | 335.53 us | 219.45 us | 1.43 ms | 1.17 ms | 97.32 ms |
| 3e3b0282bf031ff6fc34d7706ecba6c2dfb7676cf53d7d54f5fb9c1c5991753c-spend-1 | 1.40 ms | 568.10 us | 480.77 us | 5.18 ms | 11.41 ms | 11.76 ms | 1.71 ms | 755.47 us | 853.50 us | **459.11 us** | 2.96 ms | 2.56 ms | 234.04 ms |
| 3e3b0282bf031ff6fc34d7706ecba6c2dfb7676cf53d7d54f5fb9c1c5991753c-spend-2 | 83.77 us | 33.32 us | 29.59 us | 488.90 us | 889.59 us | 891.63 us | 36.40 us | 40.21 us | 39.56 us | **28.30 us** | 154.20 us | 107.80 us | 9.70 ms |
| 43dfbfbefaa184ed1010ecd05c2f5b96dd29bc062d08bc97f26187a1bd30738f-spend-0 | 77.95 us | 23.85 us | 24.64 us | 375.66 us | 549.75 us | 551.82 us | 34.80 us | 33.48 us | 32.65 us | **22.64 us** | 121.00 us | 87.00 us | 9.30 ms |
| 4d0688efbb6c86bed339d4e32c6d6bac32cd12f7b58a3f05ed6c1946c6abaa7f-spend-0 | 1.29 ms | 585.70 us | **503.44 us** | 4.26 ms | 18.44 ms | 18.91 ms | 1.01 ms | 875.27 us | 887.47 us | 527.10 us | 3.50 ms | 2.85 ms | 247.80 ms |
| 4d0688efbb6c86bed339d4e32c6d6bac32cd12f7b58a3f05ed6c1946c6abaa7f-spend-1 | 1.69 ms | 609.24 us | 539.29 us | 5.51 ms | 17.53 ms | 18.10 ms | 1.12 ms | 935.63 us | 944.15 us | **505.49 us** | 3.13 ms | 2.59 ms | 258.57 ms |
| 4d0688efbb6c86bed339d4e32c6d6bac32cd12f7b58a3f05ed6c1946c6abaa7f-spend-3 | 556.71 us | 297.70 us | 256.33 us | 2.11 ms | 10.30 ms | 10.59 ms | 559.42 us | 423.89 us | 423.99 us | **255.83 us** | 1.69 ms | 1.41 ms | 114.70 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-0 | 396.50 us | 150.93 us | 113.07 us | 2.07 ms | 2.74 ms | 2.78 ms | 209.37 us | 160.79 us | 163.97 us | **101.75 us** | 587.50 us | 434.70 us | 53.78 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-1 | 396.71 us | 148.53 us | 113.65 us | 2.06 ms | 2.74 ms | 2.82 ms | 208.86 us | 160.10 us | 165.51 us | **101.51 us** | 598.50 us | 434.80 us | 50.21 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-2 | 397.84 us | 149.97 us | 113.61 us | 2.08 ms | 2.73 ms | 2.83 ms | 209.19 us | 157.15 us | 164.23 us | **101.93 us** | 604.30 us | 434.20 us | 51.38 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-4 | 279.25 us | 94.10 us | 81.74 us | 1.58 ms | 1.96 ms | 2.01 ms | 144.76 us | 109.36 us | 106.36 us | **74.49 us** | 406.10 us | 281.00 us | 33.09 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-withdraw-0 | 2.56 ms | 1.24 ms | **1.11 ms** | 7.52 ms | 37.55 ms | 37.82 ms | 4.04 ms | 1.93 ms | 2.01 ms | 1.19 ms | 7.90 ms | 6.84 ms | 482.29 ms |
| 5580e04420083bd288188d7eef5c40398d334a4fba8b066a7f1b91e89c57e478-spend-0 | 1.85 ms | 716.60 us | 589.88 us | 6.19 ms | 15.38 ms | 15.83 ms | 1.32 ms | 848.33 us | 877.42 us | **562.68 us** | 3.30 ms | 2.87 ms | 249.08 ms |
| 5580e04420083bd288188d7eef5c40398d334a4fba8b066a7f1b91e89c57e478-spend-1 | 226.74 us | 72.83 us | 66.74 us | 1.29 ms | 1.26 ms | 1.32 ms | 118.55 us | 87.93 us | 89.73 us | **58.58 us** | 318.30 us | 229.40 us | 30.67 ms |
| 5580e04420083bd288188d7eef5c40398d334a4fba8b066a7f1b91e89c57e478-withdraw-0 | 84.00 us | 36.07 us | **29.72 us** | 471.31 us | 1.25 ms | 1.28 ms | 35.62 us | 39.72 us | 40.16 us | 30.31 us | 171.40 us | 115.70 us | 9.66 ms |
| 56c90a79fb6c5d5fcdfa7306c93f458ce90b97a8d4109b271a0c2d21e987b345-spend-1 | 351.08 us | 161.60 us | **140.91 us** | 1.44 ms | 6.33 ms | 6.46 ms | 328.83 us | 222.99 us | 229.10 us | 152.59 us | 966.70 us | 879.10 us | 67.32 ms |
| 56c90a79fb6c5d5fcdfa7306c93f458ce90b97a8d4109b271a0c2d21e987b345-spend-3 | 198.19 us | 78.26 us | 73.97 us | 951.64 us | 2.59 ms | 2.67 ms | 135.51 us | 111.09 us | 110.88 us | **73.59 us** | 459.40 us | 403.80 us | 32.46 ms |
| 5c86af86bef9773d582ed641789add4c32df3dbd442a2d7a523239006e721928-spend-0 | 248.78 us | 80.72 us | 70.01 us | 1.38 ms | 1.46 ms | 1.51 ms | 136.80 us | 93.80 us | 96.67 us | **63.91 us** | 348.30 us | 242.10 us | 30.43 ms |
| 5c86af86bef9773d582ed641789add4c32df3dbd442a2d7a523239006e721928-spend-2 | 368.50 us | 135.56 us | 102.91 us | 1.91 ms | 2.25 ms | 2.39 ms | 201.28 us | 145.82 us | 150.95 us | **92.12 us** | 562.60 us | 397.80 us | 51.88 ms |
| 5c86af86bef9773d582ed641789add4c32df3dbd442a2d7a523239006e721928-withdraw-0 | 1.90 ms | 780.91 us | **637.95 us** | 6.30 ms | 18.84 ms | 19.34 ms | 1.91 ms | 1.01 ms | 1.06 ms | 647.14 us | 4.22 ms | 3.43 ms | 289.26 ms |
| 5cf5f0fb43ef1f8664b037e06b8265b51b6857ab2e8c626fc2fa10a4157f9cdb-spend-0 | 368.88 us | 138.87 us | 103.63 us | 1.90 ms | 2.31 ms | 2.33 ms | 202.22 us | 146.10 us | 150.42 us | **92.36 us** | 561.90 us | 404.20 us | 49.12 ms |
| 5cf5f0fb43ef1f8664b037e06b8265b51b6857ab2e8c626fc2fa10a4157f9cdb-spend-1 | 251.81 us | 80.93 us | 70.67 us | 1.43 ms | 1.53 ms | 1.52 ms | 136.88 us | 93.04 us | 92.66 us | **64.05 us** | 362.10 us | 245.40 us | 31.11 ms |
| 5cf5f0fb43ef1f8664b037e06b8265b51b6857ab2e8c626fc2fa10a4157f9cdb-withdraw-0 | 1.97 ms | 783.80 us | **648.11 us** | 6.31 ms | 19.39 ms | 19.83 ms | 2.00 ms | 1.02 ms | 1.07 ms | 672.04 us | 4.24 ms | 3.47 ms | 291.29 ms |
| 5e1d902963b3cef77bd9bff968f8f93229853319bc7e606302094a80ac4e8bbc-spend-1 | 31.61 us | 13.32 us | 11.18 us | 191.77 us | 339.72 us | 344.28 us | 30.30 us | 15.36 us | 15.01 us | **10.69 us** | 54.30 us | 39.70 us | 3.46 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-0 | 400.25 us | 150.58 us | 114.22 us | 2.08 ms | 2.82 ms | 2.86 ms | 210.23 us | 162.41 us | 164.34 us | **102.11 us** | 643.50 us | 437.00 us | 50.89 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-2 | 280.39 us | 96.08 us | 83.76 us | 1.59 ms | 2.05 ms | 2.04 ms | 145.88 us | 112.22 us | 106.73 us | **75.14 us** | 430.90 us | 282.50 us | 35.17 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-3 | 397.61 us | 153.63 us | 113.69 us | 2.09 ms | 2.80 ms | 2.82 ms | 210.49 us | 160.52 us | 162.26 us | **103.45 us** | 624.00 us | 438.00 us | 50.59 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-4 | 399.08 us | 151.96 us | 112.88 us | 2.14 ms | 2.80 ms | 2.87 ms | 210.58 us | 159.33 us | 162.44 us | **102.52 us** | 629.00 us | 437.30 us | 51.57 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-withdraw-0 | 2.57 ms | 1.22 ms | **1.09 ms** | 7.31 ms | 36.81 ms | 37.08 ms | 3.99 ms | 1.86 ms | 1.95 ms | 1.18 ms | 8.11 ms | 6.76 ms | 477.24 ms |
| 81af9388c7fb7f1a557c802069ab2f8cae1b441dc46e3755d98e10c825a672f4-spend-0 | 763.45 us | 237.55 us | 197.40 us | 2.92 ms | 3.06 ms | 3.24 ms | 389.37 us | 314.48 us | 313.12 us | **174.85 us** | 913.40 us | 687.30 us | 91.20 ms |
| 81af9388c7fb7f1a557c802069ab2f8cae1b441dc46e3755d98e10c825a672f4-withdraw-0 | 1.15 ms | 702.19 us | **499.96 us** | 3.44 ms | 9.59 ms | 10.01 ms | 825.09 us | 809.11 us | 847.55 us | 592.65 us | 3.75 ms | 3.04 ms | 182.06 ms |
| 8524a1608a92eeb70d670b153789a0344de435bf46ffa21720cae67355d70c08-spend-1 | 368.05 us | 134.49 us | 103.32 us | 1.90 ms | 2.27 ms | 2.31 ms | 201.83 us | 144.24 us | 152.55 us | **92.05 us** | 565.50 us | 397.70 us | 51.60 ms |
| 8524a1608a92eeb70d670b153789a0344de435bf46ffa21720cae67355d70c08-spend-2 | 248.79 us | 80.88 us | 70.19 us | 1.41 ms | 1.50 ms | 1.50 ms | 136.91 us | 92.11 us | 95.80 us | **65.34 us** | 355.40 us | 241.80 us | 30.44 ms |
| 8524a1608a92eeb70d670b153789a0344de435bf46ffa21720cae67355d70c08-withdraw-0 | 1.90 ms | 775.07 us | **641.82 us** | 6.44 ms | 18.35 ms | 19.31 ms | 1.92 ms | 1.02 ms | 1.05 ms | 651.24 us | 4.23 ms | 3.41 ms | 286.98 ms |
| 8864ea90e54f74150e7f58d4680e9b9a0959ace4d7048a942cd7a2adfb0a3e3d-spend-0 | 93.46 us | 33.77 us | 31.13 us | 466.33 us | 913.57 us | 923.78 us | 62.34 us | 44.06 us | 44.30 us | **30.59 us** | 161.30 us | 115.10 us | 12.59 ms |
| 8864ea90e54f74150e7f58d4680e9b9a0959ace4d7048a942cd7a2adfb0a3e3d-withdraw-0 | 354.92 us | 169.02 us | **142.53 us** | 1.35 ms | 4.23 ms | 4.51 ms | 356.00 us | 233.85 us | 244.15 us | 149.38 us | 882.20 us | 757.90 us | 65.16 ms |
| 89553182a5487bd6705877584384095e764058416d9561ebd6ae9b7701ed9b01-spend-0 | 249.74 us | 80.12 us | 70.49 us | 1.42 ms | 1.45 ms | 1.52 ms | 137.61 us | 95.62 us | 98.34 us | **63.85 us** | 359.80 us | 241.80 us | 31.03 ms |
| 89553182a5487bd6705877584384095e764058416d9561ebd6ae9b7701ed9b01-spend-1 | 367.43 us | 135.65 us | 103.69 us | 1.88 ms | 2.25 ms | 2.33 ms | 211.81 us | 145.83 us | 149.26 us | **92.12 us** | 553.40 us | 398.30 us | 50.83 ms |
| 89553182a5487bd6705877584384095e764058416d9561ebd6ae9b7701ed9b01-withdraw-0 | 1.90 ms | 775.04 us | **637.74 us** | 6.44 ms | 18.94 ms | 19.22 ms | 1.91 ms | 1.03 ms | 1.05 ms | 649.54 us | 4.17 ms | 3.41 ms | 282.56 ms |
| 8d8b269e8998bbc54b0a770089ee9f36bf5a48eff7c1cdc7c92872b928c0d7c8-spend-1 | 1.86 ms | 740.79 us | 601.10 us | 6.19 ms | 16.14 ms | 16.85 ms | 1.39 ms | 851.61 us | 875.90 us | **572.54 us** | 3.46 ms | 2.96 ms | 253.60 ms |
| 8d8b269e8998bbc54b0a770089ee9f36bf5a48eff7c1cdc7c92872b928c0d7c8-spend-2 | 231.05 us | 76.42 us | 66.71 us | 1.30 ms | 1.31 ms | 1.36 ms | 109.46 us | 90.31 us | 91.95 us | **59.06 us** | 320.40 us | 231.60 us | 29.12 ms |
| 8d8b269e8998bbc54b0a770089ee9f36bf5a48eff7c1cdc7c92872b928c0d7c8-withdraw-0 | 85.60 us | 37.21 us | **30.62 us** | 474.06 us | 1.34 ms | 1.34 ms | 37.56 us | 43.22 us | 43.89 us | 31.78 us | 180.40 us | 124.70 us | 10.63 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-0 | 401.91 us | 152.10 us | 119.67 us | 2.08 ms | 2.77 ms | 2.93 ms | 209.55 us | 157.99 us | 168.98 us | **104.18 us** | 590.00 us | 437.90 us | 52.79 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-1 | 401.12 us | 151.10 us | 113.80 us | 2.07 ms | 2.76 ms | 2.87 ms | 209.78 us | 161.33 us | 165.91 us | **102.32 us** | 604.70 us | 438.10 us | 51.71 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-2 | 281.11 us | 94.69 us | 82.04 us | 1.60 ms | 2.02 ms | 2.06 ms | 145.94 us | 110.73 us | 116.30 us | **75.20 us** | 422.60 us | 282.40 us | 33.91 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-3 | 404.74 us | 150.58 us | 114.17 us | 2.08 ms | 2.82 ms | 2.85 ms | 209.97 us | 159.23 us | 165.03 us | **103.94 us** | 599.00 us | 437.50 us | 50.66 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-withdraw-0 | 2.56 ms | 1.24 ms | **1.11 ms** | 7.33 ms | 37.26 ms | 37.51 ms | 3.96 ms | 1.86 ms | 1.94 ms | 1.17 ms | 8.07 ms | 6.69 ms | 480.08 ms |
| 9821e1defa09d0e9407e4ce6622ead240125df3df75fba63539c55afd841d6f8-spend-1 | 31.76 us | 13.21 us | 11.16 us | 193.19 us | 334.10 us | 337.93 us | 30.20 us | 15.23 us | 15.30 us | **10.78 us** | 60.20 us | 39.80 us | 3.39 ms |
| 9b456b77cfc279bd3d80822b553952720e452fddc05c47cac387f1d4f6da6700-spend-1 | 31.65 us | 13.31 us | 11.37 us | 196.81 us | 332.71 us | 335.93 us | 30.22 us | 15.31 us | 15.35 us | **10.76 us** | 56.50 us | 39.70 us | 3.67 ms |
| 9d61863e3a770cc83ec05bccd87b25c28eba22f423a0a63acbeea17fa23e5499-spend-0 | 774.65 us | 247.83 us | 200.36 us | 2.95 ms | 3.15 ms | 3.34 ms | 388.12 us | 314.54 us | 320.58 us | **175.32 us** | 927.40 us | 683.30 us | 88.39 ms |
| 9d61863e3a770cc83ec05bccd87b25c28eba22f423a0a63acbeea17fa23e5499-withdraw-0 | 1.11 ms | 624.70 us | **450.19 us** | 3.46 ms | 9.30 ms | 9.55 ms | 737.51 us | 738.21 us | 764.86 us | 532.77 us | 3.27 ms | 2.66 ms | 165.94 ms |
| a640b437d8b74eb832e1eb42b537419ef29ae4a7f027781817810ab3891217cf-spend-0 | 368.44 us | 135.69 us | 102.83 us | 1.90 ms | 2.24 ms | 2.37 ms | 200.58 us | 143.58 us | 149.98 us | **92.19 us** | 551.10 us | 398.10 us | 47.79 ms |
| a640b437d8b74eb832e1eb42b537419ef29ae4a7f027781817810ab3891217cf-spend-2 | 252.66 us | 80.62 us | 71.72 us | 1.38 ms | 1.48 ms | 1.52 ms | 136.47 us | 96.41 us | 98.06 us | **63.79 us** | 361.20 us | 241.90 us | 32.30 ms |
| a640b437d8b74eb832e1eb42b537419ef29ae4a7f027781817810ab3891217cf-withdraw-0 | 1.89 ms | 777.68 us | **639.00 us** | 6.30 ms | 19.00 ms | 19.27 ms | 1.90 ms | 1.01 ms | 1.05 ms | 665.38 us | 4.12 ms | 3.41 ms | 287.63 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-spend-0 | 260.58 us | 85.83 us | 74.60 us | 1.45 ms | 1.64 ms | 1.74 ms | 140.51 us | 99.25 us | 101.85 us | **67.95 us** | 379.10 us | 256.60 us | 31.90 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-spend-1 | 378.79 us | 142.77 us | 107.35 us | 1.99 ms | 2.42 ms | 2.47 ms | 204.94 us | 150.18 us | 156.99 us | **96.27 us** | 571.40 us | 412.00 us | 51.04 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-spend-3 | 262.41 us | 84.89 us | 75.15 us | 1.48 ms | 1.67 ms | 1.68 ms | 139.88 us | 99.71 us | 101.71 us | **67.97 us** | 369.80 us | 256.30 us | 31.15 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-withdraw-0 | 2.10 ms | 868.63 us | 753.20 us | 6.56 ms | 23.06 ms | 23.74 ms | 2.22 ms | 1.17 ms | 1.25 ms | **749.61 us** | 4.77 ms | 4.12 ms | 323.53 ms |
| b045c8789a4d7d250c7971e12d4bd0a7e423015e18489e91b1d42967c0c1aea6-spend-0 | 546.61 us | 240.03 us | **186.94 us** | 1.88 ms | 5.22 ms | 5.23 ms | 345.87 us | 352.24 us | 364.30 us | 198.73 us | 1.46 ms | 1.15 ms | FAIL |
| beaa9d1683d7bdde24a920f2561b0b9dbe90b652c18b3e59154cfd222c5f696f-spend-1 | 212.44 us | 89.72 us | **83.47 us** | 972.82 us | 3.19 ms | 3.27 ms | 152.33 us | 126.36 us | 133.95 us | 86.38 us | 568.20 us | 452.30 us | 39.96 ms |
| beaa9d1683d7bdde24a920f2561b0b9dbe90b652c18b3e59154cfd222c5f696f-spend-3 | 355.25 us | 162.89 us | **146.76 us** | 1.47 ms | 6.54 ms | 6.65 ms | 378.73 us | 226.60 us | 235.31 us | 155.47 us | 975.40 us | 806.50 us | 69.64 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-mint-0 | 592.67 us | 195.87 us | 165.58 us | 2.45 ms | 3.31 ms | 3.38 ms | 271.35 us | 262.42 us | 273.62 us | **153.95 us** | 798.30 us | 607.40 us | 76.29 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-mint-1 | 464.64 us | 215.08 us | 185.49 us | 1.89 ms | 7.21 ms | 7.44 ms | 332.81 us | 305.83 us | 313.50 us | **178.07 us** | 1.16 ms | 925.10 us | 88.09 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-spend-0 | 2.29 ms | 998.39 us | **866.47 us** | 6.18 ms | 33.64 ms | 33.56 ms | 1.72 ms | 1.52 ms | 1.53 ms | 868.01 us | 5.31 ms | 4.68 ms | 369.79 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-spend-2 | 2.00 ms | 906.59 us | 762.76 us | 5.68 ms | 30.86 ms | 31.36 ms | 1.56 ms | 1.33 ms | 1.33 ms | **732.68 us** | 4.71 ms | 4.04 ms | 338.75 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-spend-3 | 505.62 us | 245.85 us | 208.77 us | 1.96 ms | 9.71 ms | 9.71 ms | 460.38 us | 352.89 us | 350.71 us | **208.74 us** | 1.30 ms | 1.09 ms | 103.63 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-0 | 269.61 us | 92.36 us | 77.50 us | 1.51 ms | 1.79 ms | 1.88 ms | 142.25 us | 105.51 us | 107.67 us | **71.63 us** | 390.40 us | 263.20 us | 32.77 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-1 | 270.25 us | 91.22 us | 77.96 us | 1.52 ms | 1.79 ms | 1.82 ms | 142.25 us | 107.35 us | 111.31 us | **71.72 us** | 400.60 us | 263.30 us | 32.84 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-2 | 391.24 us | 147.37 us | 109.65 us | 2.01 ms | 2.60 ms | 2.63 ms | 207.24 us | 172.43 us | 162.59 us | **100.34 us** | 589.90 us | 416.30 us | 49.32 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-4 | 268.38 us | 90.55 us | 77.46 us | 1.50 ms | 1.81 ms | 1.83 ms | 142.12 us | 106.69 us | 111.75 us | **71.62 us** | 395.30 us | 263.90 us | 32.72 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-withdraw-0 | 2.26 ms | 954.98 us | 841.29 us | 6.67 ms | 26.08 ms | 26.25 ms | 2.51 ms | 1.37 ms | 1.37 ms | **840.74 us** | 5.56 ms | 4.73 ms | 362.88 ms |
| c6aa9ec93c2e4fe6396240b1fae8ed4a1e5960403af40ae1d52d0753beced05c-spend-2 | 297.41 us | 132.55 us | 107.97 us | 1.28 ms | 3.37 ms | 3.51 ms | 187.25 us | 182.04 us | 193.37 us | **104.40 us** | 712.10 us | 588.80 us | 61.91 ms |
| c6aa9ec93c2e4fe6396240b1fae8ed4a1e5960403af40ae1d52d0753beced05c-spend-3 | 1.99 ms | 1.05 ms | 1.02 ms | 5.78 ms | 20.13 ms | 20.79 ms | 1.77 ms | 1.90 ms | 2.01 ms | **892.71 us** | 7.11 ms | 5.65 ms | 530.33 ms |
| d07abba71f61a3da474a8559df90d5403498c99d3bad640e4e413e97adbf5f45-spend-2 | 776.76 us | 243.02 us | 201.99 us | 2.95 ms | 3.29 ms | 3.45 ms | 410.47 us | 313.17 us | 311.91 us | **182.55 us** | 956.20 us | 708.80 us | 90.32 ms |
| d07abba71f61a3da474a8559df90d5403498c99d3bad640e4e413e97adbf5f45-withdraw-0 | 205.38 us | 66.77 us | **65.48 us** | 928.73 us | 1.61 ms | 1.65 ms | 186.91 us | 101.26 us | 95.35 us | 67.66 us | 358.80 us | 275.00 us | 26.37 ms |
| d07abba71f61a3da474a8559df90d5403498c99d3bad640e4e413e97adbf5f45-withdraw-1 | 1.14 ms | 662.37 us | **477.06 us** | 3.43 ms | 9.11 ms | 9.69 ms | 790.25 us | 762.11 us | 801.08 us | 569.12 us | 3.46 ms | 2.83 ms | 175.34 ms |
| dfcf1fe2a0bca423b0e7260a24922c0437785c894ecb27fef5587c2d4d5f1227-spend-0 | 370.84 us | 136.55 us | 103.56 us | 1.94 ms | 2.28 ms | 2.35 ms | 201.22 us | 144.01 us | 148.94 us | **92.94 us** | 548.80 us | 398.20 us | 47.62 ms |
| dfcf1fe2a0bca423b0e7260a24922c0437785c894ecb27fef5587c2d4d5f1227-spend-1 | 249.87 us | 80.67 us | 70.19 us | 1.38 ms | 1.49 ms | 1.52 ms | 136.62 us | 93.18 us | 98.80 us | **64.25 us** | 329.00 us | 241.30 us | 31.13 ms |
| dfcf1fe2a0bca423b0e7260a24922c0437785c894ecb27fef5587c2d4d5f1227-withdraw-0 | 1.96 ms | 781.59 us | **644.22 us** | 6.31 ms | 19.17 ms | 19.95 ms | 1.95 ms | 1.01 ms | 1.05 ms | 654.73 us | 4.14 ms | 3.44 ms | 288.33 ms |
| e03d515e7ff1e5754c4545babdecf3ef754e1b787db0f03cfede7e3dc2d6b826-spend-0 | 248.85 us | 79.48 us | 70.36 us | 1.39 ms | 1.49 ms | 1.53 ms | 141.26 us | 95.48 us | 98.49 us | **63.68 us** | 352.30 us | 241.70 us | 30.39 ms |
| e03d515e7ff1e5754c4545babdecf3ef754e1b787db0f03cfede7e3dc2d6b826-spend-2 | 369.03 us | 136.19 us | 103.43 us | 1.89 ms | 2.32 ms | 2.35 ms | 201.02 us | 143.73 us | 148.35 us | **91.97 us** | 546.50 us | 397.60 us | 47.91 ms |
| e03d515e7ff1e5754c4545babdecf3ef754e1b787db0f03cfede7e3dc2d6b826-withdraw-0 | 1.90 ms | 776.72 us | 651.52 us | 6.23 ms | 18.76 ms | 20.12 ms | 1.91 ms | 1.02 ms | 1.06 ms | **650.88 us** | 3.91 ms | 3.41 ms | 295.75 ms |
| e2fbfa2be7dc3f978d4131f60a99085b888b8b7a2123d41400dc4697d6a84df7-spend-0 | 82.68 us | 32.85 us | 29.36 us | 504.07 us | 899.04 us | 914.34 us | 35.97 us | 39.19 us | 38.47 us | **26.95 us** | 159.60 us | 107.90 us | 9.32 ms |
| e2fbfa2be7dc3f978d4131f60a99085b888b8b7a2123d41400dc4697d6a84df7-spend-1 | 1.40 ms | 570.71 us | 482.51 us | 5.17 ms | 11.61 ms | 11.67 ms | 1.73 ms | 768.39 us | 820.22 us | **471.55 us** | 3.00 ms | 2.49 ms | 228.11 ms |
| f401f24221c086d2b5cac02a40dc568b40cdec2acc38326c0204db4958c1e57e-spend-0 | 230.53 us | 78.16 us | 66.27 us | 1.34 ms | 1.33 ms | 1.35 ms | 109.87 us | 89.91 us | 91.86 us | **58.91 us** | 316.70 us | 233.20 us | 28.58 ms |
| f401f24221c086d2b5cac02a40dc568b40cdec2acc38326c0204db4958c1e57e-spend-2 | 1.86 ms | 732.94 us | 604.23 us | 6.20 ms | 16.32 ms | 16.85 ms | 1.40 ms | 869.70 us | 903.09 us | **568.62 us** | 3.24 ms | 2.95 ms | 253.19 ms |
| f401f24221c086d2b5cac02a40dc568b40cdec2acc38326c0204db4958c1e57e-withdraw-0 | 85.34 us | 37.20 us | **30.77 us** | 501.35 us | 1.34 ms | 1.37 ms | 37.48 us | 45.59 us | 42.98 us | 31.58 us | 183.00 us | 125.30 us | 10.85 ms |
| f72cc6d135256d2dcb98b13d5ea222ca234bdae2b3540e446e1331cc50660edd-spend-1 | 367.78 us | 136.08 us | 103.24 us | 1.89 ms | 2.27 ms | 2.30 ms | 210.30 us | 143.81 us | 150.38 us | **92.04 us** | 550.40 us | 396.00 us | 49.07 ms |
| f72cc6d135256d2dcb98b13d5ea222ca234bdae2b3540e446e1331cc50660edd-spend-2 | 249.51 us | 78.47 us | 70.27 us | 1.38 ms | 1.47 ms | 1.51 ms | 136.62 us | 94.02 us | 96.89 us | **63.81 us** | 346.60 us | 240.10 us | 31.00 ms |
| f72cc6d135256d2dcb98b13d5ea222ca234bdae2b3540e446e1331cc50660edd-withdraw-0 | 1.89 ms | 772.36 us | **643.65 us** | 6.26 ms | 18.96 ms | 19.35 ms | 1.91 ms | 1.05 ms | 1.05 ms | 649.98 us | 4.19 ms | 3.40 ms | 287.03 ms |

## Eval tier: evaluate a decoded program

The program is decoded before timing; each iteration evaluates it. JIT VMs compile before timing too.

### Per transaction (geometric mean of 40 transaction totals)

*Each VM's time for a transaction is the sum of its times for every script the transaction runs. A VM that fails any script fails the transaction, which is assigned the slowest competitor's total.*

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

### Summary (geometric mean across all scripts)

*Note: VMs that fail or skip a script are assigned the slowest competitor's time for that script.*

| VM | Language | Geo Mean | vs Fastest |
|---|---|---|---|
| **Scalus UPLC→JVM JIT (Scala / JVM)** | Scala / JVM | 13.21 us | 1.00x |
| **Scalus CEK (Scala / JVM)** | Scala / JVM | 30.19 us | 2.28x |
| **Amaru UPLC CEK (Rust)** | Rust | 30.99 us | 2.35x |
| **plutus-core CEK (Haskell / GHC)** | Haskell / GHC | 32.19 us | 2.44x |
| **Plutigo CEK (Go)** | Go | 32.43 us | 2.45x |
| **Chrysalis CEK (C# / .NET)** | C# / .NET | 55.09 us | 4.17x |
| **Chrysalis CEK (C# / .NET AOT)** | C# / .NET AOT | 56.71 us | 4.29x |
| **llvm-uplc post-JIT execution (C++ / LLVM)** | C++ / LLVM | 62.14 us | 4.70x |
| **Aiken UPLC CEK (Rust)** | Rust | 88.38 us | 6.69x |
| **Plutuz CEK (Zig)** | Zig | 102.79 us | 7.78x |
| **Julc CEK (Java / GraalVM)** | Java / GraalVM | 108.34 us | 8.20x |
| **blaze-plutus CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 182.28 us | 13.80x |
| **blaze-plutus CEK (TypeScript / Node V8)** | TypeScript / Node V8 | 206.20 us | 15.61x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT)** | TypeScript / Bun AOT | 2.14 ms | 161.98x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 2.19 ms | 165.45x |
| **opshin CEK (Python / CPython)** | Python / CPython | 33.17 ms | 2510.26x |

#### Script Coverage

| VM | Passed | Failed | Missing | Total |
|---|---|---|---|---|
| Scalus UPLC→JVM JIT (Scala / JVM) | 102 | 0 | 0 | 102 |
| Scalus CEK (Scala / JVM) | 102 | 0 | 0 | 102 |
| Amaru UPLC CEK (Rust) | 102 | 0 | 0 | 102 |
| plutus-core CEK (Haskell / GHC) | 102 | 0 | 0 | 102 |
| Plutigo CEK (Go) | 102 | 0 | 0 | 102 |
| Chrysalis CEK (C# / .NET) | 102 | 0 | 0 | 102 |
| Chrysalis CEK (C# / .NET AOT) | 102 | 0 | 0 | 102 |
| llvm-uplc post-JIT execution (C++ / LLVM) | 102 | 0 | 0 | 102 |
| Aiken UPLC CEK (Rust) | 102 | 0 | 0 | 102 |
| Plutuz CEK (Zig) | 102 | 0 | 0 | 102 |
| Julc CEK (Java / GraalVM) | 102 | 0 | 0 | 102 |
| blaze-plutus CEK (TypeScript / Bun JSC) | 102 | 0 | 0 | 102 |
| blaze-plutus CEK (TypeScript / Node V8) | 102 | 0 | 0 | 102 |
| Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | 102 | 0 | 0 | 102 |
| Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | 102 | 0 | 0 | 102 |
| opshin CEK (Python / CPython) | 101 | 1 | 0 | 102 |

### Per-Script Results

| Script | plutus-core CEK (Haskell / GHC) | Scalus UPLC→JVM JIT (Scala / JVM) | Scalus CEK (Scala / JVM) | Julc CEK (Java / GraalVM) | llvm-uplc post-JIT execution (C++ / LLVM) | Amaru UPLC CEK (Rust) | Aiken UPLC CEK (Rust) | Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | Plutuz CEK (Zig) | Chrysalis CEK (C# / .NET) | Chrysalis CEK (C# / .NET AOT) | Plutigo CEK (Go) | blaze-plutus CEK (TypeScript / Bun JSC) | blaze-plutus CEK (TypeScript / Node V8) | opshin CEK (Python / CPython) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 04cb6786e24f2690d94e908b31b02213b0befe91ac58923ac57951726df25cc9-spend-1 | 2.85 us | **457 ns** | 2.32 us | 10.99 us | 6.89 us | 3.22 us | 14.33 us | 166.91 us | 168.26 us | 19.18 us | 6.33 us | 5.85 us | 2.73 us | 14.00 us | 16.80 us | 2.11 ms |
| 0fc112573cf010b19921588bbc2b86a62e66b980e891ef482fd3e310c6d4ace8-spend-0 | 2.81 us | **441 ns** | 2.34 us | 10.79 us | 6.85 us | 3.29 us | 13.89 us | 170.20 us | 158.50 us | 18.92 us | 6.24 us | 5.84 us | 2.72 us | 13.90 us | 15.70 us | 2.06 ms |
| 1fa35fdb02def65d70348c4a0a1a3b749a93c8f267dc8b531347936388028a18-spend-0 | 366.26 us | 531.31 us | 327.53 us | 713.02 us | **240.98 us** | 341.39 us | 688.98 us | 8.51 ms | 8.06 ms | 1.62 ms | 559.34 us | 579.99 us | 338.50 us | 2.00 ms | 2.37 ms | 193.92 ms |
| 1fa35fdb02def65d70348c4a0a1a3b749a93c8f267dc8b531347936388028a18-spend-2 | 4.82 us | **1.46 us** | 4.42 us | 16.81 us | 28.51 us | 5.22 us | 21.36 us | 527.50 us | 519.35 us | 8.26 us | 10.21 us | 10.24 us | 4.85 us | 29.10 us | 31.60 us | 5.11 ms |
| 1fa35fdb02def65d70348c4a0a1a3b749a93c8f267dc8b531347936388028a18-spend-3 | 4.79 us | **1.44 us** | 4.41 us | 16.10 us | 28.66 us | 5.20 us | 20.85 us | 528.84 us | 514.23 us | 8.31 us | 10.29 us | 10.74 us | 4.74 us | 29.30 us | 32.00 us | 5.20 ms |
| 206ac25b32f1ff0becac4a4ca788f833910b0fc2ad0ed3507577f89ed40a1f3d-spend-0 | 470.43 us | **294.05 us** | 461.40 us | 759.92 us | 295.59 us | 381.88 us | 883.45 us | 9.20 ms | 9.16 ms | 1.52 ms | 696.42 us | 749.57 us | 497.00 us | 2.62 ms | 2.85 ms | 216.62 ms |
| 206ac25b32f1ff0becac4a4ca788f833910b0fc2ad0ed3507577f89ed40a1f3d-spend-1 | 4.09 us | **1.11 us** | 3.37 us | 22.78 us | 34.73 us | 4.96 us | 20.95 us | 577.64 us | 566.91 us | 40.23 us | 9.07 us | 9.18 us | 4.34 us | 24.00 us | 23.90 us | 8.64 ms |
| 316b997bb14d86e3fa1af6dc4898b307f4ff182c1d511462cd3f455362836e47-spend-0 | 18.35 us | **9.49 us** | 17.09 us | 123.66 us | 57.10 us | 14.63 us | 44.37 us | 1.15 ms | 1.13 ms | 75.30 us | 25.39 us | 25.88 us | 17.14 us | 97.90 us | 104.70 us | 40.31 ms |
| 316b997bb14d86e3fa1af6dc4898b307f4ff182c1d511462cd3f455362836e47-withdraw-0 | 342.39 us | 419.27 us | 468.63 us | 691.47 us | **293.38 us** | 307.99 us | 552.51 us | 5.83 ms | 5.78 ms | 497.26 us | 452.34 us | 479.83 us | 409.39 us | 2.15 ms | 2.38 ms | 136.95 ms |
| 3598b54af22fda534e594138b0703ff7971c24c75a63190ec303a3ce497ab244-spend-0 | 2.83 us | **439 ns** | 2.42 us | 11.11 us | 8.86 us | 3.27 us | 13.93 us | 186.41 us | 186.88 us | 21.13 us | 6.21 us | 5.78 us | 2.73 us | 14.20 us | 15.60 us | 2.09 ms |
| 37a68e7227267dc3ee41b94949c45a84a5c2a8d01cb1dc646333618af9eaee63-spend-0 | 5.80 us | **2.00 us** | 5.31 us | 18.20 us | 24.52 us | 6.05 us | 23.15 us | 475.76 us | 473.19 us | 9.73 us | 11.69 us | 12.31 us | 5.75 us | 35.90 us | 39.00 us | 5.74 ms |
| 37a68e7227267dc3ee41b94949c45a84a5c2a8d01cb1dc646333618af9eaee63-spend-1 | 262.42 us | 496.88 us | 241.56 us | 531.99 us | **179.16 us** | 243.55 us | 507.25 us | 6.10 ms | 6.27 ms | 1.25 ms | 393.13 us | 413.24 us | 248.18 us | 1.43 ms | 1.63 ms | 150.81 ms |
| 3cff44e46e2d4712017a72cd2fe5272270af0f55745fec48b74442fd017df379-spend-0 | 136.12 us | **36.75 us** | 122.35 us | 245.44 us | 107.88 us | 111.31 us | 269.59 us | 4.89 ms | 4.87 ms | 466.56 us | 188.45 us | 200.22 us | 137.48 us | 698.60 us | 816.20 us | 77.50 ms |
| 3e3b0282bf031ff6fc34d7706ecba6c2dfb7676cf53d7d54f5fb9c1c5991753c-spend-1 | 263.18 us | 543.80 us | 232.88 us | 529.92 us | **182.46 us** | 239.34 us | 502.50 us | 6.79 ms | 6.12 ms | 1.23 ms | 387.85 us | 417.56 us | 252.03 us | 1.33 ms | 1.61 ms | 150.11 ms |
| 3e3b0282bf031ff6fc34d7706ecba6c2dfb7676cf53d7d54f5fb9c1c5991753c-spend-2 | 5.79 us | **1.95 us** | 5.32 us | 18.72 us | 24.43 us | 6.03 us | 23.75 us | 620.87 us | 482.35 us | 9.75 us | 11.83 us | 12.03 us | 5.76 us | 33.70 us | 38.70 us | 5.50 ms |
| 43dfbfbefaa184ed1010ecd05c2f5b96dd29bc062d08bc97f26187a1bd30738f-spend-0 | 4.52 us | **1.62 us** | 5.26 us | 22.58 us | 12.28 us | 5.13 us | 19.49 us | 346.74 us | 273.00 us | 7.71 us | 9.83 us | 9.44 us | 4.55 us | 26.40 us | 31.00 us | 5.02 ms |
| 4d0688efbb6c86bed339d4e32c6d6bac32cd12f7b58a3f05ed6c1946c6abaa7f-spend-0 | 308.71 us | **199.27 us** | 350.23 us | 750.01 us | 255.26 us | 294.40 us | 662.26 us | 16.62 ms | 12.82 ms | 641.42 us | 492.53 us | 480.90 us | 324.36 us | 1.80 ms | 2.06 ms | 183.82 ms |
| 4d0688efbb6c86bed339d4e32c6d6bac32cd12f7b58a3f05ed6c1946c6abaa7f-spend-1 | 228.38 us | **171.57 us** | 261.63 us | 654.26 us | 221.68 us | 242.54 us | 470.93 us | 14.21 ms | 11.12 ms | 583.95 us | 368.48 us | 386.27 us | 231.02 us | 1.33 ms | 1.56 ms | 167.18 ms |
| 4d0688efbb6c86bed339d4e32c6d6bac32cd12f7b58a3f05ed6c1946c6abaa7f-spend-3 | 154.44 us | **65.47 us** | 172.48 us | 379.61 us | 153.05 us | 149.91 us | 301.22 us | 9.21 ms | 7.09 ms | 397.13 us | 237.18 us | 244.06 us | 152.97 us | 906.60 us | 1.03 ms | 88.09 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-0 | 15.40 us | **3.40 us** | 13.49 us | 61.62 us | 54.27 us | 14.09 us | 42.73 us | 1.47 ms | 1.37 ms | 43.16 us | 25.60 us | 26.92 us | 13.97 us | 89.40 us | 101.70 us | 24.94 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-1 | 14.97 us | **3.50 us** | 13.57 us | 61.40 us | 54.74 us | 13.54 us | 42.95 us | 1.47 ms | 1.43 ms | 43.11 us | 25.28 us | 26.86 us | 13.96 us | 90.50 us | 110.00 us | 25.33 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-2 | 15.02 us | **3.51 us** | 13.69 us | 61.41 us | 54.11 us | 13.82 us | 42.88 us | 1.43 ms | 1.38 ms | 43.11 us | 26.23 us | 26.75 us | 13.99 us | 90.10 us | 113.40 us | 25.51 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-4 | 4.75 us | **1.18 us** | 4.45 us | 31.72 us | 44.88 us | 5.18 us | 19.88 us | 943.50 us | 938.14 us | 25.94 us | 9.97 us | 10.19 us | 5.30 us | 28.20 us | 33.80 us | 14.43 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-withdraw-0 | 863.93 us | **555.22 us** | 761.19 us | 1.60 ms | 568.69 us | 805.16 us | 1.50 ms | 34.08 ms | 33.45 ms | 3.42 ms | 1.31 ms | 1.38 ms | 935.73 us | 4.82 ms | 5.58 ms | 394.51 ms |
| 5580e04420083bd288188d7eef5c40398d334a4fba8b066a7f1b91e89c57e478-spend-0 | 281.07 us | 447.25 us | 262.65 us | 650.17 us | **235.58 us** | 289.96 us | 506.53 us | 11.48 ms | 10.94 ms | 755.66 us | 419.99 us | 432.27 us | 283.79 us | 1.48 ms | 1.77 ms | 160.67 ms |
| 5580e04420083bd288188d7eef5c40398d334a4fba8b066a7f1b91e89c57e478-spend-1 | 5.61 us | **1.45 us** | 5.12 us | 34.19 us | 23.41 us | 6.12 us | 22.12 us | 597.86 us | 593.48 us | 10.19 us | 11.53 us | 11.43 us | 5.53 us | 34.50 us | 38.30 us | 13.03 ms |
| 5580e04420083bd288188d7eef5c40398d334a4fba8b066a7f1b91e89c57e478-withdraw-0 | 7.83 us | **2.34 us** | 7.23 us | 19.57 us | 23.52 us | 7.62 us | 25.13 us | 897.81 us | 928.90 us | 12.87 us | 14.14 us | 14.68 us | 8.50 us | 46.80 us | 51.70 us | 6.50 ms |
| 56c90a79fb6c5d5fcdfa7306c93f458ce90b97a8d4109b271a0c2d21e987b345-spend-1 | 93.07 us | **33.41 us** | 82.88 us | 173.32 us | 76.30 us | 77.71 us | 183.30 us | 5.17 ms | 5.66 ms | 218.72 us | 129.98 us | 137.15 us | 90.41 us | 500.90 us | 562.00 us | 51.95 ms |
| 56c90a79fb6c5d5fcdfa7306c93f458ce90b97a8d4109b271a0c2d21e987b345-spend-3 | 36.91 us | **12.24 us** | 30.48 us | 70.32 us | 41.80 us | 31.22 us | 80.52 us | 2.18 ms | 2.16 ms | 71.46 us | 53.33 us | 55.43 us | 34.71 us | 201.40 us | 225.00 us | 23.36 ms |
| 5c86af86bef9773d582ed641789add4c32df3dbd442a2d7a523239006e721928-spend-0 | 4.72 us | **1.17 us** | 4.48 us | 32.26 us | 25.46 us | 5.00 us | 20.21 us | 645.42 us | 623.56 us | 26.01 us | 9.72 us | 10.52 us | 5.28 us | 28.60 us | 31.00 us | 13.86 ms |
| 5c86af86bef9773d582ed641789add4c32df3dbd442a2d7a523239006e721928-spend-2 | 14.92 us | **3.62 us** | 13.48 us | 61.59 us | 32.23 us | 13.73 us | 42.91 us | 1.11 ms | 1.08 ms | 43.13 us | 25.96 us | 26.76 us | 13.97 us | 90.70 us | 102.30 us | 24.73 ms |
| 5c86af86bef9773d582ed641789add4c32df3dbd442a2d7a523239006e721928-withdraw-0 | 385.61 us | 365.36 us | 330.08 us | 740.81 us | **257.82 us** | 348.69 us | 656.42 us | 14.28 ms | 13.70 ms | 1.31 ms | 554.06 us | 575.47 us | 379.06 us | 2.00 ms | 2.28 ms | 205.27 ms |
| 5cf5f0fb43ef1f8664b037e06b8265b51b6857ab2e8c626fc2fa10a4157f9cdb-spend-0 | 15.10 us | **3.51 us** | 13.53 us | 60.27 us | 32.32 us | 14.07 us | 45.39 us | 1.21 ms | 1.14 ms | 43.01 us | 28.01 us | 26.94 us | 14.02 us | 91.60 us | 101.80 us | 25.13 ms |
| 5cf5f0fb43ef1f8664b037e06b8265b51b6857ab2e8c626fc2fa10a4157f9cdb-spend-1 | 4.78 us | **1.24 us** | 4.43 us | 32.31 us | 25.97 us | 5.10 us | 19.45 us | 659.67 us | 671.94 us | 25.77 us | 10.12 us | 10.26 us | 5.37 us | 29.70 us | 31.20 us | 13.52 ms |
| 5cf5f0fb43ef1f8664b037e06b8265b51b6857ab2e8c626fc2fa10a4157f9cdb-withdraw-0 | 380.30 us | 345.61 us | 337.16 us | 759.93 us | **265.57 us** | 362.96 us | 688.32 us | 14.50 ms | 13.86 ms | 1.39 ms | 562.13 us | 595.08 us | 392.31 us | 2.03 ms | 2.35 ms | 210.06 ms |
| 5e1d902963b3cef77bd9bff968f8f93229853319bc7e606302094a80ac4e8bbc-spend-1 | 2.86 us | **438 ns** | 2.32 us | 11.17 us | 6.97 us | 3.23 us | 13.97 us | 238.96 us | 250.58 us | 21.18 us | 6.22 us | 5.91 us | 2.72 us | 13.30 us | 15.50 us | 2.08 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-0 | 15.03 us | **3.50 us** | 13.45 us | 62.13 us | 54.49 us | 13.56 us | 43.59 us | 1.43 ms | 1.42 ms | 43.37 us | 26.22 us | 26.66 us | 13.95 us | 87.60 us | 102.00 us | 25.27 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-2 | 4.75 us | **1.17 us** | 4.46 us | 32.08 us | 38.90 us | 5.06 us | 19.86 us | 938.95 us | 965.51 us | 26.00 us | 9.98 us | 10.36 us | 5.35 us | 27.30 us | 31.10 us | 14.64 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-3 | 14.97 us | **3.55 us** | 13.53 us | 60.47 us | 51.69 us | 13.97 us | 42.56 us | 1.41 ms | 1.41 ms | 43.31 us | 25.39 us | 27.18 us | 13.96 us | 87.90 us | 102.10 us | 24.80 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-4 | 15.02 us | **3.46 us** | 13.63 us | 62.22 us | 51.93 us | 13.45 us | 42.60 us | 1.47 ms | 1.47 ms | 43.36 us | 27.12 us | 26.78 us | 13.93 us | 87.60 us | 101.60 us | 25.28 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-withdraw-0 | 851.46 us | **459.12 us** | 769.65 us | 1.58 ms | 562.53 us | 785.49 us | 1.48 ms | 32.57 ms | 33.18 ms | 3.34 ms | 1.29 ms | 1.37 ms | 901.90 us | 4.63 ms | 5.38 ms | 388.72 ms |
| 81af9388c7fb7f1a557c802069ab2f8cae1b441dc46e3755d98e10c825a672f4-spend-0 | 18.55 us | **8.51 us** | 16.97 us | 121.02 us | 32.98 us | 14.70 us | 44.19 us | 1.06 ms | 1.05 ms | 75.10 us | 25.71 us | 26.22 us | 16.87 us | 93.10 us | 103.50 us | 41.37 ms |
| 81af9388c7fb7f1a557c802069ab2f8cae1b441dc46e3755d98e10c825a672f4-withdraw-0 | 342.61 us | 402.08 us | 462.70 us | 698.37 us | **277.74 us** | 310.54 us | 579.57 us | 7.14 ms | 7.04 ms | 499.90 us | 450.43 us | 511.21 us | 410.96 us | 2.13 ms | 2.37 ms | 128.59 ms |
| 8524a1608a92eeb70d670b153789a0344de435bf46ffa21720cae67355d70c08-spend-1 | 14.95 us | **3.38 us** | 13.68 us | 61.17 us | 32.06 us | 13.97 us | 44.55 us | 1.09 ms | 1.12 ms | 43.69 us | 25.49 us | 26.77 us | 13.94 us | 90.70 us | 101.90 us | 24.89 ms |
| 8524a1608a92eeb70d670b153789a0344de435bf46ffa21720cae67355d70c08-spend-2 | 4.74 us | **1.12 us** | 4.42 us | 31.93 us | 24.66 us | 5.08 us | 19.74 us | 606.34 us | 635.99 us | 27.54 us | 9.82 us | 10.36 us | 5.44 us | 28.40 us | 30.80 us | 13.86 ms |
| 8524a1608a92eeb70d670b153789a0344de435bf46ffa21720cae67355d70c08-withdraw-0 | 369.05 us | 347.33 us | 326.17 us | 745.76 us | **259.97 us** | 343.70 us | 657.76 us | 13.92 ms | 14.40 ms | 1.32 ms | 562.79 us | 575.05 us | 380.84 us | 1.98 ms | 2.27 ms | 203.39 ms |
| 8864ea90e54f74150e7f58d4680e9b9a0959ace4d7048a942cd7a2adfb0a3e3d-spend-0 | 6.55 us | **2.48 us** | 7.58 us | 25.39 us | 18.01 us | 6.85 us | 23.91 us | 636.71 us | 631.39 us | 28.67 us | 12.93 us | 12.79 us | 7.84 us | 41.30 us | 45.40 us | 6.47 ms |
| 8864ea90e54f74150e7f58d4680e9b9a0959ace4d7048a942cd7a2adfb0a3e3d-withdraw-0 | 83.76 us | **36.66 us** | 91.09 us | 199.00 us | 66.89 us | 73.72 us | 180.39 us | 3.52 ms | 3.73 ms | 242.22 us | 120.54 us | 125.58 us | 84.81 us | 460.30 us | 519.90 us | 48.13 ms |
| 89553182a5487bd6705877584384095e764058416d9561ebd6ae9b7701ed9b01-spend-0 | 4.71 us | **1.19 us** | 4.36 us | 32.17 us | 24.77 us | 5.22 us | 19.52 us | 620.65 us | 645.99 us | 26.06 us | 10.01 us | 10.20 us | 5.31 us | 28.70 us | 31.00 us | 13.97 ms |
| 89553182a5487bd6705877584384095e764058416d9561ebd6ae9b7701ed9b01-spend-1 | 14.87 us | **3.42 us** | 13.67 us | 61.13 us | 32.17 us | 13.62 us | 43.07 us | 1.13 ms | 1.09 ms | 43.21 us | 27.16 us | 26.76 us | 13.97 us | 92.60 us | 101.70 us | 25.54 ms |
| 89553182a5487bd6705877584384095e764058416d9561ebd6ae9b7701ed9b01-withdraw-0 | 372.86 us | 356.34 us | 329.06 us | 744.54 us | **259.24 us** | 345.77 us | 655.57 us | 13.97 ms | 14.46 ms | 1.32 ms | 536.13 us | 572.47 us | 383.48 us | 2.02 ms | 2.31 ms | 203.75 ms |
| 8d8b269e8998bbc54b0a770089ee9f36bf5a48eff7c1cdc7c92872b928c0d7c8-spend-1 | 299.11 us | 411.38 us | 277.86 us | 671.55 us | **245.39 us** | 303.40 us | 533.06 us | 11.77 ms | 12.27 ms | 809.09 us | 442.48 us | 464.93 us | 301.90 us | 1.59 ms | 1.87 ms | 173.15 ms |
| 8d8b269e8998bbc54b0a770089ee9f36bf5a48eff7c1cdc7c92872b928c0d7c8-spend-2 | 5.58 us | **1.48 us** | 5.14 us | 33.55 us | 24.52 us | 6.02 us | 22.18 us | 633.13 us | 640.13 us | 10.22 us | 11.45 us | 11.50 us | 5.57 us | 34.90 us | 38.30 us | 13.19 ms |
| 8d8b269e8998bbc54b0a770089ee9f36bf5a48eff7c1cdc7c92872b928c0d7c8-withdraw-0 | 8.44 us | **2.74 us** | 8.15 us | 20.55 us | 25.25 us | 8.31 us | 27.09 us | 1.06 ms | 1.03 ms | 14.12 us | 15.87 us | 16.46 us | 9.51 us | 53.00 us | 58.60 us | 7.06 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-0 | 15.09 us | **3.48 us** | 13.59 us | 61.16 us | 49.17 us | 13.59 us | 43.53 us | 1.47 ms | 1.36 ms | 42.93 us | 25.69 us | 26.75 us | 14.16 us | 91.90 us | 102.70 us | 24.67 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-1 | 15.06 us | **3.49 us** | 13.48 us | 61.93 us | 49.14 us | 13.68 us | 42.83 us | 1.43 ms | 1.41 ms | 42.95 us | 25.80 us | 26.52 us | 13.92 us | 92.60 us | 101.40 us | 25.40 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-2 | 4.75 us | **1.12 us** | 4.44 us | 32.13 us | 38.36 us | 5.02 us | 19.76 us | 977.05 us | 968.96 us | 26.00 us | 10.02 us | 10.24 us | 5.33 us | 29.00 us | 33.50 us | 14.60 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-3 | 15.05 us | **3.59 us** | 13.59 us | 61.61 us | 49.13 us | 13.65 us | 42.75 us | 1.45 ms | 1.41 ms | 42.91 us | 26.07 us | 26.74 us | 14.08 us | 94.30 us | 103.80 us | 24.68 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-withdraw-0 | 845.61 us | **521.01 us** | 748.63 us | 1.57 ms | 561.52 us | 783.09 us | 1.48 ms | 33.25 ms | 32.46 ms | 3.32 ms | 1.26 ms | 1.34 ms | 894.36 us | 4.81 ms | 5.76 ms | 393.94 ms |
| 9821e1defa09d0e9407e4ce6622ead240125df3df75fba63539c55afd841d6f8-spend-1 | 2.83 us | **448 ns** | 2.29 us | 10.74 us | 7.09 us | 3.30 us | 13.99 us | 234.44 us | 261.97 us | 21.04 us | 6.25 us | 5.83 us | 2.73 us | 13.80 us | 15.60 us | 2.03 ms |
| 9b456b77cfc279bd3d80822b553952720e452fddc05c47cac387f1d4f6da6700-spend-1 | 2.83 us | **429 ns** | 2.30 us | 10.97 us | 7.01 us | 3.27 us | 14.36 us | 238.70 us | 244.50 us | 21.08 us | 6.26 us | 5.80 us | 2.72 us | 13.30 us | 15.50 us | 2.09 ms |
| 9d61863e3a770cc83ec05bccd87b25c28eba22f423a0a63acbeea17fa23e5499-spend-0 | 18.43 us | **8.43 us** | 17.27 us | 123.75 us | 34.11 us | 14.61 us | 44.83 us | 1.12 ms | 1.02 ms | 75.50 us | 25.80 us | 25.98 us | 17.07 us | 90.10 us | 102.70 us | 40.15 ms |
| 9d61863e3a770cc83ec05bccd87b25c28eba22f423a0a63acbeea17fa23e5499-withdraw-0 | 302.69 us | 327.75 us | 377.01 us | 613.04 us | **239.23 us** | 256.62 us | 534.35 us | 6.96 ms | 6.95 ms | 422.62 us | 390.09 us | 409.69 us | 353.14 us | 1.68 ms | 1.97 ms | 121.32 ms |
| a640b437d8b74eb832e1eb42b537419ef29ae4a7f027781817810ab3891217cf-spend-0 | 15.10 us | **3.47 us** | 13.72 us | 61.10 us | 32.39 us | 13.60 us | 42.87 us | 1.16 ms | 1.03 ms | 45.58 us | 25.67 us | 26.88 us | 13.97 us | 85.60 us | 101.00 us | 24.40 ms |
| a640b437d8b74eb832e1eb42b537419ef29ae4a7f027781817810ab3891217cf-spend-2 | 4.75 us | **1.23 us** | 4.51 us | 32.14 us | 25.24 us | 5.26 us | 19.70 us | 662.75 us | 631.05 us | 26.11 us | 9.72 us | 10.19 us | 5.36 us | 26.30 us | 30.90 us | 13.95 ms |
| a640b437d8b74eb832e1eb42b537419ef29ae4a7f027781817810ab3891217cf-withdraw-0 | 368.95 us | 401.93 us | 330.66 us | 733.29 us | **261.11 us** | 351.38 us | 660.60 us | 14.18 ms | 14.06 ms | 1.31 ms | 547.13 us | 573.57 us | 383.82 us | 1.88 ms | 2.30 ms | 201.95 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-spend-0 | 4.76 us | **1.19 us** | 4.51 us | 31.86 us | 29.63 us | 5.04 us | 20.28 us | 750.00 us | 741.72 us | 25.93 us | 9.93 us | 10.18 us | 5.31 us | 27.40 us | 31.10 us | 14.14 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-spend-1 | 14.96 us | **3.34 us** | 13.36 us | 61.76 us | 36.97 us | 13.54 us | 43.37 us | 1.23 ms | 1.21 ms | 42.98 us | 25.77 us | 26.87 us | 14.01 us | 89.40 us | 101.70 us | 24.34 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-spend-3 | 4.76 us | **1.23 us** | 4.59 us | 33.06 us | 29.60 us | 5.08 us | 19.91 us | 751.36 us | 743.14 us | 25.68 us | 9.87 us | 10.16 us | 5.28 us | 27.60 us | 30.80 us | 15.01 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-withdraw-0 | 471.33 us | 363.88 us | 417.82 us | 935.74 us | **330.61 us** | 450.11 us | 826.39 us | 18.25 ms | 18.56 ms | 1.62 ms | 700.27 us | 736.14 us | 474.18 us | 2.49 ms | 2.96 ms | 239.69 ms |
| b045c8789a4d7d250c7971e12d4bd0a7e423015e18489e91b1d42967c0c1aea6-spend-0 | 150.51 us | **35.38 us** | 139.12 us | 246.21 us | 73.75 us | 89.25 us | 305.30 us | 4.11 ms | 4.10 ms | 186.76 us | 191.95 us | 203.89 us | 112.80 us | 746.60 us | 823.20 us | FAIL |
| beaa9d1683d7bdde24a920f2561b0b9dbe90b652c18b3e59154cfd222c5f696f-spend-1 | 48.18 us | **16.26 us** | 40.61 us | 86.72 us | 50.30 us | 41.06 us | 104.93 us | 2.72 ms | 2.72 ms | 89.32 us | 71.03 us | 74.72 us | 46.63 us | 268.90 us | 304.30 us | 28.51 ms |
| beaa9d1683d7bdde24a920f2561b0b9dbe90b652c18b3e59154cfd222c5f696f-spend-3 | 93.31 us | **32.16 us** | 86.55 us | 179.15 us | 78.82 us | 77.69 us | 184.50 us | 5.87 ms | 5.73 ms | 256.47 us | 133.13 us | 140.87 us | 94.58 us | 507.30 us | 571.70 us | 54.16 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-mint-0 | 23.61 us | **11.85 us** | 25.10 us | 119.50 us | 43.94 us | 21.94 us | 61.79 us | 1.69 ms | 1.64 ms | 37.18 us | 38.20 us | 37.88 us | 23.65 us | 135.50 us | 149.90 us | 39.37 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-mint-1 | 83.50 us | **42.04 us** | 96.36 us | 237.24 us | 95.81 us | 85.42 us | 185.09 us | 6.00 ms | 6.05 ms | 174.45 us | 135.67 us | 138.94 us | 81.58 us | 518.00 us | 580.90 us | 59.75 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-spend-0 | 541.81 us | 1.58 ms | 589.58 us | 1.31 ms | **410.62 us** | 538.38 us | 1.02 ms | 30.39 ms | 28.58 ms | 1.13 ms | 836.78 us | 850.83 us | 560.62 us | 2.96 ms | 3.38 ms | 282.13 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-spend-2 | 457.45 us | 1.00 ms | 515.58 us | 1.14 ms | **364.10 us** | 453.83 us | 906.26 us | 26.04 ms | 27.18 ms | 1.02 ms | 720.16 us | 713.25 us | 447.49 us | 2.58 ms | 2.92 ms | 254.68 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-spend-3 | 108.15 us | **53.14 us** | 124.06 us | 283.85 us | 116.24 us | 106.25 us | 229.24 us | 8.97 ms | 8.76 ms | 296.00 us | 172.05 us | 172.75 us | 109.78 us | 651.20 us | 735.10 us | 72.59 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-0 | 4.79 us | **1.16 us** | 4.46 us | 32.58 us | 34.62 us | 5.13 us | 19.69 us | 870.29 us | 799.71 us | 26.29 us | 10.00 us | 10.26 us | 5.31 us | 28.70 us | 30.80 us | 14.09 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-1 | 4.77 us | **1.17 us** | 4.42 us | 32.21 us | 34.95 us | 4.99 us | 19.30 us | 834.09 us | 852.37 us | 26.17 us | 9.76 us | 10.23 us | 5.28 us | 27.70 us | 31.00 us | 14.09 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-2 | 15.06 us | **3.44 us** | 13.74 us | 62.10 us | 42.94 us | 13.71 us | 43.53 us | 1.30 ms | 1.33 ms | 45.69 us | 27.17 us | 26.70 us | 13.97 us | 91.00 us | 101.20 us | 24.72 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-4 | 4.80 us | **1.14 us** | 4.53 us | 31.75 us | 34.44 us | 5.04 us | 19.57 us | 829.07 us | 858.80 us | 26.51 us | 9.81 us | 10.12 us | 5.31 us | 28.10 us | 30.80 us | 14.12 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-withdraw-0 | 562.13 us | **367.75 us** | 495.32 us | 1.10 ms | 380.76 us | 553.35 us | 964.07 us | 22.53 ms | 21.91 ms | 1.93 ms | 831.92 us | 889.97 us | 560.62 us | 3.00 ms | 3.52 ms | 271.69 ms |
| c6aa9ec93c2e4fe6396240b1fae8ed4a1e5960403af40ae1d52d0753beced05c-spend-2 | 72.48 us | **17.99 us** | 56.23 us | 120.25 us | 47.32 us | 54.72 us | 164.45 us | 3.11 ms | 2.91 ms | 100.41 us | 106.32 us | 113.98 us | 54.07 us | 351.10 us | 395.40 us | 48.71 ms |
| c6aa9ec93c2e4fe6396240b1fae8ed4a1e5960403af40ae1d52d0753beced05c-spend-3 | 812.52 us | 1.73 ms | 707.16 us | 1.42 ms | **434.38 us** | 802.54 us | 1.78 ms | 17.84 ms | 18.13 ms | 1.37 ms | 1.47 ms | 1.57 ms | 701.13 us | 4.26 ms | 4.74 ms | 476.20 ms |
| d07abba71f61a3da474a8559df90d5403498c99d3bad640e4e413e97adbf5f45-spend-2 | 22.56 us | **10.86 us** | 21.01 us | 128.75 us | 38.73 us | 16.76 us | 50.77 us | 1.12 ms | 1.10 ms | 96.97 us | 29.50 us | 30.39 us | 20.86 us | 109.40 us | 122.60 us | 42.21 ms |
| d07abba71f61a3da474a8559df90d5403498c99d3bad640e4e413e97adbf5f45-withdraw-0 | 19.72 us | **8.27 us** | 17.67 us | 57.08 us | 28.47 us | 14.43 us | 46.69 us | 1.06 ms | 1.04 ms | 113.47 us | 26.39 us | 29.19 us | 21.48 us | 94.80 us | 108.00 us | 14.99 ms |
| d07abba71f61a3da474a8559df90d5403498c99d3bad640e4e413e97adbf5f45-withdraw-1 | 325.35 us | 386.58 us | 420.11 us | 662.14 us | **266.37 us** | 286.51 us | 564.77 us | 7.16 ms | 7.14 ms | 473.66 us | 427.77 us | 450.94 us | 388.90 us | 1.94 ms | 2.18 ms | 124.38 ms |
| dfcf1fe2a0bca423b0e7260a24922c0437785c894ecb27fef5587c2d4d5f1227-spend-0 | 14.96 us | **3.58 us** | 13.55 us | 61.96 us | 34.73 us | 13.65 us | 42.71 us | 1.11 ms | 1.13 ms | 43.29 us | 25.67 us | 27.13 us | 14.03 us | 91.20 us | 101.70 us | 24.35 ms |
| dfcf1fe2a0bca423b0e7260a24922c0437785c894ecb27fef5587c2d4d5f1227-spend-1 | 4.73 us | **1.19 us** | 4.39 us | 33.22 us | 27.28 us | 5.20 us | 19.91 us | 651.84 us | 635.95 us | 26.29 us | 9.93 us | 10.09 us | 5.41 us | 28.10 us | 30.90 us | 14.87 ms |
| dfcf1fe2a0bca423b0e7260a24922c0437785c894ecb27fef5587c2d4d5f1227-withdraw-0 | 368.63 us | 354.48 us | 330.12 us | 748.45 us | **260.05 us** | 348.54 us | 658.20 us | 14.42 ms | 14.59 ms | 1.33 ms | 538.13 us | 580.20 us | 387.90 us | 1.99 ms | 2.34 ms | 199.43 ms |
| e03d515e7ff1e5754c4545babdecf3ef754e1b787db0f03cfede7e3dc2d6b826-spend-0 | 4.71 us | **1.21 us** | 4.42 us | 32.13 us | 26.65 us | 5.04 us | 19.48 us | 665.32 us | 641.88 us | 25.98 us | 9.78 us | 10.12 us | 5.33 us | 28.50 us | 30.80 us | 13.47 ms |
| e03d515e7ff1e5754c4545babdecf3ef754e1b787db0f03cfede7e3dc2d6b826-spend-2 | 14.92 us | **3.58 us** | 13.70 us | 61.66 us | 34.73 us | 14.06 us | 43.80 us | 1.12 ms | 1.10 ms | 43.28 us | 26.64 us | 26.62 us | 13.97 us | 91.30 us | 101.60 us | 24.74 ms |
| e03d515e7ff1e5754c4545babdecf3ef754e1b787db0f03cfede7e3dc2d6b826-withdraw-0 | 373.99 us | 337.64 us | 327.89 us | 753.85 us | **256.99 us** | 348.40 us | 657.54 us | 14.23 ms | 13.86 ms | 1.31 ms | 544.09 us | 571.93 us | 384.36 us | 1.99 ms | 2.29 ms | 200.78 ms |
| e2fbfa2be7dc3f978d4131f60a99085b888b8b7a2123d41400dc4697d6a84df7-spend-0 | 5.84 us | **1.89 us** | 5.29 us | 18.18 us | 23.77 us | 6.04 us | 23.74 us | 630.65 us | 620.62 us | 9.83 us | 11.49 us | 12.01 us | 5.74 us | 35.50 us | 38.40 us | 5.60 ms |
| e2fbfa2be7dc3f978d4131f60a99085b888b8b7a2123d41400dc4697d6a84df7-spend-1 | 260.16 us | 474.42 us | 238.67 us | 534.85 us | **179.35 us** | 257.00 us | 503.94 us | 7.88 ms | 8.36 ms | 1.22 ms | 390.97 us | 410.60 us | 253.66 us | 1.39 ms | 1.61 ms | 154.08 ms |
| f401f24221c086d2b5cac02a40dc568b40cdec2acc38326c0204db4958c1e57e-spend-0 | 5.54 us | **1.46 us** | 5.12 us | 33.79 us | 25.97 us | 6.04 us | 21.45 us | 629.21 us | 637.15 us | 11.47 us | 11.43 us | 11.45 us | 5.57 us | 34.70 us | 38.20 us | 13.57 ms |
| f401f24221c086d2b5cac02a40dc568b40cdec2acc38326c0204db4958c1e57e-spend-2 | 298.26 us | 398.21 us | 278.75 us | 672.54 us | **239.99 us** | 308.49 us | 535.30 us | 12.16 ms | 12.02 ms | 832.43 us | 436.82 us | 456.60 us | 303.14 us | 1.58 ms | 1.86 ms | 164.28 ms |
| f401f24221c086d2b5cac02a40dc568b40cdec2acc38326c0204db4958c1e57e-withdraw-0 | 8.55 us | **2.50 us** | 8.09 us | 20.76 us | 26.12 us | 8.12 us | 26.41 us | 1.06 ms | 1.06 ms | 14.26 us | 15.93 us | 16.48 us | 9.56 us | 52.00 us | 58.10 us | 6.98 ms |
| f72cc6d135256d2dcb98b13d5ea222ca234bdae2b3540e446e1331cc50660edd-spend-1 | 15.05 us | **3.52 us** | 13.72 us | 61.23 us | 34.33 us | 13.70 us | 42.63 us | 1.14 ms | 1.08 ms | 43.16 us | 25.74 us | 26.52 us | 13.96 us | 95.10 us | 101.40 us | 24.31 ms |
| f72cc6d135256d2dcb98b13d5ea222ca234bdae2b3540e446e1331cc50660edd-spend-2 | 4.78 us | **1.23 us** | 4.45 us | 32.32 us | 26.99 us | 5.17 us | 20.14 us | 611.62 us | 637.61 us | 25.62 us | 10.07 us | 10.24 us | 5.32 us | 28.60 us | 30.80 us | 13.77 ms |
| f72cc6d135256d2dcb98b13d5ea222ca234bdae2b3540e446e1331cc50660edd-withdraw-0 | 371.48 us | 365.68 us | 329.24 us | 748.45 us | **264.99 us** | 353.02 us | 658.87 us | 13.81 ms | 13.55 ms | 1.31 ms | 542.50 us | 566.96 us | 383.00 us | 2.00 ms | 2.29 ms | 201.09 ms |

---
*Generated by [cardano-plutus-vm-benchmark](https://github.com/blinklabs-io/cardano-plutus-vm-benchmark)*