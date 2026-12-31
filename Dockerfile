# cardano-plutus-vm-benchmark
# Multi-stage Dockerfile: build all VMs, single ubuntu:24.04 runtime
#
# Usage:
#   docker build -t plutus-bench .
#   docker run -v ./results:/results plutus-bench

# Toolchain versions come from pins.env through docker-compose build args; the
# defaults only apply to a bare `docker build`. ARGs declared before the first
# FROM are usable in FROM lines and must be re-declared inside a stage.
ARG DOTNET_VERSION=10.0
ARG AMARU_UPLC_RUST_VERSION=1.97
ARG AIKEN_RUST_VERSION=1.101
ARG GO_VERSION=1.27.5
ARG BUN_VERSION=1.5.0
ARG PYTHON_VERSION=3.14
ARG JDK_VERSION=25
ARG NODE_MAJOR=24
ARG GRADLE_VERSION=9.4.1
ARG BLOOD_VERSION=0.0.24

# =============================================================================
# Build stage: Chrysalis (.NET / BenchmarkDotNet)
# =============================================================================
FROM mcr.microsoft.com/dotnet/sdk:${DOTNET_VERSION} AS build-chrysalis

ARG CHRYSALIS_REPO
ARG CHRYSALIS_SHA

RUN git clone "$CHRYSALIS_REPO" /src \
    && cd /src && (git checkout "$CHRYSALIS_SHA" || (git fetch origin "$CHRYSALIS_SHA" && git checkout "$CHRYSALIS_SHA"))

WORKDIR /src
# Add the eval tier: an Eval benchmark beside DecodeAndEval that evaluates the
# program decoded in [GlobalSetup].
COPY harness/chrysalis/eval-tier.patch /tmp/eval-tier.patch
RUN git apply /tmp/eval-tier.patch
RUN dotnet restore benchmarks/PlutusBench/PlutusBench.csproj
RUN dotnet build -c Release -p:TreatWarningsAsErrors=false benchmarks/PlutusBench/PlutusBench.csproj

# =============================================================================
# Build stage: Aiken UPLC (Rust / Criterion)
# =============================================================================
FROM rust:${AIKEN_RUST_VERSION}-bookworm AS build-aiken

ARG AIKEN_REPO
ARG AIKEN_SHA
ARG CARGO_BUILD_JOBS=2
ENV CARGO_BUILD_JOBS=${CARGO_BUILD_JOBS}

RUN git clone "$AIKEN_REPO" /src/aiken \
    && cd /src/aiken && (git checkout "$AIKEN_SHA" || (git fetch origin "$AIKEN_SHA" && git checkout "$AIKEN_SHA"))

# The harness lockfile extends the pinned upstream dependency set.
COPY harness/aiken /src/bench
WORKDIR /src/bench
RUN cargo build --locked --release --bin aiken-bench \
    && cp target/release/aiken-bench /aiken-bench-bin

# Fail the build if the output is for another architecture than the image
# (a base image tag can resolve to a platform other than the build's).
ARG TARGETARCH
COPY scripts/check-elf-arch.sh /usr/local/bin/check-elf-arch
RUN check-elf-arch "$TARGETARCH" /aiken-bench-bin

# =============================================================================
# Build stage: Amaru UPLC (Rust / Criterion)
# =============================================================================
FROM rust:${AMARU_UPLC_RUST_VERSION}-bookworm AS build-amaru-uplc

ARG CARGO_BUILD_JOBS=2
ENV CARGO_BUILD_JOBS=${CARGO_BUILD_JOBS}

WORKDIR /src
COPY harness/amaru-uplc/Cargo.toml harness/amaru-uplc/Cargo.lock harness/amaru-uplc/rust-toolchain.toml ./
COPY harness/amaru-uplc/use_cases.rs ./
ENV CARGO_PROFILE_RELEASE_LTO=fat \
    CARGO_PROFILE_RELEASE_CODEGEN_UNITS=1
RUN cargo build --locked --release --bench use_cases \
    && bench_bin=$(find /src/target/release -type f -perm /111 -name 'use_cases-*' ! -name '*.d' | head -1) \
    && test -n "$bench_bin" \
    && cp "$bench_bin" /use_cases-bin

# Fail the build if the output is for another architecture than the image
# (a base image tag can resolve to a platform other than the build's).
ARG TARGETARCH
COPY scripts/check-elf-arch.sh /usr/local/bin/check-elf-arch
RUN check-elf-arch "$TARGETARCH" /use_cases-bin

# =============================================================================
# Build stage: Plutigo (Go / testing.B)
# =============================================================================
FROM ghcr.io/blinklabs-io/go:${GO_VERSION}-1 AS build-plutigo

ARG PLUTIGO_REPO
ARG PLUTIGO_SHA

RUN git clone "$PLUTIGO_REPO" /src \
    && cd /src && (git checkout "$PLUTIGO_SHA" || (git fetch origin "$PLUTIGO_SHA" && git checkout "$PLUTIGO_SHA"))

WORKDIR /src
RUN go mod download
RUN CGO_ENABLED=0 go test -c -o /plutigo-bench ./tests/

# Fail the build if the output is for another architecture than the image
# (a base image tag can resolve to a platform other than the build's).
ARG TARGETARCH
COPY scripts/check-elf-arch.sh /usr/local/bin/check-elf-arch
RUN check-elf-arch "$TARGETARCH" /plutigo-bench

# =============================================================================
# Build stage: blaze-plutus (TypeScript / Vitest bench)
# =============================================================================
FROM oven/bun:${BUN_VERSION}-debian AS build-blaze

ARG BLAZE_REPO
ARG BLAZE_SHA

RUN apt-get update && apt-get install -y git && rm -rf /var/lib/apt/lists/*

RUN git clone "$BLAZE_REPO" /src \
    && cd /src && (git checkout "$BLAZE_SHA" || (git fetch origin "$BLAZE_SHA" && git checkout "$BLAZE_SHA"))

WORKDIR /src
# Add the eval tier (PVB_TIER=eval decodes each script before timing) and a
# line reporting which runtime runs the benchmark.
COPY harness/blaze/pvb.patch /tmp/pvb.patch
RUN git apply /tmp/pvb.patch
RUN bun install

# =============================================================================
# Build stage: Harmonic Labs plutus-machine
# =============================================================================
# npm installs exactly what package-lock.json records; the runner runs the
# benchmark on Bun.
FROM node:${NODE_MAJOR}-bookworm AS build-plutus-machine

WORKDIR /src
COPY harness/plutus-machine/package.json harness/plutus-machine/package-lock.json ./
RUN npm ci --omit=dev
COPY harness/plutus-machine/bench.mjs ./bench/bench.mjs
RUN ln -s node_modules/@harmoniclabs/plutus-machine/dist /src/dist

# =============================================================================
# Build stage: Plutuz (Zig)
# =============================================================================
FROM debian:bookworm-slim AS build-plutuz

ARG PLUTUZ_REPO
ARG PLUTUZ_SHA
ARG ZIG_VERSION

RUN apt-get update \
    && apt-get install -y curl xz-utils git \
    && rm -rf /var/lib/apt/lists/*

RUN ARCH="$(uname -m)" \
    && curl -fsSL "https://ziglang.org/download/${ZIG_VERSION}/zig-${ARCH}-linux-${ZIG_VERSION}.tar.xz" \
    | tar -xJ -C /opt \
    && ln -s /opt/zig-${ARCH}-linux-${ZIG_VERSION}/zig /usr/local/bin/zig

RUN git clone "$PLUTUZ_REPO" /src \
    && cd /src && (git checkout "$PLUTUZ_SHA" || (git fetch origin "$PLUTUZ_SHA" && git checkout "$PLUTUZ_SHA"))

WORKDIR /src
# Patch build.zig to install the bench binary (upstream only has a run step)
RUN sed -i '/const run_bench = b.addRunArtifact(bench_exe);/i\    b.installArtifact(bench_exe);' build.zig
# Add the eval tier: PVB_TIER=eval decodes each iteration's program before
# its timer starts.
COPY harness/plutuz/eval-tier.patch /tmp/eval-tier.patch
RUN git apply /tmp/eval-tier.patch
RUN zig build -Doptimize=ReleaseFast

# Fail the build if the output is for another architecture than the image
# (a base image tag can resolve to a platform other than the build's).
ARG TARGETARCH
COPY scripts/check-elf-arch.sh /usr/local/bin/check-elf-arch
RUN check-elf-arch "$TARGETARCH" /src/zig-out/bin/bench

# =============================================================================
# Build stage: opshin-uplc (Python)
# =============================================================================
FROM python:${PYTHON_VERSION}-bookworm AS build-opshin

ARG OPSHIN_REPO
ARG OPSHIN_SHA

RUN apt-get update \
    && apt-get install -y git autoconf automake libtool \
    && rm -rf /var/lib/apt/lists/*

RUN git clone "$OPSHIN_REPO" /src \
    && cd /src && (git checkout "$OPSHIN_SHA" || (git fetch origin "$OPSHIN_SHA" && git checkout "$OPSHIN_SHA"))

# Build secp256k1 from source (script uses sudo, but we're root in Docker)
RUN apt-get update && apt-get install -y sudo && rm -rf /var/lib/apt/lists/* \
    && cd /src && bash install_secp256k1.sh

WORKDIR /src
# cbor2 6 removed CBORDecodeValueError, which cbor2pure (via pycardano) imports
RUN pip install --no-cache-dir . "cbor2<6"

# Fail the build if the output is for another architecture than the image
# (a base image tag can resolve to a platform other than the build's). The
# runtime stage copies this Python as well as the library.
ARG TARGETARCH
COPY scripts/check-elf-arch.sh /usr/local/bin/check-elf-arch
RUN check-elf-arch "$TARGETARCH" /usr/local/bin/python3 /usr/local/lib/libsecp256k1.so

# =============================================================================
# Build stage: Scalus (Scala / JVM / JMH)
# =============================================================================
FROM eclipse-temurin:${JDK_VERSION}-jdk-noble AS build-scalus

ARG SCALUS_REPO
ARG SCALUS_SHA

RUN apt-get update \
    && apt-get install -y git curl \
    && rm -rf /var/lib/apt/lists/*

# Install sbt
RUN curl -fsSL "https://github.com/sbt/sbt/releases/download/v1.10.11/sbt-1.10.11.tgz" \
    | tar -xz -C /opt \
    && ln -s /opt/sbt/bin/sbt /usr/local/bin/sbt

RUN git clone "$SCALUS_REPO" /src \
    && cd /src && (git checkout "$SCALUS_SHA" || (git fetch origin "$SCALUS_SHA" && git checkout "$SCALUS_SHA"))

WORKDIR /src

# Pre-compile JMH benchmarks (this downloads deps + compiles everything)
RUN sbt bench/Jmh/compile

# =============================================================================
# Build stage: Julc (Java / GraalVM / JMH)
# =============================================================================
FROM debian:bookworm-slim AS build-julc

ARG JULC_REPO
ARG JULC_SHA
ARG JDK_SDK_VERSION

RUN apt-get update \
    && apt-get install -y curl git zip unzip \
    && rm -rf /var/lib/apt/lists/*

# Install GraalVM JDK 25 via SDKMAN (required for Java 25 source)
RUN curl -s "https://get.sdkman.io" | bash \
    && bash -c "source /root/.sdkman/bin/sdkman-init.sh \
    && sdk install java ${JDK_SDK_VERSION}"
ENV JAVA_HOME=/root/.sdkman/candidates/java/current
ENV PATH="${JAVA_HOME}/bin:${PATH}"

RUN git clone "$JULC_REPO" /src \
    && cd /src && (git checkout "$JULC_SHA" || (git fetch origin "$JULC_SHA" && git checkout "$JULC_SHA"))

WORKDIR /src

# Build fat JMH benchmark JAR (includes all dependencies)
RUN ./gradlew :julc-benchmark:jmhJar --no-daemon

# Fail the build if the JDK is for another architecture than the image (a base
# image tag can resolve to a platform other than the build's). The runtime
# stage copies this JDK.
ARG TARGETARCH
COPY scripts/check-elf-arch.sh /usr/local/bin/check-elf-arch
RUN check-elf-arch "$TARGETARCH" /root/.sdkman/candidates/java/current/bin/java

# =============================================================================
# Build stage: Bean (Java / JVM / JMH)
# =============================================================================
# Bean ships no Gradle wrapper, so the pinned Gradle distribution is fetched
# explicitly. The harness in harness/bean is added to the pinned checkout as
# the bean-benchmark subproject and built into a fat JMH JAR; no Gradle is
# needed at runtime. libblst is built the way bean's own nix pins build it
# (supranational/blst v0.3.16, ./build.sh -shared) for the BLS12-381 builtins,
# which Bean evaluates through the FFM bindings in crypto-ffi-sodium.
FROM eclipse-temurin:${JDK_VERSION}-jdk-noble AS build-bean

ARG BEAN_REPO
ARG BEAN_SHA
ARG GRADLE_VERSION

RUN apt-get update \
    && apt-get install -y git curl unzip gcc \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL "https://services.gradle.org/distributions/gradle-${GRADLE_VERSION}-bin.zip" -o /tmp/gradle.zip \
    && unzip -q /tmp/gradle.zip -d /opt \
    && ln -s "/opt/gradle-${GRADLE_VERSION}/bin/gradle" /usr/local/bin/gradle \
    && rm /tmp/gradle.zip
ENV JDK25=${JAVA_HOME}

RUN git clone https://github.com/supranational/blst.git /blst-src \
    && cd /blst-src && git checkout v0.3.16 \
    && CC=gcc ./build.sh -shared -D__BLST_PORTABLE__ \
    && cp libblst.so /libblst.so

RUN git clone "$BEAN_REPO" /src \
    && cd /src && (git checkout "$BEAN_SHA" || (git fetch origin "$BEAN_SHA" && git checkout "$BEAN_SHA"))

# Add the JMH harness as a subproject of the pinned checkout.
COPY harness/bean /src/bean-benchmark
RUN echo 'include("bean-benchmark")' >> /src/settings.gradle.kts

WORKDIR /src
RUN gradle :bean-benchmark:jmhJar --no-daemon \
    && cp bean-benchmark/build/libs/*-jmh.jar /bean-benchmark-jmh.jar

# Fail the build if the output is for another architecture than the image
# (a base image tag can resolve to a platform other than the build's).
ARG TARGETARCH
COPY scripts/check-elf-arch.sh /usr/local/bin/check-elf-arch
RUN check-elf-arch "$TARGETARCH" /libblst.so

# =============================================================================
# Build stage: Nash UPLC VM (Blood / native)
# =============================================================================
# The Blood toolchain is the release nash's own CI builds with at the pinned
# revision (BLOOD_VERSION), checked against the SHA-256 pinned in pins.env.
# harness/nash is added to the pinned checkout as a workspace member next to
# packages/uplc and built into a native executable; the toolchain is not needed
# at runtime. BLOOD_SHA256 covers the x86-64 archive only, so an arm64 image is
# built without the driver and run-nash.sh reports that it is missing.
FROM ubuntu:24.04 AS build-nash-arm64
RUN mkdir /out

FROM ubuntu:24.04 AS build-nash-amd64

ARG NASH_REPO
ARG NASH_SHA
ARG BLOOD_VERSION
ARG BLOOD_SHA256

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates git curl clang \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL "https://github.com/anomalyco/blood/releases/download/v${BLOOD_VERSION}/blood-${BLOOD_VERSION}-linux-x86_64.tar.gz" -o /tmp/blood.tar.gz \
    && echo "${BLOOD_SHA256}  /tmp/blood.tar.gz" | sha256sum -c - \
    && mkdir -p /opt/blood \
    && tar -xzf /tmp/blood.tar.gz -C /opt/blood \
    && rm /tmp/blood.tar.gz
ENV PATH=/opt/blood:${PATH}

RUN git clone "$NASH_REPO" /src \
    && cd /src && (git checkout "$NASH_SHA" || (git fetch origin "$NASH_SHA" && git checkout "$NASH_SHA"))

# Add the benchmark driver as a workspace member of the pinned checkout.
COPY harness/nash /src/packages/bench
WORKDIR /src
RUN sed -i 's|"packages/nash"]|"packages/nash", "packages/bench"]|' workspace.blood \
    && grep -q '"packages/bench"' workspace.blood \
    && blood pkg fetch \
    && mkdir /out \
    && blood build packages/bench --release --opt 3 -o /out/pvb

# Fail the build if the output is for another architecture than the image
# (a base image tag can resolve to a platform other than the build's).
ARG TARGETARCH
COPY scripts/check-elf-arch.sh /usr/local/bin/check-elf-arch
RUN check-elf-arch "$TARGETARCH" /out/pvb

FROM build-nash-${TARGETARCH} AS build-nash

# =============================================================================
# Build stage: plutus-core / Haskell (GHC / Criterion)
# =============================================================================
FROM ghcr.io/blinklabs-io/haskell:9.6.7-3.12.1.0-3 AS build-haskell

ARG HASKELL_REPO
ARG HASKELL_SHA
ARG GHC_VERSION

ENV BOOTSTRAP_HASKELL_NONINTERACTIVE=1 \
    BOOTSTRAP_HASKELL_GHC_VERSION=${GHC_VERSION} \
    BOOTSTRAP_HASKELL_INSTALL_NO_STACK=1

RUN git clone "$HASKELL_REPO" /src \
    && cd /src && (git checkout "$HASKELL_SHA" || (git fetch origin "$HASKELL_SHA" && git checkout "$HASKELL_SHA"))

WORKDIR /src

# cabal solves every package in the project, including the HaskellR source
# package, and inline-r asks pkg-config for libR even when its flag is off.
RUN apt-get update \
    && apt-get install -y --no-install-recommends r-base-dev \
    && rm -rf /var/lib/apt/lists/*

# Disable inline-r (requires libR) and cert (requires extra deps) — not needed for benchmarks
RUN sed -i 's/flags: +with-inline-r/flags: -with-inline-r/' cabal.project \
    && sed -i 's/flags: +with-cert/flags: -with-cert/' cabal.project

RUN cabal update

# validation (BenchCek.hs) decodes before timing: the eval tier.
# validation-flat (our harness) decodes the whole file in the loop: the full tier.
COPY harness/haskell/BenchFlat.hs plutus-benchmark/validation/bench/BenchFlat.hs
COPY harness/haskell/validation-flat.cabal /tmp/validation-flat.cabal
RUN cat /tmp/validation-flat.cabal >> plutus-benchmark/plutus-benchmark.cabal

RUN cabal build plutus-benchmark:bench:validation plutus-benchmark:bench:validation-flat -j \
    && cp "$(cabal list-bin plutus-benchmark:bench:validation)" /validation-bin \
    && cp "$(cabal list-bin plutus-benchmark:bench:validation-flat)" /validation-flat-bin

# Fail the build if the output is for another architecture than the image
# (a base image tag can resolve to a platform other than the build's).
ARG TARGETARCH
COPY scripts/check-elf-arch.sh /usr/local/bin/check-elf-arch
RUN check-elf-arch "$TARGETARCH" /validation-bin /validation-flat-bin

# =============================================================================
# Build stage: llvm-uplc (C++ / LLVM LLJIT)
# =============================================================================
FROM ubuntu:24.04 AS build-llvm-uplc

ARG LLVM_UPLC_REPO
ARG LLVM_UPLC_SHA
ARG LLVM_VERSION

ENV DEBIAN_FRONTEND=noninteractive

# Derive the LLVM major version (e.g. 22) from LLVM_VERSION (e.g. 22.1.0)
# for use with apt.llvm.org package naming.
RUN LLVM_MAJOR="${LLVM_VERSION%%.*}" \
    && echo "LLVM_MAJOR=${LLVM_MAJOR}" > /etc/environment

# Build toolchain + llvm-uplc runtime library deps.
# xxd is needed by runtime/CMakeLists.txt to embed bitcode blobs.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       ca-certificates git cmake ninja-build pkg-config \
       wget gnupg lsb-release software-properties-common \
       build-essential xxd \
       libgmp-dev libsodium-dev libsecp256k1-dev libssl-dev \
    && rm -rf /var/lib/apt/lists/*

# Install LLVM ${LLVM_VERSION} from the official apt.llvm.org repository
RUN set -eux; \
    LLVM_MAJOR="${LLVM_VERSION%%.*}"; \
    wget -qO- https://apt.llvm.org/llvm-snapshot.gpg.key \
        | gpg --dearmor -o /usr/share/keyrings/llvm-archive-keyring.gpg; \
    . /etc/os-release; \
    echo "deb [signed-by=/usr/share/keyrings/llvm-archive-keyring.gpg] http://apt.llvm.org/${UBUNTU_CODENAME}/ llvm-toolchain-${UBUNTU_CODENAME}-${LLVM_MAJOR} main" \
        > /etc/apt/sources.list.d/llvm.list; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        "clang-${LLVM_MAJOR}" "lld-${LLVM_MAJOR}" \
        "llvm-${LLVM_MAJOR}-dev" "libclang-${LLVM_MAJOR}-dev" \
        "libpolly-${LLVM_MAJOR}-dev"; \
    rm -rf /var/lib/apt/lists/*

RUN git clone "$LLVM_UPLC_REPO" /src \
    && cd /src && (git checkout "$LLVM_UPLC_SHA" || (git fetch origin "$LLVM_UPLC_SHA" && git checkout "$LLVM_UPLC_SHA")) \
    && git submodule update --init --recursive

WORKDIR /src

# Configure + build only the benchmark harness target; this pulls in
# uplc::frontend/codegen/runtime transitively and vendors BLST via
# FetchContent during the configure step. Prepend /usr/lib/llvm-${MAJOR}/bin
# so the unversioned clang/llvm-link/opt that runtime/CMakeLists.txt looks
# up via find_program(... REQUIRED) resolve to the apt.llvm.org toolchain.
RUN set -eux; \
    LLVM_MAJOR="${LLVM_VERSION%%.*}"; \
    export PATH="/usr/lib/llvm-${LLVM_MAJOR}/bin:${PATH}"; \
    cmake -S . -B build -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_C_COMPILER="clang-${LLVM_MAJOR}" \
        -DCMAKE_CXX_COMPILER="clang++-${LLVM_MAJOR}" \
        -DLLVM_DIR="/usr/lib/llvm-${LLVM_MAJOR}/lib/cmake/llvm"; \
    cmake --build build --target uplcbench -j"$(nproc)"

# Fail the build if the output is for another architecture than the image
# (a base image tag can resolve to a platform other than the build's).
ARG TARGETARCH
COPY scripts/check-elf-arch.sh /usr/local/bin/check-elf-arch
RUN check-elf-arch "$TARGETARCH" /src/build/tools/bench/uplcbench

# =============================================================================
# Runtime stage: single ubuntu:24.04 image for all benchmarks
# =============================================================================
FROM ubuntu:24.04 AS runner

ARG DOTNET_VERSION
ARG BUN_VERSION
ARG PYTHON_VERSION
ARG JDK_VERSION
ARG NODE_MAJOR

ENV PYTHON_VERSION=${PYTHON_VERSION}

ENV DEBIAN_FRONTEND=noninteractive
ENV HOME=/root

# Install .NET SDK
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       wget apt-transport-https ca-certificates \
    && wget -q https://dot.net/v1/dotnet-install.sh -O /tmp/dotnet-install.sh \
    && chmod +x /tmp/dotnet-install.sh \
    && /tmp/dotnet-install.sh --channel "${DOTNET_VERSION}" --install-dir /usr/share/dotnet \
    && ln -s /usr/share/dotnet/dotnet /usr/local/bin/dotnet \
    && rm /tmp/dotnet-install.sh

# Install Python
RUN apt-get install -y --no-install-recommends \
    python3 python3-pip python3-venv \
    && ln -sf /usr/bin/python3 /usr/bin/python

# Install Bun
RUN apt-get install -y --no-install-recommends curl unzip \
    && curl -fsSL https://bun.sh/install | bash -s "bun-v${BUN_VERSION}" \
    && ln -s /root/.bun/bin/bun /usr/local/bin/bun

# Install Node.js (for V8 benchmark variant)
RUN curl -fsSL "https://deb.nodesource.com/setup_${NODE_MAJOR}.x" | bash - \
    && apt-get install -y --no-install-recommends nodejs

# Install ICU, NativeAOT prerequisites (clang, zlib), and utilities
RUN apt-get install -y --no-install-recommends \
    libicu-dev clang zlib1g-dev time procps libcap2-bin \
    && rm -rf /var/lib/apt/lists/*

# Copy secp256k1 libraries from opshin build
COPY --from=build-opshin /usr/local/lib/libsecp256k1* /usr/local/lib/
COPY --from=build-haskell /usr/local/lib/libsecp256k1.so.2* /usr/local/lib/
RUN ldconfig

# --- Copy VM builds ---

# Chrysalis: full source + build output (BenchmarkDotNet needs project at runtime)
COPY --from=build-chrysalis /src /bench/chrysalis

# Amaru UPLC: released crate benchmark binary
COPY --from=build-amaru-uplc /use_cases-bin /bench/amaru-uplc/bin/use_cases
COPY --from=build-aiken /aiken-bench-bin /bench/aiken/bin/aiken-bench

# Harmonic Labs plutus-machine: released package and its native benchmark
COPY --from=build-plutus-machine /src /bench/plutus-machine
# The same benchmark as an executable with its bytecode precompiled, for the
# plutus-machine-aot row.
RUN cd /bench/plutus-machine \
    && bun build --compile --bytecode bench/bench.mjs --outfile bench/bench-aot

# Plutigo: compiled test binary
COPY --from=build-plutigo /plutigo-bench /bench/plutigo/plutigo-bench

# blaze-plutus: full source + node_modules
COPY --from=build-blaze /src /bench/blaze-plutus

# Plutuz: compiled bench binary
COPY --from=build-plutuz /src/zig-out /bench/plutuz/zig-out
COPY --from=build-plutuz /src/bench /bench/plutuz/bench
COPY --from=build-plutuz /src/build.zig /bench/plutuz/build.zig

# opshin: Copy the Python runtime it was built with (Ubuntu 24.04 ships 3.12)
COPY --from=build-opshin /usr/local/bin/python${PYTHON_VERSION} /usr/local/bin/python${PYTHON_VERSION}
COPY --from=build-opshin /usr/local/lib/python${PYTHON_VERSION} /usr/local/lib/python${PYTHON_VERSION}
COPY --from=build-opshin /usr/local/lib/libpython${PYTHON_VERSION}* /usr/local/lib/
RUN ldconfig
COPY --from=build-opshin /src /bench/opshin
# Copy our benchmark script into opshin dir (not part of upstream repo)
COPY scripts/opshin_bench.py /bench/opshin/bench_plutus_use_cases.py

# Haskell: compiled Criterion benchmark binary (data loaded from /bench/data/ at runtime)
COPY --from=build-haskell /validation-bin /bench/haskell/bin/validation
COPY --from=build-haskell /validation-flat-bin /bench/haskell/bin/validation-flat

# Scalus: full sbt project + compiled JMH benchmarks (JMH needs sbt at runtime)
COPY --from=build-scalus /src /bench/scalus
COPY --from=build-scalus /opt/sbt /opt/sbt
COPY --from=build-scalus /root/.sbt /root/.sbt
COPY --from=build-scalus /root/.cache /root/.cache
RUN ln -sf /opt/sbt/bin/sbt /usr/local/bin/sbt

# Julc: fat JMH benchmark JAR (no sbt/gradle needed at runtime)
COPY --from=build-julc /src/julc-benchmark/build/libs/*-jmh.jar /bench/julc/julc-benchmark-jmh.jar

# Bean: fat JMH benchmark JAR (no Gradle needed at runtime) + libblst for
# its BLS12-381 builtins (FFM via crypto-ffi-sodium)
COPY --from=build-bean /bean-benchmark-jmh.jar /bench/bean/bean-benchmark-jmh.jar
COPY --from=build-bean /libblst.so /usr/local/lib/libblst.so
RUN ldconfig

# Nash: native benchmark driver (needs only libc at runtime)
COPY --from=build-nash /out/ /bench/nash/

# Install the JDK (full JDK: sbt recompiles Scalus Java sources with --release 11) for Scalus + GHC runtime deps for Haskell + libssl runtime for llvm-uplc
RUN apt-get update && apt-get install -y --no-install-recommends \
    openjdk-${JDK_VERSION}-jdk-headless \
    libgmp10 libsodium-dev libsecp256k1-dev libstdc++6 libssl3t64 \
    && rm -rf /var/lib/apt/lists/* \
    && ldconfig

# Copy GraalVM JDK 25 from build stage for Julc (Java 25 bytecode requires JDK 25)
COPY --from=build-julc /root/.sdkman/candidates/java/current /opt/jdk-25

# llvm-uplc: install LLVM runtime lib from apt.llvm.org and copy the
# pre-built uplcbench binary. The harness links against libLLVM-${MAJOR}
# dynamically; static runtime/frontend libs are force_loaded into the
# executable at build time so we only need the LLVM shared lib at runtime.
ARG LLVM_VERSION
RUN set -eux; \
    LLVM_MAJOR="${LLVM_VERSION%%.*}"; \
    apt-get update; \
    apt-get install -y --no-install-recommends gnupg wget; \
    wget -qO- https://apt.llvm.org/llvm-snapshot.gpg.key \
        | gpg --dearmor -o /usr/share/keyrings/llvm-archive-keyring.gpg; \
    . /etc/os-release; \
    echo "deb [signed-by=/usr/share/keyrings/llvm-archive-keyring.gpg] http://apt.llvm.org/${UBUNTU_CODENAME}/ llvm-toolchain-${UBUNTU_CODENAME}-${LLVM_MAJOR} main" \
        > /etc/apt/sources.list.d/llvm.list; \
    apt-get update; \
    apt-get install -y --no-install-recommends "libllvm${LLVM_MAJOR}"; \
    rm -rf /var/lib/apt/lists/*; \
    ldconfig

COPY --from=build-llvm-uplc /src/build/tools/bench/uplcbench /bench/llvm-uplc/uplcbench

# --- Copy benchmark data and scripts ---
COPY data/ /bench/data/
COPY scripts/ /bench/scripts/
COPY parsers/ /bench/parsers/
COPY report/ /bench/report/

RUN chmod +x /bench/scripts/*.sh

# The container runs as the host UID, so SYS_NICE from cap_add is only in the
# bounding set; a file capability lets non-root nice raise priority.
RUN setcap cap_sys_nice+ep /usr/bin/nice

# Make everything writable so the container can run as any UID
# Delete .NET obj dirs and sbt target dirs so they get recreated as the running user
# (MSBuild and sbt need to set file attributes, which requires ownership)
RUN chmod -R 777 /bench/ /root/ \
    && find /bench/chrysalis -name obj -type d -exec rm -rf {} + 2>/dev/null; \
    find /bench/scalus -name target -type d -exec rm -rf {} + 2>/dev/null; \
    mkdir -p /src/tests && chmod 777 /src /src/tests

WORKDIR /bench
ENTRYPOINT ["/bench/scripts/run-all.sh"]
