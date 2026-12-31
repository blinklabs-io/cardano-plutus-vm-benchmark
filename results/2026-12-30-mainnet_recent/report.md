# Cardano Plutus VM Benchmark Results

**Date:** 2026-12-31

**Corpus:** Mainnet validators (`mainnet_recent`): every script of 40 of 522 transactions (102 of 1360 programs), selected with seed 1. The per-script tables list every program measured.

## Environment
```
date: 2026-12-31T00:41:41+00:00
kernel: 6.8.0-155-generic
cpu: Intel(R) Core(TM) i7-6700 CPU @ 3.40GHz (x86_64)
cores: 8
memory: 15Gi
corpus: mainnet_recent (102 of 1360 programs from 40 of 522 transactions, sample 40, seed 1; list in corpus.txt)
```

## VM Versions

| VM | Source revision | Toolchain |
|---|---|---|
| plutus-core CEK (Haskell / GHC) | master@f239a9a ([f239a9a](https://github.com/IntersectMBO/plutus/commit/f239a9af8d18b67761e6092cad76672dc741652e)) | GHC 9.6.4 |
| Scalus UPLC→JVM JIT (Scala / JVM) | master@8d91dd8 ([8d91dd8](https://github.com/scalus3/scalus/commit/8d91dd8afe1b2ab1ee875068f1edc7db74baf645)) | JDK 25 / Scala 3 |
| Scalus CEK (Scala / JVM) | master@8d91dd8 ([8d91dd8](https://github.com/scalus3/scalus/commit/8d91dd8afe1b2ab1ee875068f1edc7db74baf645)) | JDK 25 / Scala 3 |
| Julc CEK (Java / GraalVM) | v0.1.0-pre24 ([f8b2a1f](https://github.com/bloxbean/julc/commit/f8b2a1fdd043d27737d125f2bb9fd0ef66d25600)) | GraalVM 25.0.2-graal |
| Bean CEK (Java / JVM) | master@5a094f0 ([5a094f0](https://github.com/zw3rk/bean/commit/5a094f007bc6630767e2acb0b5cb3f477d735b54)) | JDK 25 |
| Nash UPLC VM (Blood / native) | main@bbea793 ([bbea793](https://github.com/orbistry/nash/commit/bbea7936d4a3fb516f7a0c640d4d442c4b288530)) | Blood 0.0.24 |
| llvm-uplc post-JIT execution (C++ / LLVM) | master@6bcef67 ([6bcef67](https://github.com/SeungheonOh/llvm-uplc/commit/6bcef67ce1995d232327f13d9080fe2f0261a55c)) | LLVM 22.1.0 |
| Amaru UPLC CEK (Rust) | [0.6.0](https://crates.io/crates/amaru-uplc/0.6.0) | rustc nightly-2026-09-04 |
| Aiken UPLC CEK (Rust) | main@6489ed0 ([6489ed0](https://github.com/aiken-lang/aiken/commit/6489ed009eb9ac0fae6efade327812c5aa74f507)) | rustc 1.101 |
| Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | [3.1.0](https://www.npmjs.com/package/@harmoniclabs/plutus-machine/v/3.1.0) | Bun 1.5.0 |
| Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | [3.1.0](https://www.npmjs.com/package/@harmoniclabs/plutus-machine/v/3.1.0) | Bun 1.5.0 compiled with bytecode |
| Plutuz CEK (Zig) | main@33b812d ([33b812d](https://github.com/utxo-company/plutuz/commit/33b812dbcf88f6851286e54cb93a4a443353f94c)) | Zig 0.15.2 |
| Chrysalis CEK (C# / .NET) | main@f6df489 ([f6df489](https://github.com/SAIB-Inc/Chrysalis/commit/f6df4899663eef1655398fb80be6ee174e9af936)) | .NET SDK 10.0 |
| Chrysalis CEK (C# / .NET AOT) | main@f6df489 ([f6df489](https://github.com/SAIB-Inc/Chrysalis/commit/f6df4899663eef1655398fb80be6ee174e9af936)) | .NET SDK 10.0 |
| Plutigo CEK (Go) | v0.13.6 ([391dc48](https://github.com/blinklabs-io/plutigo/commit/391dc48653fb2aeac41394fac8921140058626cd)) | Go 1.27.5 |
| blaze-plutus CEK (TypeScript / Bun JSC) | main@127231b ([127231b](https://github.com/butaneprotocol/blaze-cardano/commit/127231bd78256f2a58f9f3d33fa86b6b027efe00)) | Bun 1.5.0 |
| blaze-plutus CEK (TypeScript / Node V8) | main@127231b ([127231b](https://github.com/butaneprotocol/blaze-cardano/commit/127231bd78256f2a58f9f3d33fa86b6b027efe00)) | Node.js 24 |
| opshin CEK (Python / CPython) | 1.5.1 ([74d07d2](https://github.com/OpShin/uplc/commit/74d07d2d616182cd72bec1bf936eb72fb3f44a50)) | Python 3.14 |

*Measurement caveats: llvm-uplc and Scalus JIT report execution after JIT compilation; llvm-uplc's per-script compilation time is retained only in the raw JSON. Scalus JIT, Scalus CEK, Julc and Chrysalis use three measurement samples, and their raw framework output should be consulted for uncertainty.*

## Full tier: decode and evaluate

Each iteration decodes the whole .flat file, including its Data arguments, and evaluates it.

### Per transaction (geometric mean of 40 transaction totals)

*Each VM's time for a transaction is the sum of its times for every script the transaction runs. A VM that fails any script fails the transaction, which is assigned the slowest competitor's total.*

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

### Summary (geometric mean across all scripts)

*Note: VMs that fail or skip a script are assigned the slowest competitor's time for that script.*

| VM | Language | Geo Mean | vs Fastest |
|---|---|---|---|
| **Bean CEK (Java / JVM)** | Java / JVM | 142.17 us | 1.00x |
| **Plutigo CEK (Go)** | Go | 142.47 us | 1.00x |
| **Amaru UPLC CEK (Rust)** | Rust | 146.09 us | 1.03x |
| **Nash UPLC VM (Blood / native)** | Blood / native | 146.59 us | 1.03x |
| **Scalus CEK (Scala / JVM)** | Scala / JVM | 175.24 us | 1.23x |
| **Chrysalis CEK (C# / .NET)** | C# / .NET | 219.41 us | 1.54x |
| **Chrysalis CEK (C# / .NET AOT)** | C# / .NET AOT | 223.72 us | 1.57x |
| **Plutuz CEK (Zig)** | Zig | 302.53 us | 2.13x |
| **plutus-core CEK (Haskell / GHC)** | Haskell / GHC | 416.38 us | 2.93x |
| **blaze-plutus CEK (TypeScript / Node V8)** | TypeScript / Node V8 | 623.58 us | 4.39x |
| **blaze-plutus CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 790.68 us | 5.56x |
| **Aiken UPLC CEK (Rust)** | Rust | 2.00 ms | 14.06x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 3.89 ms | 27.33x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT)** | TypeScript / Bun AOT | 3.93 ms | 27.63x |
| **opshin CEK (Python / CPython)** | Python / CPython | 54.96 ms | 386.61x |

#### Script Coverage

| VM | Passed | Failed | Missing | Total |
|---|---|---|---|---|
| Bean CEK (Java / JVM) | 102 | 0 | 0 | 102 |
| Plutigo CEK (Go) | 102 | 0 | 0 | 102 |
| Amaru UPLC CEK (Rust) | 102 | 0 | 0 | 102 |
| Nash UPLC VM (Blood / native) | 102 | 0 | 0 | 102 |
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

| Script | plutus-core CEK (Haskell / GHC) | Scalus CEK (Scala / JVM) | Bean CEK (Java / JVM) | Nash UPLC VM (Blood / native) | Amaru UPLC CEK (Rust) | Aiken UPLC CEK (Rust) | Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | Plutuz CEK (Zig) | Chrysalis CEK (C# / .NET) | Chrysalis CEK (C# / .NET AOT) | Plutigo CEK (Go) | blaze-plutus CEK (TypeScript / Bun JSC) | blaze-plutus CEK (TypeScript / Node V8) | opshin CEK (Python / CPython) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 04cb6786e24f2690d94e908b31b02213b0befe91ac58923ac57951726df25cc9-spend-1 | 31.30 us | 14.15 us | 10.74 us | **10.01 us** | 12.17 us | 210.88 us | 368.42 us | 370.06 us | 29.51 us | 15.85 us | 15.78 us | 11.15 us | 55.50 us | 41.30 us | 3.23 ms |
| 0fc112573cf010b19921588bbc2b86a62e66b980e891ef482fd3e310c6d4ace8-spend-0 | 31.51 us | 13.95 us | 10.89 us | **9.93 us** | 11.87 us | 201.83 us | 359.75 us | 356.18 us | 29.50 us | 18.38 us | 15.89 us | 11.64 us | 57.30 us | 38.40 us | 3.23 ms |
| 1fa35fdb02def65d70348c4a0a1a3b749a93c8f267dc8b531347936388028a18-spend-0 | 1.52 ms | 726.13 us | 808.60 us | **586.51 us** | 639.28 us | 5.75 ms | 15.62 ms | 15.52 ms | 2.11 ms | 975.46 us | 1.08 ms | 612.85 us | 3.72 ms | 3.70 ms | 263.27 ms |
| 1fa35fdb02def65d70348c4a0a1a3b749a93c8f267dc8b531347936388028a18-spend-2 | 92.09 us | 38.69 us | 31.58 us | **29.80 us** | 32.87 us | 576.64 us | 1.07 ms | 1.09 ms | 39.39 us | 43.28 us | 48.17 us | 31.86 us | 155.10 us | 107.20 us | 9.21 ms |
| 1fa35fdb02def65d70348c4a0a1a3b749a93c8f267dc8b531347936388028a18-spend-3 | 91.36 us | 38.48 us | 30.26 us | **29.70 us** | 35.43 us | 614.15 us | 1.04 ms | 1.15 ms | 41.17 us | 45.16 us | 46.32 us | 32.69 us | 164.40 us | 106.20 us | 9.15 ms |
| 206ac25b32f1ff0becac4a4ca788f833910b0fc2ad0ed3507577f89ed40a1f3d-spend-0 | 1.27 ms | 764.63 us | 934.30 us | **597.46 us** | 622.83 us | 4.32 ms | 15.58 ms | 16.31 ms | 2.07 ms | 1.12 ms | 1.09 ms | 719.97 us | 4.19 ms | 3.70 ms | 263.43 ms |
| 206ac25b32f1ff0becac4a4ca788f833910b0fc2ad0ed3507577f89ed40a1f3d-spend-1 | 162.34 us | 60.49 us | **37.98 us** | 53.94 us | 55.15 us | 998.81 us | 1.49 ms | 1.44 ms | 113.56 us | 67.25 us | 67.86 us | 49.38 us | 263.70 us | 175.60 us | 18.60 ms |
| 316b997bb14d86e3fa1af6dc4898b307f4ff182c1d511462cd3f455362836e47-spend-0 | 818.53 us | 272.47 us | **184.88 us** | 254.20 us | 222.14 us | 3.28 ms | 4.11 ms | 4.25 ms | 418.77 us | 354.81 us | 391.17 us | 201.49 us | 1.02 ms | 769.90 us | 89.66 ms |
| 316b997bb14d86e3fa1af6dc4898b307f4ff182c1d511462cd3f455362836e47-withdraw-0 | 1.19 ms | 784.79 us | 726.02 us | 576.73 us | **539.06 us** | 3.86 ms | 10.90 ms | 10.95 ms | 881.17 us | 867.75 us | 883.86 us | 655.75 us | 3.72 ms | 3.24 ms | 186.04 ms |
| 3598b54af22fda534e594138b0703ff7971c24c75a63190ec303a3ce497ab244-spend-0 | 31.46 us | 14.15 us | 10.94 us | **9.99 us** | 11.61 us | 227.87 us | 371.77 us | 366.58 us | 31.95 us | 19.21 us | 16.17 us | 11.06 us | 55.30 us | 41.00 us | 3.26 ms |
| 37a68e7227267dc3ee41b94949c45a84a5c2a8d01cb1dc646333618af9eaee63-spend-0 | 83.88 us | 34.42 us | 28.51 us | **28.00 us** | 31.71 us | 518.59 us | 957.79 us | 967.10 us | 37.99 us | 41.55 us | 42.85 us | 29.90 us | 149.70 us | 113.00 us | 9.13 ms |
| 37a68e7227267dc3ee41b94949c45a84a5c2a8d01cb1dc646333618af9eaee63-spend-1 | 1.37 ms | 613.87 us | 631.45 us | 519.97 us | 539.24 us | 5.48 ms | 12.00 ms | 11.88 ms | 1.82 ms | 789.01 us | 909.12 us | **511.44 us** | 2.95 ms | 2.66 ms | 221.06 ms |
| 3cff44e46e2d4712017a72cd2fe5272270af0f55745fec48b74442fd017df379-spend-0 | 490.06 us | 270.06 us | 322.76 us | 228.92 us | **209.02 us** | 2.25 ms | 7.76 ms | 7.67 ms | 658.59 us | 342.73 us | 355.45 us | 235.12 us | 1.44 ms | 1.22 ms | 97.96 ms |
| 3e3b0282bf031ff6fc34d7706ecba6c2dfb7676cf53d7d54f5fb9c1c5991753c-spend-1 | 1.41 ms | 604.25 us | 624.13 us | 502.40 us | 503.18 us | 5.49 ms | 11.74 ms | 11.82 ms | 1.82 ms | 801.49 us | 860.89 us | **496.42 us** | 2.95 ms | 2.62 ms | 222.67 ms |
| 3e3b0282bf031ff6fc34d7706ecba6c2dfb7676cf53d7d54f5fb9c1c5991753c-spend-2 | 84.55 us | 34.99 us | **29.14 us** | 29.31 us | 30.69 us | 525.08 us | 964.95 us | 993.87 us | 38.00 us | 42.43 us | 42.45 us | 29.78 us | 157.80 us | 112.50 us | 9.24 ms |
| 43dfbfbefaa184ed1010ecd05c2f5b96dd29bc062d08bc97f26187a1bd30738f-spend-0 | 77.25 us | 25.34 us | **21.22 us** | 26.70 us | 25.58 us | 407.34 us | 591.27 us | 627.59 us | 36.06 us | 35.10 us | 37.76 us | 23.52 us | 117.30 us | 90.90 us | 9.43 ms |
| 4d0688efbb6c86bed339d4e32c6d6bac32cd12f7b58a3f05ed6c1946c6abaa7f-spend-0 | 1.26 ms | 614.28 us | 709.55 us | 593.02 us | **537.32 us** | 4.45 ms | 19.90 ms | 20.06 ms | 1.08 ms | 997.04 us | 952.56 us | 567.69 us | 3.46 ms | 2.97 ms | 245.20 ms |
| 4d0688efbb6c86bed339d4e32c6d6bac32cd12f7b58a3f05ed6c1946c6abaa7f-spend-1 | 1.65 ms | 624.40 us | 664.80 us | 616.75 us | 560.02 us | 5.68 ms | 19.51 ms | 18.66 ms | 1.18 ms | 996.38 us | 971.21 us | **549.53 us** | 3.11 ms | 2.70 ms | 256.74 ms |
| 4d0688efbb6c86bed339d4e32c6d6bac32cd12f7b58a3f05ed6c1946c6abaa7f-spend-3 | 546.32 us | 316.89 us | 380.41 us | 283.52 us | **268.54 us** | 2.23 ms | 11.40 ms | 10.81 ms | 600.45 us | 445.91 us | 458.97 us | 269.19 us | 1.71 ms | 1.47 ms | 112.21 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-0 | 393.96 us | 160.54 us | **97.97 us** | 121.54 us | 117.54 us | 2.19 ms | 2.90 ms | 3.04 ms | 221.36 us | 169.00 us | 187.86 us | 112.56 us | 607.00 us | 450.00 us | 49.70 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-1 | 396.54 us | 159.44 us | **98.53 us** | 122.37 us | 119.27 us | 2.26 ms | 2.88 ms | 2.95 ms | 222.06 us | 177.37 us | 171.67 us | 113.14 us | 591.40 us | 488.90 us | 49.65 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-2 | 393.06 us | 157.18 us | **97.79 us** | 121.54 us | 118.28 us | 2.22 ms | 2.97 ms | 2.91 ms | 221.14 us | 164.45 us | 172.69 us | 108.69 us | 607.30 us | 479.50 us | 49.79 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-4 | 279.35 us | 102.33 us | **56.01 us** | 81.93 us | 88.76 us | 1.63 ms | 2.11 ms | 2.09 ms | 153.31 us | 115.31 us | 113.01 us | 78.23 us | 418.60 us | 338.20 us | 31.33 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-withdraw-0 | 2.52 ms | 1.31 ms | 1.69 ms | 1.18 ms | **1.15 ms** | 7.92 ms | 41.09 ms | 39.23 ms | 4.33 ms | 2.01 ms | 2.12 ms | 1.29 ms | 8.17 ms | 8.08 ms | 499.75 ms |
| 5580e04420083bd288188d7eef5c40398d334a4fba8b066a7f1b91e89c57e478-spend-0 | 1.81 ms | 763.70 us | 724.40 us | 653.38 us | 629.37 us | 7.25 ms | 16.12 ms | 16.00 ms | 1.42 ms | 903.19 us | 936.56 us | **599.58 us** | 3.32 ms | 3.02 ms | 241.30 ms |
| 5580e04420083bd288188d7eef5c40398d334a4fba8b066a7f1b91e89c57e478-spend-1 | 232.78 us | 77.99 us | **45.43 us** | 73.31 us | 68.80 us | 1.43 ms | 1.37 ms | 1.46 ms | 112.76 us | 93.38 us | 94.45 us | 62.13 us | 320.70 us | 242.60 us | 27.31 ms |
| 5580e04420083bd288188d7eef5c40398d334a4fba8b066a7f1b91e89c57e478-withdraw-0 | 85.58 us | 38.20 us | 32.43 us | **28.87 us** | 31.04 us | 494.00 us | 1.39 ms | 1.46 ms | 36.70 us | 43.07 us | 43.13 us | 32.16 us | 177.40 us | 122.40 us | 9.03 ms |
| 56c90a79fb6c5d5fcdfa7306c93f458ce90b97a8d4109b271a0c2d21e987b345-spend-1 | 341.85 us | 171.92 us | 213.98 us | 164.36 us | **159.66 us** | 1.52 ms | 6.71 ms | 6.67 ms | 342.18 us | 257.04 us | 238.97 us | 164.37 us | 975.00 us | 840.50 us | 62.88 ms |
| 56c90a79fb6c5d5fcdfa7306c93f458ce90b97a8d4109b271a0c2d21e987b345-spend-3 | 195.21 us | 83.55 us | 100.33 us | 83.42 us | **77.92 us** | 983.12 us | 2.96 ms | 2.82 ms | 140.86 us | 115.03 us | 116.01 us | 82.27 us | 470.50 us | 390.10 us | 31.27 ms |
| 5c86af86bef9773d582ed641789add4c32df3dbd442a2d7a523239006e721928-spend-0 | 246.03 us | 84.06 us | **47.87 us** | 73.12 us | 73.57 us | 1.54 ms | 1.62 ms | 1.60 ms | 144.98 us | 97.05 us | 102.84 us | 69.01 us | 363.50 us | 253.80 us | 28.94 ms |
| 5c86af86bef9773d582ed641789add4c32df3dbd442a2d7a523239006e721928-spend-2 | 358.69 us | 141.90 us | **90.82 us** | 115.10 us | 107.35 us | 1.97 ms | 2.37 ms | 2.46 ms | 215.88 us | 154.52 us | 160.65 us | 97.49 us | 557.10 us | 420.10 us | 46.77 ms |
| 5c86af86bef9773d582ed641789add4c32df3dbd442a2d7a523239006e721928-withdraw-0 | 1.86 ms | 824.76 us | 850.39 us | 669.95 us | **664.11 us** | 6.64 ms | 19.72 ms | 20.02 ms | 2.05 ms | 1.19 ms | 1.12 ms | 695.05 us | 4.39 ms | 3.60 ms | 283.06 ms |
| 5cf5f0fb43ef1f8664b037e06b8265b51b6857ab2e8c626fc2fa10a4157f9cdb-spend-0 | 366.53 us | 144.57 us | **91.26 us** | 112.43 us | 113.55 us | 2.05 ms | 2.44 ms | 2.47 ms | 210.22 us | 154.61 us | 159.56 us | 96.41 us | 565.90 us | 424.90 us | 48.38 ms |
| 5cf5f0fb43ef1f8664b037e06b8265b51b6857ab2e8c626fc2fa10a4157f9cdb-spend-1 | 245.31 us | 85.45 us | **49.05 us** | 73.35 us | 74.81 us | 1.46 ms | 1.65 ms | 1.61 ms | 149.64 us | 99.84 us | 97.74 us | 67.17 us | 346.30 us | 257.80 us | 29.13 ms |
| 5cf5f0fb43ef1f8664b037e06b8265b51b6857ab2e8c626fc2fa10a4157f9cdb-withdraw-0 | 1.95 ms | 836.81 us | 869.70 us | 685.87 us | **685.48 us** | 6.68 ms | 20.20 ms | 20.69 ms | 2.14 ms | 1.15 ms | 1.15 ms | 731.57 us | 4.28 ms | 3.63 ms | 288.14 ms |
| 5e1d902963b3cef77bd9bff968f8f93229853319bc7e606302094a80ac4e8bbc-spend-1 | 32.24 us | 13.97 us | 10.80 us | **10.03 us** | 11.73 us | 214.85 us | 361.16 us | 369.88 us | 31.52 us | 17.34 us | 18.23 us | 11.18 us | 57.30 us | 41.70 us | 3.22 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-0 | 396.93 us | 159.94 us | **98.79 us** | 124.37 us | 119.57 us | 2.19 ms | 3.07 ms | 3.12 ms | 222.45 us | 170.80 us | 176.01 us | 107.32 us | 632.70 us | 461.60 us | 48.81 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-2 | 280.05 us | 101.44 us | **56.52 us** | 83.35 us | 91.76 us | 1.65 ms | 2.16 ms | 2.23 ms | 154.52 us | 111.33 us | 114.10 us | 85.70 us | 431.40 us | 294.60 us | 31.12 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-3 | 410.08 us | 158.97 us | **99.00 us** | 122.68 us | 122.29 us | 2.22 ms | 3.11 ms | 3.00 ms | 221.43 us | 183.42 us | 174.05 us | 116.68 us | 622.30 us | 486.80 us | 49.70 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-4 | 397.50 us | 158.61 us | **98.80 us** | 122.08 us | 118.68 us | 2.17 ms | 3.15 ms | 3.02 ms | 220.00 us | 172.05 us | 185.53 us | 108.00 us | 608.90 us | 465.20 us | 49.57 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-withdraw-0 | 2.49 ms | 1.31 ms | 1.65 ms | **1.11 ms** | 1.17 ms | 8.44 ms | 40.41 ms | 38.74 ms | 4.25 ms | 1.99 ms | 2.09 ms | 1.23 ms | 8.15 ms | 7.10 ms | 494.20 ms |
| 81af9388c7fb7f1a557c802069ab2f8cae1b441dc46e3755d98e10c825a672f4-spend-0 | 760.26 us | 251.78 us | **173.03 us** | 239.97 us | 205.89 us | 3.04 ms | 3.23 ms | 3.35 ms | 417.25 us | 328.57 us | 329.88 us | 183.57 us | 959.40 us | 712.70 us | 85.88 ms |
| 81af9388c7fb7f1a557c802069ab2f8cae1b441dc46e3755d98e10c825a672f4-withdraw-0 | 1.12 ms | 739.59 us | 703.49 us | 562.48 us | **519.70 us** | 3.62 ms | 9.79 ms | 10.08 ms | 866.65 us | 871.33 us | 968.73 us | 650.63 us | 3.76 ms | 3.14 ms | 181.65 ms |
| 8524a1608a92eeb70d670b153789a0344de435bf46ffa21720cae67355d70c08-spend-1 | 365.93 us | 142.85 us | **89.99 us** | 112.38 us | 113.89 us | 1.96 ms | 2.37 ms | 2.52 ms | 212.47 us | 164.89 us | 160.09 us | 96.82 us | 552.60 us | 415.40 us | 46.85 ms |
| 8524a1608a92eeb70d670b153789a0344de435bf46ffa21720cae67355d70c08-spend-2 | 256.17 us | 83.48 us | **48.19 us** | 73.22 us | 72.76 us | 1.47 ms | 1.59 ms | 1.60 ms | 144.24 us | 97.06 us | 101.00 us | 67.20 us | 353.50 us | 251.20 us | 28.93 ms |
| 8524a1608a92eeb70d670b153789a0344de435bf46ffa21720cae67355d70c08-withdraw-0 | 1.89 ms | 816.41 us | 853.06 us | 674.17 us | **669.17 us** | 7.19 ms | 20.39 ms | 19.85 ms | 2.04 ms | 1.08 ms | 1.14 ms | 698.95 us | 4.21 ms | 3.58 ms | 281.88 ms |
| 8864ea90e54f74150e7f58d4680e9b9a0959ace4d7048a942cd7a2adfb0a3e3d-spend-0 | 95.51 us | 35.17 us | **29.61 us** | 32.84 us | 32.91 us | 489.16 us | 974.06 us | 1.04 ms | 67.34 us | 48.30 us | 49.22 us | 33.89 us | 162.70 us | 120.20 us | 10.93 ms |
| 8864ea90e54f74150e7f58d4680e9b9a0959ace4d7048a942cd7a2adfb0a3e3d-withdraw-0 | 353.01 us | 176.97 us | 218.18 us | 178.13 us | **149.14 us** | 1.43 ms | 4.60 ms | 4.68 ms | 379.41 us | 250.23 us | 261.01 us | 171.30 us | 907.50 us | 781.80 us | 64.45 ms |
| 89553182a5487bd6705877584384095e764058416d9561ebd6ae9b7701ed9b01-spend-0 | 248.35 us | 84.12 us | **47.14 us** | 74.58 us | 78.44 us | 1.44 ms | 1.57 ms | 1.57 ms | 142.51 us | 101.37 us | 103.94 us | 68.97 us | 364.90 us | 252.50 us | 29.09 ms |
| 89553182a5487bd6705877584384095e764058416d9561ebd6ae9b7701ed9b01-spend-1 | 363.58 us | 144.52 us | **90.89 us** | 113.35 us | 107.31 us | 2.00 ms | 2.49 ms | 2.44 ms | 209.86 us | 152.13 us | 159.56 us | 97.03 us | 562.70 us | 416.10 us | 46.78 ms |
| 89553182a5487bd6705877584384095e764058416d9561ebd6ae9b7701ed9b01-withdraw-0 | 1.88 ms | 823.64 us | 855.18 us | 683.74 us | **664.72 us** | 7.33 ms | 20.04 ms | 20.87 ms | 2.04 ms | 1.08 ms | 1.13 ms | 679.60 us | 4.22 ms | 3.61 ms | 289.75 ms |
| 8d8b269e8998bbc54b0a770089ee9f36bf5a48eff7c1cdc7c92872b928c0d7c8-spend-1 | 1.83 ms | 786.50 us | 750.27 us | 663.74 us | 622.82 us | 6.61 ms | 16.67 ms | 17.75 ms | 1.49 ms | 913.81 us | 929.70 us | **600.00 us** | 3.58 ms | 3.10 ms | 250.00 ms |
| 8d8b269e8998bbc54b0a770089ee9f36bf5a48eff7c1cdc7c92872b928c0d7c8-spend-2 | 226.87 us | 79.28 us | **47.59 us** | 74.14 us | 71.14 us | 1.34 ms | 1.43 ms | 1.43 ms | 114.43 us | 96.14 us | 94.67 us | 63.05 us | 324.40 us | 242.90 us | 27.46 ms |
| 8d8b269e8998bbc54b0a770089ee9f36bf5a48eff7c1cdc7c92872b928c0d7c8-withdraw-0 | 87.52 us | 39.85 us | 34.60 us | **30.73 us** | 32.63 us | 507.33 us | 1.46 ms | 1.46 ms | 39.28 us | 48.48 us | 45.44 us | 33.42 us | 174.30 us | 132.70 us | 9.69 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-0 | 396.70 us | 162.45 us | **98.76 us** | 124.81 us | 121.65 us | 2.16 ms | 2.97 ms | 3.02 ms | 220.16 us | 166.68 us | 174.97 us | 109.10 us | 630.10 us | 461.30 us | 49.16 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-1 | 396.65 us | 161.19 us | **101.02 us** | 122.30 us | 119.45 us | 2.37 ms | 3.00 ms | 3.09 ms | 220.03 us | 169.91 us | 180.01 us | 120.51 us | 609.10 us | 461.60 us | 49.58 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-2 | 276.78 us | 101.29 us | **55.64 us** | 83.24 us | 84.88 us | 1.67 ms | 2.14 ms | 2.20 ms | 152.92 us | 118.47 us | 118.64 us | 85.80 us | 420.70 us | 297.80 us | 31.58 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-3 | 399.33 us | 163.06 us | **99.21 us** | 123.08 us | 118.72 us | 2.18 ms | 3.09 ms | 3.14 ms | 219.26 us | 176.86 us | 176.35 us | 111.35 us | 626.80 us | 461.60 us | 49.24 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-withdraw-0 | 2.49 ms | 1.29 ms | 1.69 ms | **1.11 ms** | 1.17 ms | 7.81 ms | 39.25 ms | 39.16 ms | 4.21 ms | 1.98 ms | 2.07 ms | 1.24 ms | 8.15 ms | 7.15 ms | 490.73 ms |
| 9821e1defa09d0e9407e4ce6622ead240125df3df75fba63539c55afd841d6f8-spend-1 | 31.60 us | 13.91 us | 10.82 us | **10.38 us** | 12.36 us | 217.61 us | 372.76 us | 372.24 us | 31.67 us | 16.38 us | 15.73 us | 11.00 us | 59.30 us | 41.60 us | 3.20 ms |
| 9b456b77cfc279bd3d80822b553952720e452fddc05c47cac387f1d4f6da6700-spend-1 | 31.26 us | 13.88 us | 10.82 us | **9.89 us** | 11.84 us | 202.17 us | 394.31 us | 359.96 us | 31.89 us | 16.33 us | 15.83 us | 11.18 us | 58.10 us | 41.60 us | 3.20 ms |
| 9d61863e3a770cc83ec05bccd87b25c28eba22f423a0a63acbeea17fa23e5499-spend-0 | 758.24 us | 249.86 us | **172.45 us** | 240.59 us | 208.64 us | 3.38 ms | 3.34 ms | 3.48 ms | 410.46 us | 342.27 us | 339.59 us | 187.01 us | 924.60 us | 716.80 us | 85.94 ms |
| 9d61863e3a770cc83ec05bccd87b25c28eba22f423a0a63acbeea17fa23e5499-withdraw-0 | 1.10 ms | 656.34 us | 631.76 us | 516.41 us | **468.90 us** | 3.55 ms | 9.70 ms | 9.86 ms | 775.65 us | 785.78 us | 820.01 us | 575.37 us | 3.29 ms | 2.75 ms | 171.57 ms |
| a640b437d8b74eb832e1eb42b537419ef29ae4a7f027781817810ab3891217cf-spend-0 | 361.06 us | 145.88 us | **90.78 us** | 112.51 us | 106.75 us | 1.99 ms | 2.37 ms | 2.46 ms | 212.59 us | 155.33 us | 161.05 us | 97.03 us | 559.10 us | 421.20 us | 47.23 ms |
| a640b437d8b74eb832e1eb42b537419ef29ae4a7f027781817810ab3891217cf-spend-2 | 245.69 us | 83.94 us | **48.65 us** | 72.22 us | 75.81 us | 1.45 ms | 1.54 ms | 1.59 ms | 145.01 us | 109.10 us | 102.86 us | 70.69 us | 349.20 us | 254.00 us | 29.19 ms |
| a640b437d8b74eb832e1eb42b537419ef29ae4a7f027781817810ab3891217cf-withdraw-0 | 1.88 ms | 827.47 us | 846.16 us | **672.34 us** | 691.80 us | 6.72 ms | 19.31 ms | 19.68 ms | 2.06 ms | 1.11 ms | 1.11 ms | 746.96 us | 4.09 ms | 3.60 ms | 283.40 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-spend-0 | 269.20 us | 91.26 us | **51.28 us** | 76.96 us | 76.98 us | 1.61 ms | 1.73 ms | 1.77 ms | 147.00 us | 104.96 us | 116.07 us | 72.28 us | 382.10 us | 268.90 us | 29.81 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-spend-1 | 379.36 us | 150.39 us | **94.76 us** | 117.50 us | 114.55 us | 2.07 ms | 2.54 ms | 2.71 ms | 215.82 us | 156.97 us | 166.77 us | 101.18 us | 601.20 us | 433.10 us | 49.14 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-spend-3 | 258.79 us | 88.81 us | **51.47 us** | 75.97 us | 78.16 us | 1.52 ms | 1.71 ms | 1.89 ms | 147.39 us | 118.83 us | 108.10 us | 72.55 us | 384.10 us | 270.10 us | 29.95 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-withdraw-0 | 2.04 ms | 932.01 us | 1.01 ms | **767.00 us** | 777.95 us | 6.94 ms | 23.89 ms | 24.08 ms | 2.43 ms | 1.24 ms | 1.27 ms | 806.51 us | 4.68 ms | 4.37 ms | 321.85 ms |
| b045c8789a4d7d250c7971e12d4bd0a7e423015e18489e91b1d42967c0c1aea6-spend-0 | 538.20 us | 253.01 us | 321.93 us | 220.02 us | 218.18 us | 1.93 ms | 5.44 ms | 5.28 ms | 368.89 us | 370.78 us | 412.11 us | **209.33 us** | 1.50 ms | 1.21 ms | FAIL |
| beaa9d1683d7bdde24a920f2561b0b9dbe90b652c18b3e59154cfd222c5f696f-spend-1 | 209.41 us | 94.18 us | 120.01 us | 99.01 us | **86.83 us** | 1.12 ms | 3.62 ms | 3.35 ms | 158.51 us | 133.58 us | 142.10 us | 91.27 us | 578.50 us | 478.40 us | 36.38 ms |
| beaa9d1683d7bdde24a920f2561b0b9dbe90b652c18b3e59154cfd222c5f696f-spend-3 | 352.42 us | 173.06 us | 220.61 us | 171.03 us | **149.37 us** | 1.51 ms | 7.01 ms | 6.82 ms | 384.53 us | 253.90 us | 246.09 us | 167.01 us | 994.20 us | 852.20 us | 64.19 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-mint-0 | 568.03 us | 201.51 us | **156.54 us** | 198.10 us | 171.78 us | 2.55 ms | 3.47 ms | 3.47 ms | 282.06 us | 276.10 us | 283.93 us | 180.89 us | 791.30 us | 658.80 us | 76.05 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-mint-1 | 457.31 us | 227.86 us | 250.47 us | 214.82 us | **193.04 us** | 1.97 ms | 7.65 ms | 7.77 ms | 352.32 us | 327.12 us | 332.90 us | 198.34 us | 1.16 ms | 984.30 us | 82.04 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-spend-0 | 2.18 ms | 1.07 ms | 1.19 ms | **939.62 us** | 951.17 us | 6.41 ms | 34.29 ms | 34.18 ms | 1.84 ms | 1.63 ms | 1.66 ms | 975.76 us | 5.49 ms | 4.96 ms | 373.86 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-spend-2 | 1.99 ms | 944.38 us | 1.02 ms | 855.62 us | 800.84 us | 6.53 ms | 31.96 ms | 31.54 ms | 1.70 ms | 1.50 ms | 1.42 ms | **780.24 us** | 4.90 ms | 4.34 ms | 330.30 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-spend-3 | 499.61 us | 262.20 us | 307.14 us | 243.42 us | **219.05 us** | 2.04 ms | 10.17 ms | 9.88 ms | 491.54 us | 377.86 us | 367.36 us | 226.18 us | 1.39 ms | 1.16 ms | 91.47 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-0 | 269.44 us | 97.50 us | **53.74 us** | 79.41 us | 81.33 us | 1.60 ms | 1.92 ms | 2.03 ms | 150.97 us | 110.76 us | 117.02 us | 77.52 us | 377.80 us | 280.30 us | 30.26 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-1 | 267.56 us | 95.55 us | **54.34 us** | 79.58 us | 80.39 us | 1.58 ms | 1.95 ms | 2.07 ms | 150.63 us | 113.88 us | 119.48 us | 76.58 us | 382.70 us | 279.50 us | 30.13 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-2 | 392.15 us | 158.17 us | **94.71 us** | 118.81 us | 121.42 us | 2.14 ms | 2.73 ms | 2.73 ms | 217.24 us | 170.06 us | 170.75 us | 104.32 us | 595.60 us | 440.70 us | 48.23 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-4 | 271.06 us | 96.00 us | **53.10 us** | 79.09 us | 81.24 us | 1.66 ms | 2.10 ms | 1.93 ms | 149.92 us | 116.32 us | 117.61 us | 75.83 us | 375.50 us | 276.80 us | 30.67 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-withdraw-0 | 2.19 ms | 1.01 ms | 1.20 ms | **845.07 us** | 892.38 us | 7.19 ms | 28.77 ms | 26.87 ms | 2.67 ms | 1.45 ms | 1.56 ms | 972.09 us | 5.65 ms | 4.95 ms | 356.06 ms |
| c6aa9ec93c2e4fe6396240b1fae8ed4a1e5960403af40ae1d52d0753beced05c-spend-2 | 281.56 us | 142.53 us | 160.33 us | 119.81 us | 112.49 us | 1.35 ms | 3.53 ms | 3.62 ms | 194.46 us | 212.30 us | 213.21 us | **111.52 us** | 753.00 us | 625.40 us | 61.63 ms |
| c6aa9ec93c2e4fe6396240b1fae8ed4a1e5960403af40ae1d52d0753beced05c-spend-3 | 1.99 ms | 1.10 ms | 1.49 ms | **852.48 us** | 1.06 ms | 6.15 ms | 21.04 ms | 21.17 ms | 1.91 ms | 2.01 ms | 2.18 ms | 943.76 us | 7.29 ms | 6.01 ms | 561.46 ms |
| d07abba71f61a3da474a8559df90d5403498c99d3bad640e4e413e97adbf5f45-spend-2 | 764.06 us | 256.85 us | **179.86 us** | 245.28 us | 225.80 us | 3.10 ms | 3.45 ms | 3.52 ms | 431.60 us | 325.74 us | 331.87 us | 192.34 us | 937.40 us | 739.40 us | 86.68 ms |
| d07abba71f61a3da474a8559df90d5403498c99d3bad640e4e413e97adbf5f45-withdraw-0 | 201.20 us | 71.71 us | 69.74 us | 74.14 us | **67.72 us** | 1.01 ms | 1.78 ms | 1.72 ms | 196.95 us | 105.66 us | 105.09 us | 71.15 us | 356.20 us | 290.20 us | 25.55 ms |
| d07abba71f61a3da474a8559df90d5403498c99d3bad640e4e413e97adbf5f45-withdraw-1 | 1.17 ms | 698.40 us | 653.46 us | 534.77 us | **503.98 us** | 3.59 ms | 9.83 ms | 10.20 ms | 858.65 us | 859.93 us | 853.36 us | 601.77 us | 3.44 ms | 2.98 ms | 176.45 ms |
| dfcf1fe2a0bca423b0e7260a24922c0437785c894ecb27fef5587c2d4d5f1227-spend-0 | 367.60 us | 143.77 us | **92.88 us** | 113.24 us | 107.49 us | 2.03 ms | 2.42 ms | 2.48 ms | 215.66 us | 153.36 us | 157.78 us | 97.78 us | 553.40 us | 431.50 us | 47.18 ms |
| dfcf1fe2a0bca423b0e7260a24922c0437785c894ecb27fef5587c2d4d5f1227-spend-1 | 246.56 us | 89.47 us | **47.77 us** | 74.01 us | 73.47 us | 1.44 ms | 1.57 ms | 1.71 ms | 144.78 us | 99.38 us | 102.96 us | 66.91 us | 342.50 us | 266.70 us | 29.19 ms |
| dfcf1fe2a0bca423b0e7260a24922c0437785c894ecb27fef5587c2d4d5f1227-withdraw-0 | 1.89 ms | 821.41 us | 846.00 us | **679.25 us** | 703.16 us | 6.68 ms | 19.48 ms | 20.43 ms | 2.05 ms | 1.07 ms | 1.19 ms | 690.46 us | 4.19 ms | 3.77 ms | 295.19 ms |
| e03d515e7ff1e5754c4545babdecf3ef754e1b787db0f03cfede7e3dc2d6b826-spend-0 | 244.12 us | 84.16 us | **48.35 us** | 73.28 us | 73.46 us | 1.55 ms | 1.55 ms | 1.60 ms | 142.59 us | 102.28 us | 104.06 us | 71.86 us | 340.20 us | 261.80 us | 29.67 ms |
| e03d515e7ff1e5754c4545babdecf3ef754e1b787db0f03cfede7e3dc2d6b826-spend-2 | 365.89 us | 147.54 us | **89.36 us** | 111.97 us | 107.71 us | 1.98 ms | 2.48 ms | 2.46 ms | 210.43 us | 150.69 us | 157.02 us | 99.33 us | 561.20 us | 419.00 us | 47.56 ms |
| e03d515e7ff1e5754c4545babdecf3ef754e1b787db0f03cfede7e3dc2d6b826-withdraw-0 | 1.88 ms | 822.39 us | 848.75 us | **673.78 us** | 684.00 us | 6.71 ms | 20.20 ms | 19.73 ms | 2.05 ms | 1.17 ms | 1.11 ms | 700.75 us | 4.21 ms | 3.61 ms | 285.11 ms |
| e2fbfa2be7dc3f978d4131f60a99085b888b8b7a2123d41400dc4697d6a84df7-spend-0 | 84.12 us | 34.84 us | 28.99 us | **27.90 us** | 30.15 us | 522.26 us | 962.82 us | 999.42 us | 39.20 us | 41.44 us | 43.68 us | 28.18 us | 158.40 us | 113.10 us | 9.18 ms |
| e2fbfa2be7dc3f978d4131f60a99085b888b8b7a2123d41400dc4697d6a84df7-spend-1 | 1.37 ms | 625.30 us | 611.37 us | 519.66 us | 511.69 us | 5.48 ms | 12.05 ms | 12.19 ms | 1.84 ms | 818.67 us | 867.05 us | **502.32 us** | 3.02 ms | 2.62 ms | 221.15 ms |
| f401f24221c086d2b5cac02a40dc568b40cdec2acc38326c0204db4958c1e57e-spend-0 | 227.04 us | 79.33 us | **46.71 us** | 76.05 us | 71.51 us | 1.40 ms | 1.40 ms | 1.42 ms | 114.81 us | 96.28 us | 102.66 us | 63.65 us | 335.40 us | 244.40 us | 27.38 ms |
| f401f24221c086d2b5cac02a40dc568b40cdec2acc38326c0204db4958c1e57e-spend-2 | 1.83 ms | 781.11 us | 754.64 us | 666.34 us | 628.35 us | 6.74 ms | 16.65 ms | 17.06 ms | 1.49 ms | 964.79 us | 942.12 us | **612.10 us** | 3.57 ms | 3.11 ms | 248.13 ms |
| f401f24221c086d2b5cac02a40dc568b40cdec2acc38326c0204db4958c1e57e-withdraw-0 | 87.87 us | 39.40 us | 34.82 us | **30.52 us** | 31.92 us | 505.23 us | 1.45 ms | 1.44 ms | 38.92 us | 46.45 us | 44.63 us | 33.68 us | 177.50 us | 132.10 us | 9.77 ms |
| f72cc6d135256d2dcb98b13d5ea222ca234bdae2b3540e446e1331cc50660edd-spend-1 | 362.17 us | 142.61 us | **89.65 us** | 112.18 us | 111.94 us | 1.98 ms | 2.37 ms | 2.56 ms | 209.04 us | 152.71 us | 162.28 us | 97.31 us | 550.10 us | 417.70 us | 47.83 ms |
| f72cc6d135256d2dcb98b13d5ea222ca234bdae2b3540e446e1331cc50660edd-spend-2 | 245.72 us | 83.89 us | **49.27 us** | 72.43 us | 72.80 us | 1.50 ms | 1.53 ms | 1.71 ms | 141.74 us | 98.70 us | 102.29 us | 71.81 us | 341.10 us | 252.20 us | 29.46 ms |
| f72cc6d135256d2dcb98b13d5ea222ca234bdae2b3540e446e1331cc50660edd-withdraw-0 | 1.87 ms | 828.34 us | 838.77 us | **671.82 us** | 717.62 us | 6.71 ms | 19.55 ms | 20.30 ms | 2.01 ms | 1.08 ms | 1.13 ms | 702.82 us | 4.21 ms | 3.61 ms | 285.56 ms |

## Eval tier: evaluate a decoded program

The program is decoded before timing; each iteration evaluates it. JIT VMs compile before timing too.

### Per transaction (geometric mean of 40 transaction totals)

*Each VM's time for a transaction is the sum of its times for every script the transaction runs. A VM that fails any script fails the transaction, which is assigned the slowest competitor's total.*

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

### Summary (geometric mean across all scripts)

*Note: VMs that fail or skip a script are assigned the slowest competitor's time for that script.*

| VM | Language | Geo Mean | vs Fastest |
|---|---|---|---|
| **Scalus UPLC→JVM JIT (Scala / JVM)** | Scala / JVM | 14.62 us | 1.00x |
| **Nash UPLC VM (Blood / native)** | Blood / native | 28.89 us | 1.98x |
| **plutus-core CEK (Haskell / GHC)** | Haskell / GHC | 31.67 us | 2.17x |
| **Scalus CEK (Scala / JVM)** | Scala / JVM | 31.73 us | 2.17x |
| **Amaru UPLC CEK (Rust)** | Rust | 32.81 us | 2.24x |
| **Plutigo CEK (Go)** | Go | 34.56 us | 2.36x |
| **Bean CEK (Java / JVM)** | Java / JVM | 41.77 us | 2.86x |
| **Chrysalis CEK (C# / .NET)** | C# / .NET | 59.37 us | 4.06x |
| **Chrysalis CEK (C# / .NET AOT)** | C# / .NET AOT | 60.86 us | 4.16x |
| **llvm-uplc post-JIT execution (C++ / LLVM)** | C++ / LLVM | 66.07 us | 4.52x |
| **Aiken UPLC CEK (Rust)** | Rust | 93.56 us | 6.40x |
| **Plutuz CEK (Zig)** | Zig | 109.95 us | 7.52x |
| **Julc CEK (Java / GraalVM)** | Java / GraalVM | 115.23 us | 7.88x |
| **blaze-plutus CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 191.05 us | 13.07x |
| **blaze-plutus CEK (TypeScript / Node V8)** | TypeScript / Node V8 | 220.70 us | 15.10x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC)** | TypeScript / Bun JSC | 2.31 ms | 158.09x |
| **Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT)** | TypeScript / Bun AOT | 2.40 ms | 164.42x |
| **opshin CEK (Python / CPython)** | Python / CPython | 34.39 ms | 2352.97x |

#### Script Coverage

| VM | Passed | Failed | Missing | Total |
|---|---|---|---|---|
| Scalus UPLC→JVM JIT (Scala / JVM) | 102 | 0 | 0 | 102 |
| Nash UPLC VM (Blood / native) | 102 | 0 | 0 | 102 |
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

| Script | plutus-core CEK (Haskell / GHC) | Scalus UPLC→JVM JIT (Scala / JVM) | Scalus CEK (Scala / JVM) | Julc CEK (Java / GraalVM) | Bean CEK (Java / JVM) | Nash UPLC VM (Blood / native) | llvm-uplc post-JIT execution (C++ / LLVM) | Amaru UPLC CEK (Rust) | Aiken UPLC CEK (Rust) | Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | Plutuz CEK (Zig) | Chrysalis CEK (C# / .NET) | Chrysalis CEK (C# / .NET AOT) | Plutigo CEK (Go) | blaze-plutus CEK (TypeScript / Bun JSC) | blaze-plutus CEK (TypeScript / Node V8) | opshin CEK (Python / CPython) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 04cb6786e24f2690d94e908b31b02213b0befe91ac58923ac57951726df25cc9-spend-1 | 2.78 us | **483 ns** | 2.48 us | 11.71 us | 2.91 us | 1.84 us | 7.10 us | 3.52 us | 14.65 us | 191.88 us | 256.57 us | 19.90 us | 6.78 us | 6.27 us | 2.74 us | 14.10 us | 18.10 us | 1.86 ms |
| 0fc112573cf010b19921588bbc2b86a62e66b980e891ef482fd3e310c6d4ace8-spend-0 | 2.77 us | **441 ns** | 2.46 us | 11.33 us | 3.03 us | 1.86 us | 6.85 us | 3.40 us | 14.74 us | 184.31 us | 239.67 us | 19.75 us | 6.78 us | 6.12 us | 2.81 us | 14.10 us | 16.70 us | 1.87 ms |
| 1fa35fdb02def65d70348c4a0a1a3b749a93c8f267dc8b531347936388028a18-spend-0 | 363.01 us | 876.42 us | 337.44 us | 758.36 us | 510.54 us | 295.02 us | **254.92 us** | 356.42 us | 709.83 us | 9.13 ms | 11.99 ms | 1.73 ms | 591.56 us | 616.68 us | 361.78 us | 2.06 ms | 2.51 ms | 205.02 ms |
| 1fa35fdb02def65d70348c4a0a1a3b749a93c8f267dc8b531347936388028a18-spend-2 | 4.72 us | **1.56 us** | 4.63 us | 17.19 us | 6.48 us | 4.33 us | 30.09 us | 5.88 us | 22.41 us | 554.37 us | 720.91 us | 8.98 us | 10.54 us | 10.96 us | 5.20 us | 30.30 us | 33.80 us | 4.90 ms |
| 1fa35fdb02def65d70348c4a0a1a3b749a93c8f267dc8b531347936388028a18-spend-3 | 4.67 us | **1.55 us** | 4.71 us | 18.47 us | 6.61 us | 4.32 us | 31.26 us | 5.89 us | 23.56 us | 548.61 us | 716.04 us | 9.06 us | 10.96 us | 10.95 us | 5.02 us | 30.30 us | 34.20 us | 4.93 ms |
| 206ac25b32f1ff0becac4a4ca788f833910b0fc2ad0ed3507577f89ed40a1f3d-spend-0 | 468.90 us | 330.17 us | 474.78 us | 806.30 us | 650.40 us | 374.14 us | **308.72 us** | 398.09 us | 901.51 us | 9.86 ms | 13.98 ms | 1.65 ms | 757.45 us | 781.89 us | 541.78 us | 2.73 ms | 3.01 ms | 232.04 ms |
| 206ac25b32f1ff0becac4a4ca788f833910b0fc2ad0ed3507577f89ed40a1f3d-spend-1 | 3.79 us | **1.16 us** | 3.57 us | 23.33 us | 5.33 us | 3.20 us | 36.10 us | 5.14 us | 21.74 us | 619.93 us | 737.80 us | 42.59 us | 10.62 us | 9.32 us | 4.58 us | 24.90 us | 25.50 us | 8.81 ms |
| 316b997bb14d86e3fa1af6dc4898b307f4ff182c1d511462cd3f455362836e47-spend-0 | 18.26 us | **9.55 us** | 17.90 us | 130.09 us | 20.13 us | 14.00 us | 61.16 us | 15.64 us | 46.53 us | 1.19 ms | 1.52 ms | 80.17 us | 27.65 us | 29.81 us | 19.47 us | 100.60 us | 110.80 us | 46.37 ms |
| 316b997bb14d86e3fa1af6dc4898b307f4ff182c1d511462cd3f455362836e47-withdraw-0 | 351.97 us | 480.32 us | 480.07 us | 743.87 us | 488.96 us | **307.92 us** | 308.73 us | 314.55 us | 572.74 us | 6.10 ms | 8.55 ms | 540.08 us | 505.04 us | 503.99 us | 461.02 us | 2.26 ms | 2.50 ms | 141.42 ms |
| 3598b54af22fda534e594138b0703ff7971c24c75a63190ec303a3ce497ab244-spend-0 | 2.76 us | **465 ns** | 2.44 us | 11.87 us | 2.92 us | 1.84 us | 9.17 us | 3.49 us | 15.95 us | 192.73 us | 250.17 us | 22.62 us | 6.53 us | 6.27 us | 2.77 us | 15.50 us | 16.90 us | 1.86 ms |
| 37a68e7227267dc3ee41b94949c45a84a5c2a8d01cb1dc646333618af9eaee63-spend-0 | 5.89 us | **2.06 us** | 5.65 us | 19.09 us | 8.01 us | 5.03 us | 25.37 us | 6.84 us | 25.19 us | 522.99 us | 610.13 us | 10.76 us | 12.44 us | 12.54 us | 6.00 us | 37.40 us | 42.30 us | 5.35 ms |
| 37a68e7227267dc3ee41b94949c45a84a5c2a8d01cb1dc646333618af9eaee63-spend-1 | 262.77 us | 585.29 us | 248.12 us | 556.44 us | 365.44 us | 216.32 us | **190.79 us** | 252.04 us | 528.67 us | 6.97 ms | 8.37 ms | 1.31 ms | 408.50 us | 450.37 us | 265.55 us | 1.58 ms | 1.69 ms | 162.95 ms |
| 3cff44e46e2d4712017a72cd2fe5272270af0f55745fec48b74442fd017df379-spend-0 | 139.11 us | **38.46 us** | 128.87 us | 257.47 us | 193.34 us | 121.45 us | 115.39 us | 114.57 us | 280.03 us | 5.27 ms | 6.96 ms | 494.24 us | 215.32 us | 209.64 us | 148.89 us | 801.30 us | 860.10 us | 78.16 ms |
| 3e3b0282bf031ff6fc34d7706ecba6c2dfb7676cf53d7d54f5fb9c1c5991753c-spend-1 | 258.12 us | 663.66 us | 243.13 us | 556.60 us | 362.53 us | 215.20 us | **190.03 us** | 248.12 us | 522.34 us | 6.63 ms | 8.61 ms | 1.32 ms | 407.39 us | 443.31 us | 272.34 us | 1.51 ms | 1.76 ms | 162.42 ms |
| 3e3b0282bf031ff6fc34d7706ecba6c2dfb7676cf53d7d54f5fb9c1c5991753c-spend-2 | 5.96 us | **2.05 us** | 5.66 us | 19.77 us | 7.95 us | 5.03 us | 25.52 us | 6.30 us | 24.55 us | 605.47 us | 655.05 us | 11.43 us | 12.42 us | 13.48 us | 6.20 us | 38.30 us | 48.70 us | 5.33 ms |
| 43dfbfbefaa184ed1010ecd05c2f5b96dd29bc062d08bc97f26187a1bd30738f-spend-0 | 4.34 us | **1.74 us** | 5.47 us | 22.50 us | 5.31 us | 4.41 us | 12.36 us | 5.55 us | 20.89 us | 353.16 us | 381.04 us | 10.07 us | 10.37 us | 10.10 us | 4.89 us | 30.30 us | 42.10 us | 5.45 ms |
| 4d0688efbb6c86bed339d4e32c6d6bac32cd12f7b58a3f05ed6c1946c6abaa7f-spend-0 | 302.80 us | **194.90 us** | 368.98 us | 776.92 us | 446.60 us | 305.81 us | 273.08 us | 305.04 us | 750.72 us | 16.79 ms | 17.14 ms | 688.95 us | 579.72 us | 502.88 us | 377.34 us | 1.97 ms | 2.32 ms | 191.17 ms |
| 4d0688efbb6c86bed339d4e32c6d6bac32cd12f7b58a3f05ed6c1946c6abaa7f-spend-1 | **229.02 us** | 243.73 us | 271.55 us | 659.77 us | 327.45 us | 238.32 us | 232.91 us | 252.85 us | 481.30 us | 16.18 ms | 15.18 ms | 622.08 us | 383.04 us | 400.30 us | 252.31 us | 1.35 ms | 1.65 ms | 178.16 ms |
| 4d0688efbb6c86bed339d4e32c6d6bac32cd12f7b58a3f05ed6c1946c6abaa7f-spend-3 | 154.23 us | **70.36 us** | 182.49 us | 389.91 us | 214.69 us | 155.26 us | 158.64 us | 159.16 us | 311.55 us | 9.47 ms | 9.82 ms | 422.46 us | 277.81 us | 274.68 us | 165.54 us | 973.70 us | 1.10 ms | 90.36 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-0 | 14.52 us | **3.80 us** | 14.19 us | 63.62 us | 18.95 us | 15.26 us | 59.36 us | 14.27 us | 48.84 us | 1.56 ms | 1.66 ms | 45.84 us | 28.51 us | 28.64 us | 14.65 us | 99.30 us | 108.70 us | 28.42 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-1 | 14.70 us | **3.72 us** | 14.17 us | 63.69 us | 18.45 us | 15.21 us | 53.95 us | 14.49 us | 44.71 us | 1.45 ms | 1.52 ms | 45.83 us | 27.08 us | 29.05 us | 14.73 us | 99.10 us | 108.90 us | 27.01 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-2 | 14.26 us | **3.75 us** | 14.30 us | 65.85 us | 19.32 us | 15.01 us | 58.78 us | 15.60 us | 46.96 us | 1.56 ms | 1.54 ms | 45.72 us | 27.41 us | 29.08 us | 14.74 us | 93.30 us | 109.00 us | 27.10 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-spend-4 | 4.62 us | **1.25 us** | 4.65 us | 36.94 us | 6.32 us | 4.35 us | 48.90 us | 5.20 us | 20.58 us | 1.02 ms | 945.78 us | 29.99 us | 10.98 us | 11.79 us | 5.63 us | 28.60 us | 33.40 us | 14.86 ms |
| 520e37a2777089921c50a8ff3d15f7742c58dfc5a548555ca1960f372206e602-withdraw-0 | 884.39 us | 629.85 us | 798.96 us | 1.69 ms | 1.28 ms | 751.11 us | **595.00 us** | 832.47 us | 1.57 ms | 34.86 ms | 34.62 ms | 3.68 ms | 1.41 ms | 1.45 ms | 1.01 ms | 4.83 ms | 5.88 ms | 420.67 ms |
| 5580e04420083bd288188d7eef5c40398d334a4fba8b066a7f1b91e89c57e478-spend-0 | 283.79 us | 554.48 us | 275.44 us | 704.75 us | 379.02 us | 261.42 us | **244.02 us** | 304.95 us | 591.07 us | 11.64 ms | 11.84 ms | 796.00 us | 450.03 us | 460.65 us | 306.59 us | 1.52 ms | 1.86 ms | 170.61 ms |
| 5580e04420083bd288188d7eef5c40398d334a4fba8b066a7f1b91e89c57e478-spend-1 | 5.49 us | **1.57 us** | 5.40 us | 33.46 us | 6.68 us | 5.41 us | 24.06 us | 6.41 us | 22.81 us | 616.66 us | 649.01 us | 10.84 us | 12.36 us | 12.18 us | 6.21 us | 38.10 us | 40.30 us | 14.21 ms |
| 5580e04420083bd288188d7eef5c40398d334a4fba8b066a7f1b91e89c57e478-withdraw-0 | 7.35 us | **2.57 us** | 7.52 us | 21.78 us | 9.46 us | 7.46 us | 23.70 us | 8.35 us | 26.88 us | 973.50 us | 1.01 ms | 13.82 us | 15.71 us | 16.50 us | 9.81 us | 49.30 us | 55.40 us | 5.75 ms |
| 56c90a79fb6c5d5fcdfa7306c93f458ce90b97a8d4109b271a0c2d21e987b345-spend-1 | 89.16 us | **34.20 us** | 88.03 us | 186.56 us | 124.95 us | 83.30 us | 85.57 us | 80.80 us | 199.52 us | 5.63 ms | 6.04 ms | 232.68 us | 138.43 us | 153.74 us | 98.95 us | 532.10 us | 595.00 us | 50.09 ms |
| 56c90a79fb6c5d5fcdfa7306c93f458ce90b97a8d4109b271a0c2d21e987b345-spend-3 | 36.38 us | **12.43 us** | 32.97 us | 78.48 us | 44.23 us | 33.12 us | 46.49 us | 32.00 us | 85.10 us | 2.30 ms | 2.29 ms | 77.98 us | 56.17 us | 60.15 us | 37.67 us | 231.40 us | 239.40 us | 23.27 ms |
| 5c86af86bef9773d582ed641789add4c32df3dbd442a2d7a523239006e721928-spend-0 | 4.74 us | **1.25 us** | 4.76 us | 33.86 us | 6.00 us | 4.46 us | 25.86 us | 5.34 us | 21.80 us | 690.84 us | 709.22 us | 27.55 us | 10.55 us | 10.66 us | 5.45 us | 28.40 us | 33.10 us | 14.89 ms |
| 5c86af86bef9773d582ed641789add4c32df3dbd442a2d7a523239006e721928-spend-2 | 14.33 us | **3.58 us** | 14.20 us | 63.88 us | 19.01 us | 15.06 us | 34.51 us | 14.48 us | 45.14 us | 1.15 ms | 1.21 ms | 45.03 us | 32.25 us | 31.87 us | 14.77 us | 92.20 us | 107.70 us | 27.13 ms |
| 5c86af86bef9773d582ed641789add4c32df3dbd442a2d7a523239006e721928-withdraw-0 | 370.50 us | 424.66 us | 341.80 us | 777.62 us | 535.56 us | 328.36 us | **282.07 us** | 385.87 us | 685.75 us | 15.00 ms | 15.10 ms | 1.41 ms | 573.82 us | 622.71 us | 408.44 us | 2.03 ms | 2.41 ms | 213.78 ms |
| 5cf5f0fb43ef1f8664b037e06b8265b51b6857ab2e8c626fc2fa10a4157f9cdb-spend-0 | 14.82 us | **3.52 us** | 14.18 us | 64.05 us | 19.02 us | 14.99 us | 33.98 us | 14.03 us | 44.87 us | 1.31 ms | 1.29 ms | 45.87 us | 27.77 us | 28.10 us | 14.65 us | 92.60 us | 107.60 us | 26.70 ms |
| 5cf5f0fb43ef1f8664b037e06b8265b51b6857ab2e8c626fc2fa10a4157f9cdb-spend-1 | 4.62 us | **1.25 us** | 4.80 us | 37.58 us | 6.09 us | 4.33 us | 26.30 us | 5.49 us | 20.43 us | 747.12 us | 676.54 us | 27.33 us | 10.79 us | 10.73 us | 5.53 us | 29.10 us | 35.90 us | 14.70 ms |
| 5cf5f0fb43ef1f8664b037e06b8265b51b6857ab2e8c626fc2fa10a4157f9cdb-withdraw-0 | 382.55 us | 408.21 us | 354.32 us | 804.75 us | 559.82 us | 331.04 us | **282.95 us** | 367.88 us | 762.96 us | 14.73 ms | 14.92 ms | 1.48 ms | 643.48 us | 667.28 us | 428.95 us | 2.07 ms | 2.49 ms | 218.04 ms |
| 5e1d902963b3cef77bd9bff968f8f93229853319bc7e606302094a80ac4e8bbc-spend-1 | 2.85 us | **462 ns** | 2.42 us | 11.54 us | 2.95 us | 1.83 us | 7.27 us | 3.41 us | 14.46 us | 265.51 us | 262.30 us | 22.34 us | 6.80 us | 6.10 us | 2.83 us | 14.30 us | 16.60 us | 1.87 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-0 | 14.52 us | **3.62 us** | 14.40 us | 63.70 us | 19.33 us | 15.02 us | 55.54 us | 14.25 us | 44.07 us | 1.49 ms | 1.55 ms | 45.62 us | 27.24 us | 29.41 us | 14.81 us | 95.30 us | 108.20 us | 27.07 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-2 | 4.67 us | **1.30 us** | 4.65 us | 33.54 us | 5.94 us | 4.37 us | 41.94 us | 5.65 us | 20.58 us | 955.25 us | 1.03 ms | 27.51 us | 10.88 us | 11.12 us | 5.48 us | 28.70 us | 33.20 us | 15.35 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-3 | 14.42 us | **3.64 us** | 14.17 us | 64.67 us | 19.32 us | 15.08 us | 56.34 us | 14.58 us | 46.34 us | 1.58 ms | 1.50 ms | 46.10 us | 27.64 us | 30.18 us | 14.79 us | 92.60 us | 108.50 us | 26.73 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-spend-4 | 14.38 us | **3.77 us** | 14.26 us | 63.77 us | 19.29 us | 15.08 us | 57.08 us | 14.10 us | 47.45 us | 1.51 ms | 1.62 ms | 44.89 us | 27.92 us | 28.16 us | 14.93 us | 94.00 us | 108.10 us | 26.85 ms |
| 7aad9d758bb8ba5a1a6db2c040863a6fb95a6d48e28f9d0013f00c3c0a9618f8-withdraw-0 | 847.43 us | **581.02 us** | 787.68 us | 1.67 ms | 1.20 ms | 760.66 us | 597.18 us | 837.45 us | 1.57 ms | 33.53 ms | 35.55 ms | 3.63 ms | 1.34 ms | 1.42 ms | 974.50 us | 4.81 ms | 5.75 ms | 404.18 ms |
| 81af9388c7fb7f1a557c802069ab2f8cae1b441dc46e3755d98e10c825a672f4-spend-0 | 18.37 us | **9.39 us** | 17.78 us | 131.16 us | 20.12 us | 13.90 us | 39.07 us | 15.65 us | 46.52 us | 1.09 ms | 1.10 ms | 83.65 us | 28.26 us | 27.46 us | 18.26 us | 102.30 us | 110.40 us | 44.58 ms |
| 81af9388c7fb7f1a557c802069ab2f8cae1b441dc46e3755d98e10c825a672f4-withdraw-0 | 352.05 us | 448.44 us | 486.39 us | 736.73 us | 503.36 us | 315.59 us | **297.88 us** | 354.27 us | 610.81 us | 7.54 ms | 7.79 ms | 528.66 us | 483.08 us | 571.62 us | 436.43 us | 2.29 ms | 2.53 ms | 142.95 ms |
| 8524a1608a92eeb70d670b153789a0344de435bf46ffa21720cae67355d70c08-spend-1 | 14.54 us | **3.60 us** | 14.24 us | 68.52 us | 19.08 us | 15.53 us | 34.08 us | 14.35 us | 44.48 us | 1.23 ms | 1.21 ms | 45.59 us | 27.74 us | 28.06 us | 14.58 us | 94.80 us | 109.30 us | 29.02 ms |
| 8524a1608a92eeb70d670b153789a0344de435bf46ffa21720cae67355d70c08-spend-2 | 4.73 us | **1.23 us** | 4.57 us | 36.74 us | 5.89 us | 4.40 us | 29.83 us | 5.30 us | 22.16 us | 681.80 us | 676.64 us | 27.80 us | 10.83 us | 10.74 us | 5.77 us | 30.10 us | 33.50 us | 14.71 ms |
| 8524a1608a92eeb70d670b153789a0344de435bf46ffa21720cae67355d70c08-withdraw-0 | 370.03 us | 419.52 us | 349.04 us | 808.86 us | 528.32 us | 324.90 us | **277.32 us** | 366.25 us | 697.12 us | 14.32 ms | 14.78 ms | 1.41 ms | 643.80 us | 604.67 us | 414.95 us | 2.03 ms | 2.44 ms | 213.33 ms |
| 8864ea90e54f74150e7f58d4680e9b9a0959ace4d7048a942cd7a2adfb0a3e3d-spend-0 | 6.27 us | **2.64 us** | 7.92 us | 26.50 us | 8.14 us | 6.74 us | 18.89 us | 7.16 us | 24.05 us | 700.83 us | 701.37 us | 30.07 us | 13.43 us | 14.11 us | 8.36 us | 43.00 us | 48.90 us | 6.92 ms |
| 8864ea90e54f74150e7f58d4680e9b9a0959ace4d7048a942cd7a2adfb0a3e3d-withdraw-0 | 81.50 us | **37.89 us** | 94.62 us | 209.94 us | 113.79 us | 80.67 us | 74.09 us | 82.94 us | 186.43 us | 3.71 ms | 3.74 ms | 257.49 us | 133.16 us | 132.75 us | 91.40 us | 484.70 us | 595.90 us | 49.50 ms |
| 89553182a5487bd6705877584384095e764058416d9561ebd6ae9b7701ed9b01-spend-0 | 4.65 us | **1.23 us** | 4.62 us | 34.76 us | 6.16 us | 4.41 us | 30.99 us | 5.25 us | 20.41 us | 662.57 us | 700.87 us | 27.23 us | 10.40 us | 10.76 us | 5.59 us | 30.00 us | 34.90 us | 14.88 ms |
| 89553182a5487bd6705877584384095e764058416d9561ebd6ae9b7701ed9b01-spend-1 | 14.31 us | **3.68 us** | 14.18 us | 62.96 us | 19.77 us | 15.32 us | 37.94 us | 14.18 us | 49.40 us | 1.17 ms | 1.19 ms | 45.28 us | 29.49 us | 29.08 us | 14.81 us | 96.60 us | 115.50 us | 27.19 ms |
| 89553182a5487bd6705877584384095e764058416d9561ebd6ae9b7701ed9b01-withdraw-0 | 369.74 us | 401.85 us | 345.86 us | 769.13 us | 528.94 us | 327.74 us | **275.34 us** | 361.24 us | 683.54 us | 15.38 ms | 15.29 ms | 1.44 ms | 572.68 us | 646.82 us | 410.14 us | 2.04 ms | 2.55 ms | 213.45 ms |
| 8d8b269e8998bbc54b0a770089ee9f36bf5a48eff7c1cdc7c92872b928c0d7c8-spend-1 | 292.20 us | 629.65 us | 292.34 us | 714.19 us | 408.93 us | 275.73 us | **252.43 us** | 321.17 us | 554.20 us | 12.92 ms | 12.84 ms | 862.16 us | 488.69 us | 485.22 us | 324.39 us | 1.64 ms | 1.96 ms | 174.86 ms |
| 8d8b269e8998bbc54b0a770089ee9f36bf5a48eff7c1cdc7c92872b928c0d7c8-spend-2 | 5.46 us | **1.55 us** | 5.40 us | 37.28 us | 6.88 us | 5.52 us | 24.81 us | 6.29 us | 22.47 us | 646.62 us | 688.56 us | 10.92 us | 12.27 us | 11.95 us | 5.81 us | 34.30 us | 40.60 us | 14.20 ms |
| 8d8b269e8998bbc54b0a770089ee9f36bf5a48eff7c1cdc7c92872b928c0d7c8-withdraw-0 | 8.46 us | **2.70 us** | 8.56 us | 23.39 us | 10.82 us | 8.48 us | 25.50 us | 9.30 us | 27.91 us | 1.12 ms | 1.07 ms | 15.32 us | 16.64 us | 17.14 us | 10.38 us | 51.80 us | 62.10 us | 6.16 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-0 | 14.49 us | **3.69 us** | 14.10 us | 65.17 us | 19.11 us | 15.04 us | 54.99 us | 14.38 us | 48.19 us | 1.59 ms | 1.53 ms | 46.16 us | 27.63 us | 32.13 us | 15.18 us | 91.40 us | 108.10 us | 26.90 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-1 | 14.89 us | **3.68 us** | 14.18 us | 63.97 us | 18.87 us | 15.16 us | 54.29 us | 14.38 us | 44.38 us | 1.53 ms | 1.51 ms | 45.90 us | 27.62 us | 27.99 us | 14.77 us | 90.30 us | 108.30 us | 26.96 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-2 | 4.67 us | **1.27 us** | 4.74 us | 36.75 us | 6.36 us | 4.45 us | 42.35 us | 5.29 us | 20.27 us | 1.04 ms | 1.02 ms | 27.56 us | 11.29 us | 10.78 us | 5.66 us | 30.80 us | 32.80 us | 14.89 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-spend-3 | 14.42 us | **3.57 us** | 14.40 us | 64.93 us | 18.63 us | 15.05 us | 55.00 us | 14.20 us | 44.89 us | 1.50 ms | 1.49 ms | 46.95 us | 27.36 us | 28.73 us | 14.71 us | 91.90 us | 107.90 us | 27.00 ms |
| 90cb5b2794405aa739fd72c7d9807423a74d5c83bb94c6d22df53b473d7b0f9f-withdraw-0 | 847.28 us | **586.46 us** | 779.85 us | 1.65 ms | 1.22 ms | 741.10 us | 589.40 us | 852.51 us | 1.55 ms | 35.00 ms | 34.19 ms | 3.59 ms | 1.31 ms | 1.55 ms | 965.37 us | 5.08 ms | 5.68 ms | 406.37 ms |
| 9821e1defa09d0e9407e4ce6622ead240125df3df75fba63539c55afd841d6f8-spend-1 | 2.76 us | **475 ns** | 2.45 us | 12.03 us | 2.90 us | 1.86 us | 7.26 us | 3.39 us | 15.57 us | 250.55 us | 279.43 us | 23.43 us | 6.94 us | 6.11 us | 2.79 us | 14.60 us | 16.60 us | 1.85 ms |
| 9b456b77cfc279bd3d80822b553952720e452fddc05c47cac387f1d4f6da6700-spend-1 | 2.77 us | **465 ns** | 2.48 us | 12.00 us | 2.93 us | 1.86 us | 7.24 us | 3.43 us | 14.21 us | 256.57 us | 267.35 us | 25.30 us | 7.06 us | 6.10 us | 2.74 us | 14.20 us | 16.70 us | 1.87 ms |
| 9d61863e3a770cc83ec05bccd87b25c28eba22f423a0a63acbeea17fa23e5499-spend-0 | 17.83 us | **9.02 us** | 18.17 us | 131.37 us | 19.88 us | 14.00 us | 40.02 us | 15.17 us | 49.50 us | 1.14 ms | 1.16 ms | 82.72 us | 26.94 us | 27.67 us | 18.25 us | 95.80 us | 109.10 us | 44.76 ms |
| 9d61863e3a770cc83ec05bccd87b25c28eba22f423a0a63acbeea17fa23e5499-withdraw-0 | 310.54 us | 362.79 us | 402.22 us | 655.26 us | 428.18 us | 266.34 us | **256.74 us** | 266.59 us | 557.63 us | 7.18 ms | 7.33 ms | 448.74 us | 407.37 us | 459.26 us | 380.59 us | 1.82 ms | 2.10 ms | 128.75 ms |
| a640b437d8b74eb832e1eb42b537419ef29ae4a7f027781817810ab3891217cf-spend-0 | 14.40 us | **3.64 us** | 14.47 us | 63.71 us | 19.28 us | 15.12 us | 34.10 us | 14.36 us | 45.23 us | 1.15 ms | 1.15 ms | 45.80 us | 26.85 us | 28.24 us | 14.87 us | 95.30 us | 108.40 us | 29.03 ms |
| a640b437d8b74eb832e1eb42b537419ef29ae4a7f027781817810ab3891217cf-spend-2 | 4.70 us | **1.23 us** | 4.78 us | 37.04 us | 5.97 us | 4.53 us | 26.03 us | 6.05 us | 21.61 us | 704.66 us | 640.07 us | 27.41 us | 10.63 us | 10.63 us | 5.75 us | 29.10 us | 33.20 us | 14.79 ms |
| a640b437d8b74eb832e1eb42b537419ef29ae4a7f027781817810ab3891217cf-withdraw-0 | 373.60 us | 495.95 us | 347.06 us | 782.73 us | 537.29 us | 325.24 us | **272.31 us** | 356.70 us | 708.56 us | 14.26 ms | 14.40 ms | 1.40 ms | 567.73 us | 627.95 us | 415.72 us | 2.03 ms | 2.43 ms | 211.36 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-spend-0 | 4.68 us | **1.25 us** | 4.68 us | 33.27 us | 6.16 us | 4.46 us | 30.80 us | 5.43 us | 20.30 us | 788.93 us | 800.06 us | 28.39 us | 10.59 us | 10.98 us | 5.54 us | 29.50 us | 33.20 us | 14.71 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-spend-1 | 14.35 us | **3.71 us** | 14.36 us | 63.60 us | 19.49 us | 15.20 us | 38.59 us | 14.13 us | 44.78 us | 1.24 ms | 1.25 ms | 45.54 us | 27.41 us | 28.16 us | 14.66 us | 97.30 us | 109.20 us | 27.29 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-spend-3 | 4.73 us | **1.28 us** | 4.74 us | 33.25 us | 6.04 us | 4.48 us | 30.75 us | 5.25 us | 20.54 us | 797.59 us | 773.86 us | 27.58 us | 10.68 us | 10.81 us | 5.52 us | 30.00 us | 33.40 us | 14.68 ms |
| a9a1c75415a0b94d888b9de41a54e1937dfdccb3be31edf48b776d4832aa28b4-withdraw-0 | 476.49 us | 481.99 us | 445.68 us | 995.44 us | 681.85 us | 413.90 us | **343.55 us** | 508.41 us | 876.35 us | 18.20 ms | 19.31 ms | 1.74 ms | 746.65 us | 828.82 us | 510.36 us | 2.70 ms | 3.14 ms | 248.03 ms |
| b045c8789a4d7d250c7971e12d4bd0a7e423015e18489e91b1d42967c0c1aea6-spend-0 | 146.01 us | **38.13 us** | 144.19 us | 268.23 us | 173.77 us | 97.55 us | 81.44 us | 94.24 us | 321.56 us | 4.36 ms | 4.28 ms | 196.44 us | 206.49 us | 214.26 us | 119.85 us | 794.30 us | 886.70 us | FAIL |
| beaa9d1683d7bdde24a920f2561b0b9dbe90b652c18b3e59154cfd222c5f696f-spend-1 | 46.53 us | **16.67 us** | 42.62 us | 95.56 us | 61.77 us | 43.70 us | 53.84 us | 41.24 us | 108.10 us | 2.81 ms | 2.93 ms | 93.19 us | 80.25 us | 79.25 us | 50.54 us | 296.60 us | 326.60 us | 28.10 ms |
| beaa9d1683d7bdde24a920f2561b0b9dbe90b652c18b3e59154cfd222c5f696f-spend-3 | 94.84 us | **34.65 us** | 88.64 us | 185.69 us | 125.14 us | 86.46 us | 86.73 us | 82.08 us | 191.46 us | 6.20 ms | 6.49 ms | 270.92 us | 151.24 us | 152.94 us | 99.46 us | 539.20 us | 615.10 us | 50.48 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-mint-0 | 22.32 us | **12.72 us** | 26.35 us | 123.67 us | 31.00 us | 21.11 us | 49.61 us | 22.70 us | 68.84 us | 1.78 ms | 1.71 ms | 38.78 us | 40.48 us | 41.13 us | 25.66 us | 144.20 us | 159.70 us | 41.33 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-mint-1 | 79.76 us | **49.05 us** | 100.21 us | 252.23 us | 115.34 us | 87.38 us | 99.53 us | 95.81 us | 184.08 us | 6.56 ms | 6.31 ms | 185.34 us | 142.44 us | 162.76 us | 89.32 us | 531.90 us | 624.20 us | 58.42 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-spend-0 | 517.11 us | 1.68 ms | 621.03 us | 1.40 ms | 754.55 us | 514.26 us | **432.00 us** | 569.79 us | 1.20 ms | 31.95 ms | 30.45 ms | 1.23 ms | 876.76 us | 914.40 us | 606.73 us | 3.06 ms | 3.65 ms | 280.16 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-spend-2 | 457.19 us | 1.13 ms | 546.77 us | 1.21 ms | 627.90 us | 472.99 us | **378.77 us** | 476.67 us | 890.62 us | 27.17 ms | 28.98 ms | 1.12 ms | 759.92 us | 741.70 us | 488.23 us | 2.58 ms | 3.14 ms | 252.47 ms |
| c02bca582fd48df4c2fa59247fccb5af4ae236e6e843c8e0a65988e03de16e31-spend-3 | 105.10 us | **59.18 us** | 130.56 us | 299.45 us | 150.55 us | 112.03 us | 119.92 us | 111.50 us | 236.70 us | 8.87 ms | 9.04 ms | 313.74 us | 181.91 us | 183.05 us | 122.08 us | 664.40 us | 788.80 us | 68.56 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-0 | 4.72 us | **1.29 us** | 4.74 us | 33.98 us | 6.07 us | 4.38 us | 35.44 us | 5.25 us | 21.04 us | 841.99 us | 889.01 us | 27.86 us | 10.44 us | 11.58 us | 5.57 us | 28.60 us | 33.50 us | 14.65 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-1 | 4.64 us | **1.25 us** | 4.80 us | 36.49 us | 5.93 us | 4.38 us | 35.38 us | 5.90 us | 20.48 us | 890.22 us | 841.64 us | 27.89 us | 11.55 us | 10.69 us | 5.51 us | 28.40 us | 32.90 us | 14.70 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-2 | 14.82 us | **3.66 us** | 14.24 us | 64.46 us | 19.19 us | 15.20 us | 50.61 us | 14.40 us | 50.51 us | 1.37 ms | 1.30 ms | 46.06 us | 27.01 us | 28.39 us | 14.71 us | 91.70 us | 109.20 us | 26.63 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-spend-4 | 4.74 us | **1.24 us** | 4.72 us | 34.13 us | 6.14 us | 4.41 us | 35.53 us | 5.53 us | 20.29 us | 872.00 us | 841.48 us | 27.80 us | 10.29 us | 10.95 us | 5.50 us | 29.40 us | 33.00 us | 14.68 ms |
| c0e22f7175c8d0cb4e309ecfb533bd6bf47461016dfd16667ac640be355565de-withdraw-0 | 556.06 us | 466.20 us | 529.51 us | 1.17 ms | 812.98 us | 488.74 us | **399.57 us** | 562.71 us | 1.02 ms | 22.27 ms | 24.10 ms | 2.06 ms | 884.23 us | 978.98 us | 598.76 us | 3.02 ms | 3.71 ms | 291.24 ms |
| c6aa9ec93c2e4fe6396240b1fae8ed4a1e5960403af40ae1d52d0753beced05c-spend-2 | 70.41 us | **19.98 us** | 58.49 us | 128.10 us | 94.53 us | 48.38 us | 51.73 us | 54.74 us | 168.74 us | 3.14 ms | 3.35 ms | 106.66 us | 110.27 us | 119.87 us | 56.45 us | 372.50 us | 451.30 us | 49.54 ms |
| c6aa9ec93c2e4fe6396240b1fae8ed4a1e5960403af40ae1d52d0753beced05c-spend-3 | 850.90 us | 1.82 ms | 742.84 us | 1.51 ms | 1.24 ms | 569.95 us | **459.86 us** | 853.04 us | 1.90 ms | 18.52 ms | 18.51 ms | 1.50 ms | 1.56 ms | 1.67 ms | 744.39 us | 4.49 ms | 5.13 ms | 497.93 ms |
| d07abba71f61a3da474a8559df90d5403498c99d3bad640e4e413e97adbf5f45-spend-2 | 21.80 us | **12.20 us** | 22.28 us | 138.48 us | 24.00 us | 16.72 us | 45.47 us | 17.35 us | 57.74 us | 1.29 ms | 1.21 ms | 104.54 us | 31.11 us | 31.69 us | 22.50 us | 117.80 us | 130.50 us | 46.63 ms |
| d07abba71f61a3da474a8559df90d5403498c99d3bad640e4e413e97adbf5f45-withdraw-0 | 18.50 us | **8.83 us** | 18.61 us | 60.25 us | 22.48 us | 15.85 us | 29.76 us | 15.20 us | 48.37 us | 1.13 ms | 1.12 ms | 115.71 us | 28.23 us | 29.05 us | 22.95 us | 101.90 us | 114.30 us | 15.65 ms |
| d07abba71f61a3da474a8559df90d5403498c99d3bad640e4e413e97adbf5f45-withdraw-1 | 336.35 us | 452.07 us | 445.23 us | 701.12 us | 463.96 us | 291.55 us | **275.13 us** | 308.31 us | 580.26 us | 7.23 ms | 7.34 ms | 497.34 us | 443.37 us | 482.50 us | 404.14 us | 2.03 ms | 2.30 ms | 136.54 ms |
| dfcf1fe2a0bca423b0e7260a24922c0437785c894ecb27fef5587c2d4d5f1227-spend-0 | 14.41 us | **3.73 us** | 14.44 us | 64.14 us | 19.14 us | 15.34 us | 35.47 us | 14.40 us | 44.08 us | 1.25 ms | 1.23 ms | 45.82 us | 28.27 us | 28.10 us | 14.61 us | 95.70 us | 107.70 us | 26.94 ms |
| dfcf1fe2a0bca423b0e7260a24922c0437785c894ecb27fef5587c2d4d5f1227-spend-1 | 4.69 us | **1.24 us** | 4.70 us | 34.33 us | 6.07 us | 4.35 us | 28.12 us | 5.41 us | 20.09 us | 666.54 us | 671.22 us | 27.76 us | 10.66 us | 10.93 us | 5.52 us | 30.30 us | 33.00 us | 14.80 ms |
| dfcf1fe2a0bca423b0e7260a24922c0437785c894ecb27fef5587c2d4d5f1227-withdraw-0 | 371.69 us | 444.45 us | 348.82 us | 790.29 us | 543.21 us | 327.15 us | **288.27 us** | 388.19 us | 732.06 us | 15.24 ms | 15.36 ms | 1.44 ms | 610.66 us | 609.23 us | 417.21 us | 2.07 ms | 2.44 ms | 214.30 ms |
| e03d515e7ff1e5754c4545babdecf3ef754e1b787db0f03cfede7e3dc2d6b826-spend-0 | 4.73 us | **1.30 us** | 4.72 us | 36.68 us | 6.00 us | 4.52 us | 27.45 us | 5.25 us | 21.23 us | 725.89 us | 718.70 us | 27.48 us | 10.68 us | 10.78 us | 5.62 us | 30.10 us | 33.10 us | 14.74 ms |
| e03d515e7ff1e5754c4545babdecf3ef754e1b787db0f03cfede7e3dc2d6b826-spend-2 | 14.39 us | **3.76 us** | 14.27 us | 63.11 us | 18.93 us | 15.30 us | 35.41 us | 14.27 us | 44.25 us | 1.26 ms | 1.16 ms | 48.97 us | 27.44 us | 28.01 us | 14.84 us | 101.30 us | 108.50 us | 26.92 ms |
| e03d515e7ff1e5754c4545babdecf3ef754e1b787db0f03cfede7e3dc2d6b826-withdraw-0 | 370.95 us | 457.60 us | 348.91 us | 788.88 us | 535.18 us | 324.80 us | **276.65 us** | 364.55 us | 699.09 us | 14.89 ms | 15.68 ms | 1.40 ms | 577.04 us | 609.40 us | 410.16 us | 2.08 ms | 2.41 ms | 213.12 ms |
| e2fbfa2be7dc3f978d4131f60a99085b888b8b7a2123d41400dc4697d6a84df7-spend-0 | 5.85 us | **2.03 us** | 5.69 us | 19.88 us | 7.95 us | 5.05 us | 25.13 us | 6.50 us | 24.45 us | 666.77 us | 702.69 us | 10.59 us | 13.33 us | 12.89 us | 5.99 us | 37.80 us | 40.60 us | 5.47 ms |
| e2fbfa2be7dc3f978d4131f60a99085b888b8b7a2123d41400dc4697d6a84df7-spend-1 | 264.63 us | 816.55 us | 247.06 us | 561.54 us | 363.37 us | 217.79 us | **193.16 us** | 271.74 us | 574.70 us | 8.81 ms | 8.62 ms | 1.30 ms | 413.27 us | 430.27 us | 269.61 us | 1.44 ms | 1.70 ms | 171.43 ms |
| f401f24221c086d2b5cac02a40dc568b40cdec2acc38326c0204db4958c1e57e-spend-0 | 5.61 us | **1.60 us** | 5.44 us | 33.79 us | 6.88 us | 5.39 us | 26.91 us | 6.76 us | 23.54 us | 674.90 us | 671.14 us | 10.74 us | 11.87 us | 12.24 us | 5.94 us | 34.20 us | 40.60 us | 14.46 ms |
| f401f24221c086d2b5cac02a40dc568b40cdec2acc38326c0204db4958c1e57e-spend-2 | 298.76 us | 567.59 us | 293.42 us | 692.38 us | 415.82 us | 277.21 us | **257.64 us** | 320.29 us | 562.26 us | 12.54 ms | 12.47 ms | 892.06 us | 505.29 us | 526.86 us | 316.28 us | 1.55 ms | 1.97 ms | 175.92 ms |
| f401f24221c086d2b5cac02a40dc568b40cdec2acc38326c0204db4958c1e57e-withdraw-0 | 8.35 us | **2.74 us** | 8.41 us | 23.63 us | 10.77 us | 8.67 us | 27.08 us | 8.55 us | 27.92 us | 1.14 ms | 1.10 ms | 14.83 us | 17.20 us | 17.06 us | 10.46 us | 51.70 us | 62.40 us | 6.18 ms |
| f72cc6d135256d2dcb98b13d5ea222ca234bdae2b3540e446e1331cc50660edd-spend-1 | 14.48 us | **3.61 us** | 14.31 us | 64.14 us | 19.10 us | 15.64 us | 35.38 us | 14.87 us | 44.61 us | 1.24 ms | 1.13 ms | 46.51 us | 27.35 us | 28.18 us | 14.61 us | 90.30 us | 108.80 us | 26.75 ms |
| f72cc6d135256d2dcb98b13d5ea222ca234bdae2b3540e446e1331cc50660edd-spend-2 | 4.67 us | **1.24 us** | 4.67 us | 36.49 us | 6.05 us | 4.36 us | 28.10 us | 5.45 us | 23.18 us | 693.19 us | 661.29 us | 27.65 us | 10.52 us | 11.00 us | 5.53 us | 29.70 us | 33.50 us | 16.11 ms |
| f72cc6d135256d2dcb98b13d5ea222ca234bdae2b3540e446e1331cc50660edd-withdraw-0 | 372.65 us | 422.20 us | 342.08 us | 781.33 us | 544.31 us | 322.70 us | **277.16 us** | 378.20 us | 684.15 us | 15.72 ms | 14.66 ms | 1.41 ms | 611.66 us | 664.02 us | 416.70 us | 1.96 ms | 2.43 ms | 213.42 ms |

---
*Generated by [cardano-plutus-vm-benchmark](https://github.com/blinklabs-io/cardano-plutus-vm-benchmark)*