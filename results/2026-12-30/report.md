# Cardano Plutus VM Benchmark Results

**Date:** 2026-12-30

**Corpus:** Plutus use cases (`plutus_use_cases`): all 89 programs. The per-script tables list every program measured.

## Environment
```
date: 2026-12-30T16:28:54+00:00
kernel: 6.8.0-155-generic
cpu: Intel(R) Core(TM) i7-6700 CPU @ 3.40GHz (x86_64)
cores: 8
memory: 15Gi
corpus: plutus_use_cases (89 of 89 programs, sample all, seed 1; list in corpus.txt)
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

### Summary (geometric mean across all scripts)

*Note: VMs that fail or skip a script are assigned the slowest competitor's time for that script.*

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

#### Script Coverage

| VM | Passed | Failed | Missing | Total |
|---|---|---|---|---|
| Nash UPLC VM (Blood / native) | 89 | 0 | 0 | 89 |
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

| Script | plutus-core CEK (Haskell / GHC) | Scalus CEK (Scala / JVM) | Bean CEK (Java / JVM) | Nash UPLC VM (Blood / native) | Amaru UPLC CEK (Rust) | Aiken UPLC CEK (Rust) | Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | Plutuz CEK (Zig) | Chrysalis CEK (C# / .NET) | Chrysalis CEK (C# / .NET AOT) | Plutigo CEK (Go) | blaze-plutus CEK (TypeScript / Bun JSC) | blaze-plutus CEK (TypeScript / Node V8) | opshin CEK (Python / CPython) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| auction_1-1 | 424.77 us | 229.17 us | 277.69 us | 184.87 us | 191.17 us | 1.80 ms | 6.40 ms | 4.44 ms | 349.83 us | 346.59 us | 352.66 us | **178.22 us** | 1.27 ms | 1.10 ms | 113.84 ms |
| auction_1-2 | 1.21 ms | 724.72 us | 972.41 us | **582.93 us** | 655.02 us | 4.77 ms | 11.93 ms | 10.96 ms | 1.09 ms | 1.28 ms | 1.37 ms | 600.34 us | 3.97 ms | 3.08 ms | 403.15 ms |
| auction_1-3 | 1.35 ms | 713.98 us | 918.75 us | **576.53 us** | 633.91 us | 4.81 ms | 12.18 ms | 11.93 ms | 1.11 ms | 1.25 ms | 1.28 ms | 602.91 us | 3.87 ms | 3.20 ms | 415.14 ms |
| auction_1-4 | 475.45 us | 265.81 us | 345.70 us | 213.20 us | 225.11 us | 1.91 ms | 8.07 ms | 8.27 ms | 417.71 us | 431.19 us | 485.84 us | **206.10 us** | 1.53 ms | 1.39 ms | 134.50 ms |
| auction_2-1 | 420.75 us | 227.43 us | 288.06 us | 194.77 us | 195.23 us | 1.78 ms | 6.23 ms | 6.21 ms | 349.03 us | 350.85 us | 348.95 us | **177.87 us** | 1.23 ms | 1.11 ms | 112.89 ms |
| auction_2-2 | 1.21 ms | 728.80 us | 943.85 us | 610.90 us | 625.93 us | 4.84 ms | 12.00 ms | 11.86 ms | 1.10 ms | 1.29 ms | 1.31 ms | **603.66 us** | 3.93 ms | 3.04 ms | 404.84 ms |
| auction_2-3 | 1.51 ms | 877.19 us | 1.16 ms | **684.56 us** | 751.01 us | 5.34 ms | 14.30 ms | 14.17 ms | 1.33 ms | 1.59 ms | 1.68 ms | 725.90 us | 4.97 ms | 3.85 ms | 508.61 ms |
| auction_2-4 | 1.36 ms | 712.99 us | 943.06 us | **582.02 us** | 633.53 us | 4.84 ms | 12.06 ms | 12.31 ms | 1.07 ms | 1.27 ms | 1.29 ms | 594.72 us | 3.85 ms | 3.10 ms | 408.31 ms |
| auction_2-5 | 475.64 us | 264.77 us | 340.05 us | 210.74 us | 224.52 us | 1.94 ms | 8.10 ms | 8.08 ms | 412.55 us | 420.28 us | 430.37 us | **207.82 us** | 1.53 ms | 1.28 ms | 134.22 ms |
| coop-1 | 387.76 us | 257.35 us | 382.45 us | 196.16 us | **179.18 us** | 1.35 ms | 8.92 ms | 8.82 ms | 375.87 us | 364.79 us | 381.50 us | 199.25 us | 1.82 ms | 1.45 ms | 123.39 ms |
| coop-2 | 1.15 ms | 783.66 us | 1.14 ms | 587.00 us | **526.33 us** | 3.39 ms | 27.37 ms | 28.08 ms | 1.05 ms | 1.21 ms | 1.23 ms | 634.83 us | 5.55 ms | 4.27 ms | 369.45 ms |
| coop-3 | 2.48 ms | 2.19 ms | 3.30 ms | 1.56 ms | **1.36 ms** | 6.86 ms | 35.19 ms | 35.82 ms | 2.86 ms | 3.97 ms | 3.96 ms | 1.73 ms | 15.03 ms | 10.56 ms | 1.20 s |
| coop-4 | 1.38 ms | 976.20 us | 1.45 ms | 710.74 us | **654.71 us** | 3.95 ms | 24.13 ms | 25.19 ms | 1.24 ms | 1.53 ms | 1.65 ms | 782.21 us | 6.59 ms | 5.14 ms | 450.52 ms |
| coop-5 | 830.19 us | 484.85 us | 683.97 us | 385.12 us | **351.10 us** | 2.77 ms | 13.39 ms | 13.85 ms | 644.06 us | 721.38 us | 739.48 us | 372.51 us | 3.11 ms | 2.45 ms | 221.88 ms |
| coop-6 | 911.03 us | 696.43 us | 1.06 ms | 509.23 us | **446.13 us** | 2.58 ms | 25.80 ms | 27.07 ms | 942.20 us | 1.16 ms | 1.09 ms | 564.33 us | 5.11 ms | 3.85 ms | 325.22 ms |
| coop-7 | 520.17 us | 340.53 us | 518.54 us | 289.98 us | **251.62 us** | 1.74 ms | 12.66 ms | 12.92 ms | 506.38 us | 502.04 us | 532.15 us | 281.19 us | 2.58 ms | 1.96 ms | 163.30 ms |
| crowdfunding-success-1 | 512.56 us | 267.41 us | 319.52 us | 220.88 us | 252.37 us | 2.17 ms | 7.46 ms | 7.79 ms | 408.21 us | 394.29 us | 408.95 us | **208.73 us** | 1.57 ms | 1.23 ms | 130.74 ms |
| crowdfunding-success-2 | 518.48 us | 272.97 us | 344.75 us | 217.27 us | 218.45 us | 2.13 ms | 7.31 ms | 7.82 ms | 400.58 us | 419.64 us | 411.69 us | **210.71 us** | 1.55 ms | 1.24 ms | 139.01 ms |
| crowdfunding-success-3 | 516.95 us | 265.59 us | 322.50 us | 215.18 us | 227.23 us | 2.16 ms | 7.26 ms | 7.64 ms | 399.05 us | 413.67 us | 412.38 us | **208.59 us** | 1.50 ms | 1.26 ms | 135.00 ms |
| currency-1 | 524.98 us | 303.65 us | 380.51 us | 244.34 us | 255.80 us | 2.20 ms | 6.03 ms | 6.13 ms | 445.17 us | 497.05 us | 535.51 us | **242.89 us** | 1.86 ms | 1.37 ms | 167.07 ms |
| escrow-redeem_1-1 | 758.14 us | 412.10 us | 549.77 us | 331.80 us | 338.95 us | 3.09 ms | 9.36 ms | 9.31 ms | 605.18 us | 711.85 us | 706.97 us | **330.39 us** | 2.44 ms | 1.97 ms | 221.08 ms |
| escrow-redeem_1-2 | 744.38 us | 412.47 us | 520.03 us | 339.49 us | **331.45 us** | 2.93 ms | 9.25 ms | 9.52 ms | 609.69 us | 715.72 us | 708.43 us | 342.75 us | 2.42 ms | 1.98 ms | 220.59 ms |
| escrow-redeem_2-1 | 797.04 us | 453.12 us | 602.41 us | **364.13 us** | 379.82 us | 3.10 ms | 10.36 ms | 10.87 ms | 674.15 us | 770.54 us | 809.60 us | 381.81 us | 2.75 ms | 2.14 ms | 249.73 ms |
| escrow-redeem_2-2 | 809.36 us | 463.78 us | 611.96 us | 379.28 us | 372.96 us | 3.12 ms | 10.44 ms | 11.17 ms | 705.51 us | 771.57 us | 843.56 us | **367.26 us** | 2.75 ms | 2.14 ms | 250.06 ms |
| escrow-redeem_2-3 | 800.98 us | 449.33 us | 605.26 us | **359.75 us** | 385.69 us | 3.11 ms | 10.40 ms | 11.14 ms | 669.80 us | 777.42 us | 805.26 us | 374.07 us | 2.83 ms | 2.13 ms | 249.32 ms |
| escrow-refund-1 | 561.96 us | 267.11 us | 283.52 us | 223.64 us | 207.94 us | 2.52 ms | 5.71 ms | 5.97 ms | 384.73 us | 382.56 us | 376.98 us | **192.58 us** | 1.35 ms | 1.06 ms | 120.72 ms |
| future-increase-margin-1 | 546.86 us | 306.43 us | 398.15 us | 261.69 us | 252.05 us | 2.22 ms | 6.15 ms | 6.46 ms | 448.25 us | 516.51 us | 532.53 us | **246.80 us** | 1.81 ms | 1.37 ms | 166.28 ms |
| future-increase-margin-2 | 919.04 us | 561.39 us | 767.89 us | **440.19 us** | 458.60 us | 3.42 ms | 12.74 ms | 13.48 ms | 821.11 us | 996.56 us | 1.05 ms | 458.78 us | 3.54 ms | 2.70 ms | 327.62 ms |
| future-increase-margin-3 | 921.54 us | 571.95 us | 785.66 us | **437.24 us** | 459.43 us | 3.43 ms | 12.61 ms | 13.34 ms | 836.35 us | 1.02 ms | 1.04 ms | 457.68 us | 3.58 ms | 2.70 ms | 329.59 ms |
| future-increase-margin-4 | 1.40 ms | 685.12 us | 794.27 us | **548.85 us** | 592.60 us | 5.34 ms | 11.28 ms | 11.77 ms | 1.01 ms | 1.17 ms | 1.14 ms | 551.46 us | 3.76 ms | 2.80 ms | 342.60 ms |
| future-increase-margin-5 | 1.72 ms | 929.56 us | 1.22 ms | **732.18 us** | 841.59 us | 5.91 ms | 14.55 ms | 15.11 ms | 1.61 ms | 1.67 ms | 1.78 ms | 756.75 us | 6.42 ms | 6.51 ms | 480.69 ms |
| future-pay-out-1 | 530.75 us | 303.12 us | 388.89 us | **242.84 us** | 248.02 us | 2.20 ms | 5.74 ms | 6.07 ms | 446.36 us | 504.46 us | 530.78 us | 249.11 us | 1.82 ms | 1.36 ms | 169.59 ms |
| future-pay-out-2 | 919.71 us | 574.57 us | 779.42 us | **438.06 us** | 451.31 us | 3.51 ms | 12.41 ms | 12.77 ms | 820.31 us | 1.06 ms | 1.04 ms | 484.87 us | 3.56 ms | 2.69 ms | 322.90 ms |
| future-pay-out-3 | 930.95 us | 562.58 us | 815.00 us | **438.36 us** | 479.01 us | 3.48 ms | 12.67 ms | 13.00 ms | 820.94 us | 1.01 ms | 1.03 ms | 465.39 us | 3.67 ms | 2.69 ms | 323.07 ms |
| future-pay-out-4 | 1.70 ms | 942.93 us | 1.16 ms | 732.50 us | 840.46 us | 5.86 ms | 14.45 ms | 15.01 ms | 1.60 ms | 1.67 ms | 1.78 ms | **730.30 us** | 6.24 ms | 6.34 ms | 479.72 ms |
| future-settle-early-1 | 526.63 us | 310.44 us | 397.68 us | 250.46 us | 263.99 us | 2.24 ms | 5.97 ms | 6.15 ms | 453.39 us | 525.08 us | 530.95 us | **246.90 us** | 1.83 ms | 1.37 ms | 169.56 ms |
| future-settle-early-2 | 929.66 us | 566.34 us | 798.44 us | 468.91 us | **459.26 us** | 3.44 ms | 12.33 ms | 12.81 ms | 865.96 us | 1.00 ms | 1.04 ms | 471.33 us | 3.58 ms | 2.71 ms | 334.62 ms |
| future-settle-early-3 | 921.67 us | 562.95 us | 750.36 us | **459.14 us** | 465.99 us | 3.45 ms | 12.30 ms | 12.84 ms | 839.83 us | 1.11 ms | 1.04 ms | 465.69 us | 3.73 ms | 2.84 ms | 319.97 ms |
| future-settle-early-4 | 1.51 ms | 803.90 us | 960.96 us | 613.97 us | 657.44 us | 5.41 ms | 12.63 ms | 13.12 ms | 1.27 ms | 1.37 ms | 1.33 ms | **586.58 us** | 5.03 ms | 5.73 ms | 377.63 ms |
| game-sm-success_1-1 | 1.09 ms | 552.47 us | 610.45 us | 429.54 us | 450.66 us | 4.23 ms | 10.14 ms | 10.04 ms | 794.73 us | 830.45 us | 837.66 us | **417.21 us** | 2.94 ms | 2.24 ms | 266.36 ms |
| game-sm-success_1-2 | 405.88 us | 222.47 us | 292.58 us | 179.52 us | 192.71 us | 1.67 ms | 7.02 ms | 7.06 ms | 358.89 us | 356.91 us | 359.68 us | **178.18 us** | 1.54 ms | 1.18 ms | 119.12 ms |
| game-sm-success_1-3 | 1.26 ms | 723.68 us | 994.59 us | **570.16 us** | 620.94 us | 4.72 ms | 13.21 ms | 13.47 ms | 1.10 ms | 1.23 ms | 1.29 ms | 594.67 us | 4.46 ms | 3.33 ms | 399.15 ms |
| game-sm-success_1-4 | 444.79 us | 247.69 us | 342.88 us | **202.09 us** | 214.31 us | 1.75 ms | 7.92 ms | 8.45 ms | 398.20 us | 396.14 us | 401.65 us | 203.93 us | 1.65 ms | 1.34 ms | 132.02 ms |
| game-sm-success_2-1 | 1.07 ms | 547.85 us | 620.88 us | 434.77 us | 437.05 us | 4.13 ms | 9.97 ms | 10.29 ms | 789.33 us | 799.20 us | 849.40 us | **428.29 us** | 2.99 ms | 2.31 ms | 262.76 ms |
| game-sm-success_2-2 | 406.20 us | 227.06 us | 304.88 us | 180.88 us | 192.24 us | 1.70 ms | 6.90 ms | 7.30 ms | 359.50 us | 371.19 us | 360.03 us | **180.03 us** | 1.43 ms | 1.15 ms | 116.22 ms |
| game-sm-success_2-3 | 1.26 ms | 714.77 us | 945.26 us | **592.65 us** | 603.08 us | 4.71 ms | 12.88 ms | 13.40 ms | 1.09 ms | 1.31 ms | 1.26 ms | 596.72 us | 4.49 ms | 3.34 ms | 407.17 ms |
| game-sm-success_2-4 | 440.30 us | 245.70 us | 346.56 us | 210.78 us | 214.68 us | 1.73 ms | 7.82 ms | 8.07 ms | 395.24 us | 408.07 us | 407.12 us | **202.06 us** | 1.70 ms | 1.31 ms | 142.29 ms |
| game-sm-success_2-5 | 1.25 ms | 724.43 us | 956.42 us | 635.62 us | 617.40 us | 4.75 ms | 13.14 ms | 13.10 ms | 1.09 ms | 1.23 ms | 1.27 ms | **584.71 us** | 4.34 ms | 3.31 ms | 402.86 ms |
| game-sm-success_2-6 | 441.71 us | 248.69 us | 334.78 us | 207.90 us | 213.70 us | 1.73 ms | 7.68 ms | 8.20 ms | 399.86 us | 383.71 us | 401.68 us | **202.19 us** | 1.68 ms | 1.40 ms | 132.78 ms |
| guardrail-sorted-large | 661.34 us | 508.24 us | 755.45 us | **332.52 us** | 361.33 us | 2.19 ms | 11.67 ms | 12.76 ms | 618.11 us | 795.54 us | 798.26 us | 427.87 us | 4.53 ms | 2.70 ms | 230.10 ms |
| guardrail-sorted-small | 214.76 us | 127.39 us | 130.76 us | **93.25 us** | 98.52 us | 863.22 us | 1.47 ms | 1.53 ms | 166.30 us | 173.79 us | 180.93 us | 98.58 us | 724.50 us | 542.70 us | 47.71 ms |
| guardrail-unsorted-large | 802.07 us | 657.96 us | 1.02 ms | **443.26 us** | 448.46 us | 2.51 ms | 13.86 ms | 14.35 ms | 772.18 us | 998.52 us | 1.06 ms | 574.99 us | 5.69 ms | 3.56 ms | 314.63 ms |
| guardrail-unsorted-small | 217.74 us | 124.39 us | 126.58 us | **93.36 us** | 99.88 us | 848.66 us | 1.42 ms | 1.47 ms | 165.51 us | 166.01 us | 175.06 us | 99.60 us | 740.10 us | 527.30 us | 46.33 ms |
| multisig-sm-01 | 1.15 ms | 590.08 us | 664.31 us | **459.70 us** | 482.28 us | 4.51 ms | 9.87 ms | 10.14 ms | 852.30 us | 869.68 us | 926.73 us | 459.81 us | 3.16 ms | 2.34 ms | 279.97 ms |
| multisig-sm-02 | 1.15 ms | 564.41 us | 653.21 us | 457.97 us | 463.00 us | 4.43 ms | 9.71 ms | 9.93 ms | 833.77 us | 842.37 us | 860.24 us | **447.43 us** | 3.00 ms | 2.31 ms | 276.61 ms |
| multisig-sm-03 | 1.16 ms | 589.69 us | 629.32 us | 463.44 us | 468.86 us | 4.58 ms | 9.72 ms | 9.88 ms | 841.19 us | 829.27 us | 868.39 us | **449.19 us** | 3.10 ms | 2.60 ms | 279.24 ms |
| multisig-sm-04 | 1.15 ms | 586.82 us | 644.65 us | 462.11 us | 468.26 us | 4.47 ms | 9.73 ms | 10.14 ms | 855.05 us | 863.45 us | 876.82 us | **445.38 us** | 3.09 ms | 2.39 ms | 281.97 ms |
| multisig-sm-05 | 1.31 ms | 688.88 us | 895.37 us | 570.05 us | 586.16 us | 4.85 ms | 10.60 ms | 11.41 ms | 1.04 ms | 1.13 ms | 1.21 ms | **555.55 us** | 3.93 ms | 3.06 ms | 372.72 ms |
| multisig-sm-06 | 1.17 ms | 592.81 us | 645.46 us | 491.89 us | 482.65 us | 4.47 ms | 9.55 ms | 9.94 ms | 853.25 us | 855.90 us | 909.34 us | **455.49 us** | 2.95 ms | 2.33 ms | 280.20 ms |
| multisig-sm-07 | 1.15 ms | 575.74 us | 642.52 us | 480.80 us | 470.61 us | 4.47 ms | 9.72 ms | 9.78 ms | 835.06 us | 838.68 us | 856.83 us | **444.19 us** | 3.00 ms | 2.30 ms | 273.90 ms |
| multisig-sm-08 | 1.16 ms | 581.21 us | 638.29 us | 464.09 us | 479.19 us | 4.44 ms | 9.91 ms | 10.16 ms | 831.12 us | 852.68 us | 886.46 us | **441.68 us** | 2.88 ms | 2.32 ms | 280.27 ms |
| multisig-sm-09 | 1.16 ms | 595.57 us | 632.81 us | 460.87 us | 475.46 us | 4.57 ms | 9.94 ms | 10.20 ms | 847.36 us | 886.81 us | 887.32 us | **445.06 us** | 3.01 ms | 2.34 ms | 280.88 ms |
| multisig-sm-10 | 1.28 ms | 690.00 us | 898.73 us | **549.12 us** | 592.85 us | 4.87 ms | 10.81 ms | 11.70 ms | 1.09 ms | 1.22 ms | 1.23 ms | 560.84 us | 3.86 ms | 3.06 ms | 366.81 ms |
| ping-pong-1 | 961.54 us | 488.60 us | 533.96 us | 388.66 us | 391.54 us | 3.85 ms | 8.31 ms | 8.36 ms | 698.85 us | 813.22 us | 745.73 us | **377.55 us** | 2.48 ms | 1.98 ms | 234.86 ms |
| ping-pong-2 | 969.99 us | 503.51 us | 529.15 us | 389.65 us | 398.65 us | 3.82 ms | 8.23 ms | 8.45 ms | 704.05 us | 706.28 us | 743.51 us | **366.80 us** | 2.45 ms | 1.97 ms | 239.75 ms |
| ping-pong_2-1 | 825.53 us | 380.46 us | 396.89 us | 306.67 us | 292.87 us | 3.67 ms | 6.54 ms | 6.85 ms | 537.42 us | 490.58 us | 535.28 us | **271.05 us** | 1.82 ms | 1.47 ms | 176.27 ms |
| prism-1 | 365.21 us | 201.02 us | 246.82 us | 160.66 us | 169.23 us | 1.51 ms | 5.76 ms | 5.83 ms | 313.94 us | 309.62 us | 308.74 us | **156.16 us** | 1.23 ms | 1.04 ms | 113.10 ms |
| prism-2 | 1.11 ms | 576.75 us | 650.17 us | 451.83 us | 453.42 us | 4.32 ms | 10.85 ms | 10.91 ms | 825.82 us | 861.16 us | 878.19 us | **436.93 us** | 3.11 ms | 2.56 ms | 281.01 ms |
| prism-3 | 646.92 us | 394.21 us | 561.96 us | 331.30 us | 340.82 us | 2.53 ms | 9.45 ms | 9.90 ms | 607.75 us | 697.65 us | 728.30 us | **323.32 us** | 2.57 ms | 2.21 ms | 222.38 ms |
| pubkey-1 | 347.43 us | 187.36 us | 217.15 us | 155.53 us | 155.92 us | 1.60 ms | 5.04 ms | 5.21 ms | 281.90 us | 283.62 us | 264.31 us | **141.68 us** | 1.05 ms | 858.50 us | 91.33 ms |
| stablecoin_1-1 | 2.20 ms | 1.15 ms | 1.36 ms | 860.12 us | 1.05 ms | 6.74 ms | 17.36 ms | 17.13 ms | 1.86 ms | 1.87 ms | 1.98 ms | **821.26 us** | 7.74 ms | 10.67 ms | 482.22 ms |
| stablecoin_1-2 | 403.54 us | 219.44 us | 293.98 us | 190.62 us | 190.73 us | 1.72 ms | 7.01 ms | 7.15 ms | 350.08 us | 359.36 us | 371.53 us | **176.77 us** | 1.40 ms | 1.14 ms | 117.01 ms |
| stablecoin_1-3 | 2.28 ms | 1.26 ms | 1.49 ms | 929.11 us | 1.16 ms | 6.94 ms | 18.67 ms | 18.91 ms | 2.05 ms | 2.26 ms | 2.24 ms | **924.07 us** | 8.60 ms | 10.89 ms | 545.70 ms |
| stablecoin_1-4 | 411.55 us | 230.80 us | 317.86 us | **187.09 us** | 198.45 us | 1.75 ms | 7.27 ms | 7.68 ms | 370.06 us | 361.33 us | 386.20 us | 190.13 us | 1.51 ms | 1.21 ms | 122.29 ms |
| stablecoin_1-5 | 2.60 ms | 1.47 ms | 1.89 ms | **1.08 ms** | 1.43 ms | 7.61 ms | 21.92 ms | 22.19 ms | 2.59 ms | 2.86 ms | 2.86 ms | 1.12 ms | 10.75 ms | 12.37 ms | 682.01 ms |
| stablecoin_1-6 | 464.84 us | 268.37 us | 373.83 us | **212.25 us** | 226.78 us | 1.88 ms | 9.05 ms | 9.30 ms | 433.28 us | 430.40 us | 441.71 us | 213.99 us | 1.89 ms | 1.42 ms | 143.14 ms |
| stablecoin_2-1 | 2.12 ms | 1.14 ms | 1.35 ms | 841.28 us | 1.09 ms | 6.72 ms | 16.70 ms | 17.20 ms | 1.93 ms | 1.89 ms | 2.03 ms | **825.66 us** | 7.35 ms | 9.59 ms | 485.72 ms |
| stablecoin_2-2 | 397.67 us | 221.64 us | 290.39 us | 180.19 us | 193.13 us | 1.63 ms | 6.92 ms | 7.21 ms | 354.46 us | 343.77 us | 354.86 us | **179.45 us** | 1.49 ms | 1.13 ms | 115.21 ms |
| stablecoin_2-3 | 2.32 ms | 1.26 ms | 1.59 ms | 932.25 us | 1.17 ms | 6.94 ms | 18.36 ms | 18.50 ms | 2.07 ms | 2.15 ms | 2.33 ms | **912.38 us** | 8.10 ms | 10.45 ms | 542.73 ms |
| stablecoin_2-4 | 415.07 us | 229.88 us | 304.90 us | 198.29 us | 195.69 us | 1.69 ms | 7.29 ms | 8.02 ms | 366.14 us | 405.69 us | 377.22 us | **184.89 us** | 1.54 ms | 1.19 ms | 120.62 ms |
| token-account-1 | 477.31 us | 254.62 us | 306.76 us | 213.52 us | 213.67 us | 2.05 ms | 5.07 ms | 5.28 ms | 384.44 us | 410.57 us | 414.87 us | **204.26 us** | 1.43 ms | 1.12 ms | 130.35 ms |
| token-account-2 | 595.41 us | 355.67 us | 509.74 us | **282.83 us** | 295.52 us | 2.32 ms | 8.00 ms | 8.45 ms | 537.12 us | 637.54 us | 650.84 us | 295.10 us | 2.30 ms | 1.73 ms | 207.81 ms |
| uniswap-1 | 655.71 us | 409.48 us | 605.41 us | **335.43 us** | 358.62 us | 2.66 ms | 7.77 ms | 8.22 ms | 635.75 us | 841.39 us | 828.66 us | 355.38 us | 2.77 ms | 2.05 ms | 266.17 ms |
| uniswap-2 | 514.06 us | 280.20 us | 357.56 us | 240.56 us | 235.78 us | 2.14 ms | 6.70 ms | 7.03 ms | 423.53 us | 451.82 us | 486.74 us | **232.50 us** | 1.85 ms | 1.30 ms | 146.94 ms |
| uniswap-3 | 2.76 ms | 1.61 ms | 2.27 ms | **1.21 ms** | 1.38 ms | 7.76 ms | 25.77 ms | 26.24 ms | 2.66 ms | 3.10 ms | 3.15 ms | 1.43 ms | 10.89 ms | 8.66 ms | 938.80 ms |
| uniswap-4 | 559.83 us | 341.51 us | 481.88 us | **271.00 us** | 286.24 us | 2.06 ms | 11.67 ms | 12.38 ms | 528.83 us | 606.34 us | 571.91 us | 274.03 us | 2.32 ms | 1.85 ms | 179.73 ms |
| uniswap-5 | 2.07 ms | 1.17 ms | 1.63 ms | **916.73 us** | 978.16 us | 6.61 ms | 21.80 ms | 22.31 ms | 1.76 ms | 1.99 ms | 2.13 ms | 1.01 ms | 8.00 ms | 6.03 ms | 625.24 ms |
| uniswap-6 | 542.23 us | 328.00 us | 448.51 us | **257.56 us** | 288.40 us | 2.04 ms | 11.14 ms | 11.71 ms | 518.60 us | 594.56 us | 558.87 us | 269.16 us | 2.15 ms | 1.78 ms | 177.48 ms |
| vesting-1 | 752.84 us | 419.28 us | 525.83 us | **334.38 us** | 353.21 us | 3.09 ms | 7.94 ms | 8.03 ms | 610.97 us | 687.67 us | 737.76 us | 342.33 us | 2.38 ms | 1.87 ms | 229.07 ms |

## Eval tier: evaluate a decoded program

The program is decoded before timing; each iteration evaluates it. JIT VMs compile before timing too.

### Summary (geometric mean across all scripts)

*Note: VMs that fail or skip a script are assigned the slowest competitor's time for that script.*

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

#### Script Coverage

| VM | Passed | Failed | Missing | Total |
|---|---|---|---|---|
| llvm-uplc post-JIT execution (C++ / LLVM) | 89 | 0 | 0 | 89 |
| Nash UPLC VM (Blood / native) | 89 | 0 | 0 | 89 |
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
| Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | 89 | 0 | 0 | 89 |
| Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | 89 | 0 | 0 | 89 |
| opshin CEK (Python / CPython) | 89 | 0 | 0 | 89 |

### Per-Script Results

| Script | plutus-core CEK (Haskell / GHC) | Scalus UPLC→JVM JIT (Scala / JVM) | Scalus CEK (Scala / JVM) | Julc CEK (Java / GraalVM) | Bean CEK (Java / JVM) | Nash UPLC VM (Blood / native) | llvm-uplc post-JIT execution (C++ / LLVM) | Amaru UPLC CEK (Rust) | Aiken UPLC CEK (Rust) | Harmonic Labs plutus-machine CEK (TypeScript / Bun JSC) | Harmonic Labs plutus-machine CEK (TypeScript / Bun AOT) | Plutuz CEK (Zig) | Chrysalis CEK (C# / .NET) | Chrysalis CEK (C# / .NET AOT) | Plutigo CEK (Go) | blaze-plutus CEK (TypeScript / Bun JSC) | blaze-plutus CEK (TypeScript / Node V8) | opshin CEK (Python / CPython) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| auction_1-1 | 145.77 us | **64.76 us** | 124.62 us | 266.45 us | 189.86 us | 100.15 us | 76.04 us | 121.60 us | 385.90 us | 5.42 ms | 5.34 ms | 234.22 us | 231.57 us | 242.26 us | 114.10 us | 829.30 us | 940.70 us | 103.17 ms |
| auction_1-2 | 513.61 us | 1.39 ms | 453.33 us | 847.95 us | 748.04 us | 382.71 us | **288.21 us** | 447.04 us | 1.45 ms | 10.22 ms | 9.86 ms | 774.27 us | 928.79 us | 1.01 ms | 449.86 us | 2.74 ms | 2.81 ms | 376.44 ms |
| auction_1-3 | 492.90 us | 964.89 us | 442.30 us | 824.31 us | 747.58 us | 358.48 us | **286.87 us** | 444.31 us | 1.43 ms | 10.25 ms | 10.36 ms | 753.35 us | 998.19 us | 998.47 us | 439.50 us | 2.80 ms | 2.75 ms | 367.81 ms |
| auction_1-4 | 184.42 us | **46.98 us** | 157.85 us | 315.61 us | 237.16 us | 122.46 us | 94.19 us | 150.55 us | 473.60 us | 7.41 ms | 7.23 ms | 287.59 us | 294.75 us | 297.38 us | 146.10 us | 1.04 ms | 1.16 ms | 121.13 ms |
| auction_2-1 | 148.32 us | **40.73 us** | 124.25 us | 247.80 us | 188.70 us | 97.13 us | 77.00 us | 127.31 us | 378.74 us | 5.49 ms | 5.41 ms | 224.64 us | 229.52 us | 242.48 us | 117.89 us | 823.10 us | 911.00 us | 97.37 ms |
| auction_2-2 | 498.04 us | 1.31 ms | 457.66 us | 875.51 us | 790.27 us | 368.82 us | **301.16 us** | 437.94 us | 1.45 ms | 10.26 ms | 10.20 ms | 790.71 us | 911.97 us | 1.03 ms | 447.61 us | 2.90 ms | 2.85 ms | 375.11 ms |
| auction_2-3 | 631.64 us | 1.31 ms | 581.93 us | 1.07 ms | 944.82 us | 477.61 us | **373.07 us** | 577.90 us | 1.85 ms | 12.75 ms | 12.76 ms | 1.02 ms | 1.28 ms | 1.33 ms | 573.80 us | 3.87 ms | 3.52 ms | 477.58 ms |
| auction_2-4 | 498.83 us | 1.01 ms | 450.90 us | 849.58 us | 707.40 us | 351.07 us | **283.13 us** | 440.77 us | 1.42 ms | 10.55 ms | 10.41 ms | 747.58 us | 937.31 us | 1.04 ms | 435.43 us | 2.93 ms | 2.70 ms | 371.04 ms |
| auction_2-5 | 185.07 us | **46.35 us** | 158.91 us | 313.06 us | 248.03 us | 122.87 us | 98.03 us | 150.79 us | 473.04 us | 7.45 ms | 7.59 ms | 287.68 us | 303.27 us | 310.13 us | 144.79 us | 1.02 ms | 1.12 ms | 121.22 ms |
| coop-1 | 191.59 us | **44.68 us** | 194.95 us | FAIL | 255.06 us | 137.55 us | 96.12 us | 125.71 us | 423.07 us | 8.63 ms | 9.00 ms | 293.10 us | 307.20 us | 292.00 us | 154.91 us | 1.09 ms | 1.37 ms | 114.20 ms |
| coop-2 | 623.52 us | **168.29 us** | 613.92 us | FAIL | 850.63 us | 432.94 us | 303.89 us | 399.36 us | 1.34 ms | 28.81 ms | 29.84 ms | 872.26 us | 909.17 us | 935.56 us | 502.77 us | 3.37 ms | 3.95 ms | 344.65 ms |
| coop-3 | 1.66 ms | **766.15 us** | 2.04 ms | FAIL | 3.02 ms | 1.36 ms | 989.11 us | 1.24 ms | 4.84 ms | 36.60 ms | 37.97 ms | 2.64 ms | 3.09 ms | 3.31 ms | 1.61 ms | 10.83 ms | 10.00 ms | 1.20 s |
| coop-4 | 784.19 us | **260.01 us** | 827.61 us | FAIL | 1.07 ms | 573.33 us | 406.01 us | 505.46 us | 1.83 ms | 24.07 ms | 24.52 ms | 1.04 ms | 1.19 ms | 1.20 ms | 627.25 us | 4.53 ms | 4.54 ms | 432.96 ms |
| coop-5 | 350.86 us | **97.14 us** | 337.21 us | FAIL | 469.61 us | 233.57 us | 177.94 us | 216.71 us | 795.39 us | 12.47 ms | 12.37 ms | 452.82 us | 521.66 us | 500.31 us | 265.05 us | 2.03 ms | 2.04 ms | 199.43 ms |
| coop-6 | 570.97 us | **151.52 us** | 590.11 us | FAIL | 825.62 us | 409.42 us | 293.14 us | 375.32 us | 1.23 ms | 27.53 ms | 27.02 ms | 852.07 us | 864.32 us | 822.98 us | 484.63 us | 3.58 ms | 3.63 ms | 311.61 ms |
| coop-7 | 272.04 us | **62.89 us** | 277.94 us | FAIL | 353.93 us | 193.47 us | 136.11 us | 170.66 us | 590.60 us | 12.68 ms | 13.09 ms | 404.92 us | 385.71 us | 393.25 us | 213.34 us | 1.74 ms | 1.73 ms | 154.64 ms |
| crowdfunding-success-1 | 186.06 us | **39.59 us** | 144.31 us | 283.29 us | 213.53 us | 111.50 us | 88.41 us | 131.70 us | 460.59 us | 6.81 ms | 6.80 ms | 254.11 us | 259.52 us | 279.30 us | 135.39 us | 964.20 us | 986.60 us | 113.75 ms |
| crowdfunding-success-2 | 175.25 us | **47.72 us** | 145.72 us | 274.24 us | 217.01 us | 111.82 us | 88.58 us | 129.63 us | 455.35 us | 6.52 ms | 6.83 ms | 256.59 us | 263.41 us | 261.01 us | 135.78 us | 1.06 ms | 982.70 us | 120.78 ms |
| crowdfunding-success-3 | 176.07 us | **40.55 us** | 148.27 us | 284.49 us | 213.37 us | 114.68 us | 89.28 us | 130.13 us | 453.00 us | 6.71 ms | 6.62 ms | 252.16 us | 263.79 us | 266.86 us | 133.82 us | 999.20 us | 981.70 us | 118.73 ms |
| currency-1 | 205.42 us | **81.37 us** | 184.10 us | 333.90 us | 299.21 us | 136.50 us | 121.97 us | 165.88 us | 575.19 us | 5.36 ms | 5.34 ms | 300.21 us | 387.63 us | 395.26 us | 174.00 us | 1.22 ms | 1.12 ms | 148.24 ms |
| escrow-redeem_1-1 | 279.99 us | **106.19 us** | 250.89 us | 447.74 us | 391.46 us | 190.35 us | 154.20 us | 224.76 us | 788.04 us | 8.20 ms | 8.35 ms | 407.54 us | 480.67 us | 503.61 us | 242.28 us | 1.42 ms | 1.55 ms | 199.30 ms |
| escrow-redeem_1-2 | 281.22 us | **118.06 us** | 251.07 us | 477.90 us | 407.75 us | 189.14 us | 153.87 us | 222.76 us | 781.23 us | 8.29 ms | 8.40 ms | 409.00 us | 462.78 us | 507.21 us | 237.55 us | 1.44 ms | 1.58 ms | 198.69 ms |
| escrow-redeem_2-1 | 323.22 us | **115.84 us** | 286.94 us | 513.46 us | 453.79 us | 231.31 us | 185.53 us | 261.21 us | 920.74 us | 9.58 ms | 9.49 ms | 489.04 us | 653.37 us | 586.82 us | 275.18 us | 1.73 ms | 1.81 ms | 225.72 ms |
| escrow-redeem_2-2 | 324.64 us | **134.08 us** | 289.71 us | 510.37 us | 456.62 us | 228.39 us | 178.31 us | 259.12 us | 935.17 us | 9.47 ms | 9.44 ms | 474.41 us | 563.97 us | 615.23 us | 276.80 us | 1.70 ms | 1.80 ms | 226.20 ms |
| escrow-redeem_2-3 | 321.95 us | **130.88 us** | 292.15 us | 526.68 us | 457.32 us | 217.56 us | 177.57 us | 259.65 us | 913.45 us | 9.39 ms | 9.62 ms | 477.79 us | 569.92 us | 604.70 us | 281.24 us | 1.69 ms | 1.80 ms | 227.85 ms |
| escrow-refund-1 | 132.00 us | **34.71 us** | 108.29 us | 243.68 us | 159.67 us | 82.87 us | 70.54 us | 100.40 us | 356.10 us | 4.53 ms | 4.56 ms | 188.17 us | 196.52 us | 197.69 us | 102.19 us | 675.00 us | 733.20 us | 97.98 ms |
| future-increase-margin-1 | 195.79 us | **70.73 us** | 183.04 us | 339.90 us | 308.90 us | 137.73 us | 118.24 us | 166.43 us | 579.66 us | 4.98 ms | 5.23 ms | 299.32 us | 370.50 us | 385.42 us | 173.15 us | 1.13 ms | 1.14 ms | 148.78 ms |
| future-increase-margin-2 | 420.26 us | **173.52 us** | 399.18 us | 667.65 us | 620.27 us | 286.86 us | 230.03 us | 338.55 us | 1.20 ms | 11.60 ms | 11.73 ms | 626.46 us | 810.59 us | 840.74 us | 362.65 us | 2.31 ms | 2.40 ms | 298.85 ms |
| future-increase-margin-3 | 416.13 us | **199.89 us** | 391.53 us | 653.37 us | 621.84 us | 289.37 us | 233.67 us | 345.09 us | 1.20 ms | 11.75 ms | 11.76 ms | 637.82 us | 766.64 us | 808.15 us | 362.02 us | 2.30 ms | 2.37 ms | 299.29 ms |
| future-increase-margin-4 | 381.94 us | 965.17 us | 348.24 us | 727.97 us | 605.84 us | 272.91 us | **232.64 us** | 358.92 us | 1.16 ms | 8.83 ms | 9.17 ms | 618.72 us | 698.31 us | 748.03 us | 350.99 us | 2.09 ms | 2.15 ms | 300.92 ms |
| future-increase-margin-5 | 637.35 us | 1.95 ms | 600.21 us | 1.13 ms | 942.56 us | 492.84 us | **398.32 us** | 607.58 us | 1.81 ms | 12.42 ms | 12.90 ms | 1.21 ms | 1.33 ms | 1.37 ms | 548.76 us | 4.06 ms | 5.63 ms | 448.97 ms |
| future-pay-out-1 | 198.52 us | **65.82 us** | 190.12 us | 335.09 us | 298.40 us | 136.42 us | 112.42 us | 171.53 us | 580.15 us | 5.09 ms | 5.23 ms | 300.28 us | 384.73 us | 400.25 us | 171.83 us | 1.18 ms | 1.13 ms | 147.91 ms |
| future-pay-out-2 | 417.17 us | **194.71 us** | 394.99 us | 671.11 us | 616.60 us | 292.12 us | 242.39 us | 347.26 us | 1.23 ms | 11.35 ms | 11.57 ms | 640.88 us | 784.00 us | 795.31 us | 359.60 us | 2.36 ms | 2.34 ms | 297.94 ms |
| future-pay-out-3 | 424.90 us | **182.75 us** | 394.56 us | 650.41 us | 611.29 us | 308.84 us | 234.93 us | 345.38 us | 1.25 ms | 11.56 ms | 11.90 ms | 625.35 us | 781.94 us | 808.55 us | 364.32 us | 2.40 ms | 2.44 ms | 298.95 ms |
| future-pay-out-4 | 646.38 us | 1.97 ms | 613.34 us | 1.16 ms | 976.51 us | 475.38 us | **407.23 us** | 614.38 us | 1.79 ms | 12.39 ms | 12.59 ms | 1.20 ms | 1.26 ms | 1.33 ms | 557.91 us | 4.14 ms | 5.65 ms | 439.45 ms |
| future-settle-early-1 | 195.80 us | **78.20 us** | 183.94 us | 329.68 us | 290.15 us | 136.23 us | 117.33 us | 166.32 us | 576.98 us | 4.88 ms | 5.19 ms | 300.48 us | 378.68 us | 399.53 us | 173.52 us | 1.20 ms | 1.13 ms | 147.51 ms |
| future-settle-early-2 | 417.85 us | **190.24 us** | 414.69 us | 657.08 us | 621.68 us | 290.32 us | 237.88 us | 342.31 us | 1.21 ms | 11.12 ms | 11.67 ms | 621.51 us | 811.86 us | 827.88 us | 366.23 us | 2.45 ms | 2.36 ms | 298.66 ms |
| future-settle-early-3 | 422.19 us | **203.05 us** | 392.37 us | 671.52 us | 633.82 us | 290.02 us | 232.46 us | 338.76 us | 1.21 ms | 11.36 ms | 11.64 ms | 621.68 us | 804.60 us | 845.47 us | 363.66 us | 2.44 ms | 2.34 ms | 299.76 ms |
| future-settle-early-4 | 499.31 us | 1.84 ms | 467.94 us | 886.61 us | 729.95 us | 341.70 us | **338.54 us** | 447.37 us | 1.39 ms | 10.31 ms | 10.41 ms | 871.45 us | 971.30 us | 992.13 us | 391.59 us | 3.21 ms | 4.78 ms | 333.40 ms |
| game-sm-success_1-1 | 318.14 us | 523.46 us | 305.44 us | 546.31 us | 443.64 us | 213.33 us | **183.37 us** | 266.83 us | 878.55 us | 8.31 ms | 8.33 ms | 494.44 us | 527.86 us | 561.76 us | 274.32 us | 1.69 ms | 1.70 ms | 228.13 ms |
| game-sm-success_1-2 | 159.67 us | **39.05 us** | 138.63 us | 266.10 us | 210.05 us | 106.28 us | 79.27 us | 129.51 us | 423.46 us | 6.21 ms | 6.26 ms | 245.42 us | 267.60 us | 256.92 us | 125.84 us | 844.80 us | 969.40 us | 103.80 ms |
| game-sm-success_1-3 | 485.37 us | 874.67 us | 472.08 us | 809.09 us | 755.35 us | 346.97 us | **305.74 us** | 436.52 us | 1.42 ms | 11.17 ms | 11.18 ms | 799.12 us | 914.90 us | 993.49 us | 439.70 us | 2.71 ms | 2.75 ms | 364.00 ms |
| game-sm-success_1-4 | 188.10 us | **42.85 us** | 162.25 us | 302.15 us | 249.63 us | 130.98 us | 91.88 us | 150.89 us | 476.09 us | 7.47 ms | 7.65 ms | 288.21 us | 306.26 us | 298.27 us | 144.50 us | 1.03 ms | 1.13 ms | 119.36 ms |
| game-sm-success_2-1 | 318.21 us | 537.84 us | 294.90 us | 553.98 us | 447.35 us | 211.92 us | **178.68 us** | 263.04 us | 874.29 us | 7.86 ms | 8.36 ms | 483.53 us | 552.47 us | 568.38 us | 272.61 us | 1.63 ms | 1.70 ms | 227.96 ms |
| game-sm-success_2-2 | 162.65 us | **38.25 us** | 140.44 us | 264.07 us | 215.68 us | 115.47 us | 80.70 us | 130.91 us | 414.27 us | 6.19 ms | 6.77 ms | 246.29 us | 257.49 us | 257.82 us | 127.67 us | 886.30 us | 967.70 us | 105.97 ms |
| game-sm-success_2-3 | 498.69 us | 871.09 us | 449.04 us | 858.55 us | 754.58 us | 364.67 us | **285.05 us** | 451.74 us | 1.41 ms | 11.07 ms | 11.62 ms | 773.32 us | 900.52 us | 979.45 us | 443.95 us | 2.74 ms | 2.72 ms | 367.13 ms |
| game-sm-success_2-4 | 188.86 us | **41.37 us** | 168.11 us | 297.76 us | 242.90 us | 123.86 us | 91.81 us | 155.11 us | 471.93 us | 7.25 ms | 7.84 ms | 285.86 us | 291.32 us | 308.80 us | 144.63 us | 1.04 ms | 1.13 ms | 118.31 ms |
| game-sm-success_2-5 | 494.59 us | 894.71 us | 460.94 us | 845.86 us | 765.21 us | 350.01 us | **284.68 us** | 433.90 us | 1.41 ms | 11.22 ms | 11.27 ms | 772.11 us | 894.81 us | 970.80 us | 440.33 us | 2.77 ms | 2.71 ms | 359.09 ms |
| game-sm-success_2-6 | 188.71 us | **44.03 us** | 160.13 us | 311.11 us | 238.87 us | 123.64 us | 100.25 us | 151.36 us | 486.96 us | 7.66 ms | 7.74 ms | 288.78 us | 302.69 us | 298.24 us | 144.87 us | 1.04 ms | 1.13 ms | 118.61 ms |
| guardrail-sorted-large | 351.23 us | 246.88 us | 404.61 us | FAIL | 563.37 us | **234.54 us** | 314.84 us | 241.83 us | 868.29 us | 11.12 ms | 12.15 ms | 469.35 us | 621.17 us | 646.44 us | 302.28 us | 2.33 ms | 2.21 ms | 223.27 ms |
| guardrail-sorted-small | 58.88 us | 89.00 us | 81.74 us | FAIL | 93.14 us | 39.18 us | **27.16 us** | 47.70 us | 173.93 us | 817.31 us | 838.80 us | 83.17 us | 89.04 us | 99.07 us | 52.93 us | 393.20 us | 383.60 us | 37.98 ms |
| guardrail-unsorted-large | 488.35 us | **322.58 us** | 589.68 us | FAIL | 780.87 us | 348.94 us | 384.38 us | 337.60 us | 1.18 ms | 12.45 ms | 13.41 ms | 650.20 us | 881.85 us | 917.48 us | 440.05 us | 3.43 ms | 3.06 ms | 312.75 ms |
| guardrail-unsorted-small | 56.91 us | 86.52 us | 80.46 us | FAIL | 87.87 us | 37.25 us | **26.20 us** | 45.72 us | 166.74 us | 783.88 us | 830.16 us | 80.81 us | 86.39 us | 94.58 us | 51.31 us | 398.90 us | 374.00 us | 37.28 ms |
| multisig-sm-01 | 324.03 us | 596.48 us | 301.39 us | 594.60 us | 462.80 us | 216.89 us | **196.44 us** | 284.85 us | 934.32 us | 7.70 ms | 7.97 ms | 512.84 us | 578.59 us | 653.87 us | 296.23 us | 1.63 ms | 1.82 ms | 238.29 ms |
| multisig-sm-02 | 322.66 us | 949.15 us | 291.17 us | 549.74 us | 439.42 us | 233.55 us | **184.18 us** | 277.25 us | 881.45 us | 7.66 ms | 7.68 ms | 489.98 us | 558.95 us | 582.71 us | 301.56 us | 1.59 ms | 1.70 ms | 231.01 ms |
| multisig-sm-03 | 318.93 us | 878.58 us | 296.21 us | 558.30 us | 463.21 us | 238.53 us | **189.25 us** | 279.37 us | 900.28 us | 7.86 ms | 7.86 ms | 496.68 us | 546.52 us | 598.53 us | 286.17 us | 1.64 ms | 1.98 ms | 233.39 ms |
| multisig-sm-04 | 323.27 us | 816.35 us | 307.54 us | 586.65 us | 465.56 us | 222.95 us | **186.76 us** | 284.54 us | 893.08 us | 7.89 ms | 8.18 ms | 494.23 us | 559.37 us | 593.51 us | 291.06 us | 1.73 ms | 1.83 ms | 236.67 ms |
| multisig-sm-05 | 445.49 us | 1.16 ms | 407.13 us | 768.24 us | 652.22 us | 312.08 us | **255.80 us** | 410.95 us | 1.29 ms | 9.25 ms | 9.76 ms | 700.47 us | 820.41 us | 872.96 us | 392.72 us | 2.39 ms | 2.42 ms | 331.15 ms |
| multisig-sm-06 | 324.47 us | 708.53 us | 299.19 us | 567.57 us | 471.53 us | 221.70 us | **184.45 us** | 286.10 us | 937.48 us | 7.74 ms | 7.96 ms | 505.96 us | 571.36 us | 605.28 us | 289.31 us | 1.63 ms | 1.74 ms | 238.80 ms |
| multisig-sm-07 | 315.91 us | 856.25 us | 292.60 us | 570.80 us | 453.63 us | 214.05 us | **185.07 us** | 282.00 us | 886.99 us | 7.65 ms | 7.90 ms | 503.12 us | 528.04 us | 620.70 us | 284.04 us | 1.75 ms | 1.69 ms | 231.58 ms |
| multisig-sm-08 | 329.82 us | 830.63 us | 294.70 us | 557.12 us | 449.99 us | 214.81 us | **187.32 us** | 281.54 us | 893.77 us | 7.60 ms | 7.95 ms | 505.34 us | 564.73 us | 621.27 us | 284.63 us | 1.78 ms | 1.70 ms | 239.96 ms |
| multisig-sm-09 | 324.65 us | 930.18 us | 299.04 us | 587.17 us | 451.77 us | 216.76 us | **187.80 us** | 279.53 us | 914.05 us | 7.69 ms | 8.03 ms | 499.43 us | 565.10 us | 587.66 us | 292.38 us | 1.69 ms | 1.71 ms | 239.74 ms |
| multisig-sm-10 | 435.67 us | 1.22 ms | 403.43 us | 770.31 us | 623.93 us | 314.37 us | **279.40 us** | 401.33 us | 1.29 ms | 9.22 ms | 9.99 ms | 697.91 us | 824.08 us | 877.12 us | 392.18 us | 2.34 ms | 2.39 ms | 324.40 ms |
| ping-pong-1 | 272.84 us | 438.94 us | 249.41 us | 469.58 us | 398.77 us | 183.76 us | **156.24 us** | 225.57 us | 794.56 us | 6.49 ms | 6.74 ms | 416.24 us | 471.47 us | 507.69 us | 235.59 us | 1.41 ms | 1.45 ms | 202.00 ms |
| ping-pong-2 | 264.96 us | 376.42 us | 257.51 us | 483.19 us | 379.27 us | 180.65 us | **155.81 us** | 227.27 us | 754.06 us | 6.56 ms | 6.70 ms | 413.66 us | 450.24 us | 481.44 us | 240.54 us | 1.52 ms | 1.44 ms | 199.43 ms |
| ping-pong_2-1 | 164.29 us | 115.57 us | 142.81 us | 319.25 us | 221.72 us | 111.54 us | **97.95 us** | 138.46 us | 466.22 us | 5.21 ms | 5.07 ms | 244.93 us | 268.84 us | 281.05 us | 138.31 us | 867.30 us | 913.80 us | 134.39 ms |
| prism-1 | 134.33 us | **32.08 us** | 124.55 us | 227.81 us | 180.84 us | 99.19 us | 67.13 us | 108.85 us | 341.35 us | 5.21 ms | 5.39 ms | 210.29 us | 211.50 us | 220.73 us | 105.61 us | 732.40 us | 814.70 us | 88.50 ms |
| prism-2 | 335.78 us | 532.27 us | 319.53 us | 567.93 us | 475.98 us | 233.37 us | **187.81 us** | 285.01 us | 891.76 us | 9.02 ms | 9.57 ms | 522.77 us | 586.95 us | 600.16 us | 288.97 us | 1.82 ms | 1.83 ms | 239.35 ms |
| prism-3 | 287.57 us | **131.52 us** | 263.29 us | 483.54 us | 421.42 us | 199.13 us | 170.39 us | 251.81 us | 821.07 us | 8.85 ms | 9.08 ms | 459.92 us | 522.01 us | 541.30 us | 254.51 us | 1.68 ms | 1.67 ms | 205.19 ms |
| pubkey-1 | 117.44 us | **27.33 us** | 109.75 us | 205.01 us | 146.97 us | 76.54 us | 59.68 us | 91.19 us | 298.71 us | 4.62 ms | 4.74 ms | 178.58 us | 182.79 us | 176.96 us | 88.31 us | 622.10 us | 687.10 us | 78.32 ms |
| stablecoin_1-1 | 798.31 us | 2.99 ms | 753.66 us | 1.45 ms | 1.07 ms | 515.89 us | **456.81 us** | 776.79 us | 1.78 ms | 14.84 ms | 14.94 ms | 1.39 ms | 1.46 ms | 1.51 ms | 592.74 us | 4.66 ms | 9.27 ms | 423.65 ms |
| stablecoin_1-2 | 158.65 us | **38.12 us** | 134.82 us | 264.05 us | 213.89 us | 104.37 us | 93.49 us | 127.31 us | 401.18 us | 6.81 ms | 6.71 ms | 243.87 us | 258.37 us | 248.90 us | 123.59 us | 922.40 us | 1.14 ms | 106.09 ms |
| stablecoin_1-3 | 900.55 us | 3.12 ms | 873.00 us | 1.69 ms | 1.26 ms | 582.67 us | **494.82 us** | 880.58 us | 2.04 ms | 15.95 ms | 16.51 ms | 1.60 ms | 1.64 ms | 1.79 ms | 694.71 us | 6.03 ms | 10.52 ms | 487.12 ms |
| stablecoin_1-4 | 169.58 us | **42.59 us** | 144.11 us | 270.82 us | 220.85 us | 110.01 us | 85.10 us | 134.90 us | 427.31 us | 6.70 ms | 7.02 ms | 258.30 us | 260.48 us | 266.06 us | 128.08 us | 891.70 us | 1.04 ms | 108.89 ms |
| stablecoin_1-5 | 1.12 ms | 3.22 ms | 1.07 ms | 2.20 ms | 1.62 ms | 732.90 us | **577.09 us** | 1.18 ms | 2.58 ms | 19.57 ms | 19.99 ms | 2.07 ms | 2.16 ms | 2.22 ms | 919.40 us | 6.93 ms | 11.05 ms | 608.79 ms |
| stablecoin_1-6 | 203.70 us | **46.38 us** | 179.28 us | 321.52 us | 273.63 us | 136.42 us | 105.35 us | 164.49 us | 521.76 us | 8.57 ms | 8.94 ms | 316.86 us | 319.63 us | 325.48 us | 157.73 us | 1.14 ms | 1.25 ms | 129.89 ms |
| stablecoin_2-1 | 792.20 us | 3.18 ms | 748.83 us | 1.45 ms | 1.10 ms | 537.49 us | **454.46 us** | 761.05 us | 1.80 ms | 14.57 ms | 15.12 ms | 1.35 ms | 1.44 ms | 1.47 ms | 598.66 us | 4.64 ms | 8.64 ms | 423.98 ms |
| stablecoin_2-2 | 161.15 us | **38.55 us** | 140.59 us | 270.59 us | 208.56 us | 111.07 us | 81.00 us | 126.85 us | 402.94 us | 6.30 ms | 6.62 ms | 241.28 us | 247.57 us | 248.29 us | 122.91 us | 930.60 us | 950.20 us | 103.22 ms |
| stablecoin_2-3 | 896.83 us | 3.17 ms | 846.48 us | 1.66 ms | 1.25 ms | 617.39 us | **526.56 us** | 890.83 us | 2.04 ms | 15.42 ms | 16.16 ms | 1.61 ms | 1.68 ms | 1.70 ms | 717.21 us | 5.56 ms | 10.23 ms | 478.37 ms |
| stablecoin_2-4 | 169.01 us | **39.51 us** | 145.32 us | 269.87 us | 221.60 us | 113.79 us | 86.50 us | 135.51 us | 422.43 us | 6.88 ms | 7.40 ms | 256.01 us | 259.47 us | 274.71 us | 130.64 us | 1.01 ms | 1.01 ms | 112.91 ms |
| token-account-1 | 153.06 us | **58.05 us** | 141.50 us | 275.47 us | 218.84 us | 104.27 us | 86.50 us | 136.73 us | 438.53 us | 4.33 ms | 4.38 ms | 244.50 us | 287.43 us | 310.03 us | 129.82 us | 880.50 us | 871.20 us | 117.58 ms |
| token-account-2 | 265.82 us | **92.91 us** | 237.45 us | 413.13 us | 376.54 us | 180.60 us | 149.74 us | 213.75 us | 752.05 us | 7.48 ms | 7.65 ms | 396.03 us | 499.15 us | 515.53 us | 229.61 us | 1.58 ms | 1.50 ms | 187.69 ms |
| uniswap-1 | 299.79 us | **117.05 us** | 299.97 us | 515.18 us | 497.64 us | 224.89 us | 178.93 us | 273.28 us | 930.65 us | 6.96 ms | 7.31 ms | 501.69 us | 611.59 us | 670.63 us | 283.07 us | 1.93 ms | 1.82 ms | 250.96 ms |
| uniswap-2 | 178.85 us | **61.75 us** | 162.70 us | 319.45 us | 248.51 us | 121.97 us | 107.31 us | 154.87 us | 482.50 us | 5.93 ms | 5.97 ms | 278.21 us | 356.84 us | 331.17 us | 151.94 us | 1.07 ms | 1.05 ms | 129.53 ms |
| uniswap-3 | 1.32 ms | 1.15 ms | 1.24 ms | 2.07 ms | 2.11 ms | 929.17 us | **652.47 us** | 1.14 ms | 3.48 ms | 23.64 ms | 24.42 ms | 2.26 ms | 2.49 ms | 2.64 ms | 1.27 ms | 8.14 ms | 7.73 ms | 880.71 ms |
| uniswap-4 | 268.24 us | **66.03 us** | 246.72 us | 428.53 us | 358.56 us | 181.31 us | 135.44 us | 211.05 us | 671.01 us | 11.30 ms | 11.71 ms | 412.19 us | 455.26 us | 436.08 us | 211.05 us | 1.60 ms | 1.62 ms | 166.26 ms |
| uniswap-5 | 916.73 us | 933.96 us | 825.03 us | 1.41 ms | 1.33 ms | 612.17 us | **443.53 us** | 761.39 us | 2.25 ms | 20.37 ms | 20.12 ms | 1.36 ms | 1.55 ms | 1.71 ms | 803.46 us | 5.52 ms | 5.29 ms | 575.86 ms |
| uniswap-6 | 253.05 us | **63.69 us** | 228.40 us | 395.68 us | 343.69 us | 179.95 us | 130.30 us | 203.69 us | 644.62 us | 10.85 ms | 10.78 ms | 393.56 us | 438.76 us | 423.33 us | 204.28 us | 1.55 ms | 1.56 ms | 160.94 ms |
| vesting-1 | 281.44 us | 305.53 us | 255.85 us | 450.52 us | 406.76 us | 208.05 us | **163.33 us** | 231.59 us | 792.67 us | 6.84 ms | 6.86 ms | 401.37 us | 489.35 us | 516.61 us | 245.24 us | 1.65 ms | 1.53 ms | 214.13 ms |

---
*Generated by [cardano-plutus-vm-benchmark](https://github.com/blinklabs-io/cardano-plutus-vm-benchmark)*