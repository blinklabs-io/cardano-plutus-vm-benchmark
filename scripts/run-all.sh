#!/bin/bash
set -euo pipefail

RESULTS_DIR="${RESULTS_DIR:-/results}"

# Use RUN_DIR if set (for updating an existing run), otherwise create a new one
if [[ -z "${RUN_DIR:-}" ]]; then
    DATE=$(date +%Y-%m-%d)
    RUN_DIR="${RESULTS_DIR}/${DATE}"
    # Avoid clobbering an existing run — append a suffix if needed
    if [[ -d "$RUN_DIR" ]]; then
        N=0
        while [[ -d "${RUN_DIR}-${N}" ]]; do
            N=$((N + 1))
        done
        RUN_DIR="${RUN_DIR}-${N}"
    fi
fi
mkdir -p "$RUN_DIR"

# The corpus is a directory of .flat programs under /bench/data.
BENCH_CORPUS="${BENCH_CORPUS:-plutus_use_cases}"
export BENCH_CORPUS
if ! compgen -G "/bench/data/${BENCH_CORPUS}/*.flat" > /dev/null; then
    echo "ERROR: no .flat programs in /bench/data/${BENCH_CORPUS}"
    exit 1
fi

# BENCH_SAMPLE is selected from the corpus by BENCH_SEED; the same seed
# always selects the same programs. In the mainnet corpus it counts
# transactions, and every script a chosen transaction runs is kept; it
# defaults to 40 transactions there. Other corpora, and BENCH_SAMPLE=all,
# run every program.
if [[ "$BENCH_CORPUS" == mainnet_recent ]]; then
    BENCH_SAMPLE="${BENCH_SAMPLE:-40}"
else
    BENCH_SAMPLE="${BENCH_SAMPLE:-all}"
fi
BENCH_SEED="${BENCH_SEED:-1}"
BENCH_DATA_DIR="$(mktemp -d)/${BENCH_CORPUS}"
selection=$(python3 /bench/scripts/select_corpus.py "/bench/data/${BENCH_CORPUS}" "$BENCH_DATA_DIR" \
    "$BENCH_SAMPLE" "$BENCH_SEED" 2>&1 > "$RUN_DIR/corpus.txt") || { echo "ERROR: $selection"; exit 1; }
selection_re='programs=([0-9]+) of ([0-9]+) groups=([0-9]+) of ([0-9]+) grouped=(yes|no)'
if [[ ! "$selection" =~ $selection_re ]]; then
    echo "ERROR: unexpected corpus selection output: $selection"
    exit 1
fi
CORPUS_SAMPLE="${BASH_REMATCH[1]} of ${BASH_REMATCH[2]} programs"
if [[ "${BASH_REMATCH[5]}" == yes ]]; then
    CORPUS_SAMPLE+=" from ${BASH_REMATCH[3]} of ${BASH_REMATCH[4]} transactions"
fi
export BENCH_SAMPLE BENCH_SEED BENCH_DATA_DIR

echo "============================================="
echo " Cardano Plutus VM Benchmark Suite"
echo " $(date)"
echo "============================================="

# arm64 /proc/cpuinfo has no "model name", and lscpu reports "-" for Apple
# silicon under Docker, so fall back to the vendor; HOST_CPU overrides both
# because a Docker VM on macOS cannot see the host CPU model.
detect_cpu() {
    local model
    model=$(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | xargs)
    if [[ -z "$model" ]]; then
        model=$(lscpu 2>/dev/null | awk -F: '/^Model name/ {print $2}' | xargs)
        [[ "$model" == "-" ]] && model=""
    fi
    if [[ -z "$model" ]]; then
        model=$(lscpu 2>/dev/null | awk -F: '/^Vendor ID/ {print $2}' | xargs)
    fi
    echo "${model:-unknown} ($(uname -m))"
}

# Record hardware fingerprint
{
    echo "date: $(date -Iseconds)"
    echo "kernel: $(uname -r)"
    echo "cpu: ${HOST_CPU:-$(detect_cpu)}"
    echo "cores: $(nproc)"
    echo "memory: $(free -h | awk '/Mem:/ {print $2}')"
    echo "corpus: ${BENCH_CORPUS} (${CORPUS_SAMPLE}, sample ${BENCH_SAMPLE}, seed ${BENCH_SEED}; list in corpus.txt)"
} > "$RUN_DIR/environment.txt"

cat "$RUN_DIR/environment.txt"
echo ""

# Track which VMs to run (default: all)
VMS="${BENCH_VMS:-chrysalis,chrysalis-aot,amaru-uplc,aiken,plutus-machine,plutus-machine-aot,plutigo,blaze-jsc,blaze-v8,plutuz,opshin,haskell,scalus-cek,scalus-jit,julc-java,bean,nash,llvm-uplc-jit}"

# The Bun the runners execute, not the version the image was asked to install.
installed_bun_version() {
    bun --version 2>/dev/null || echo unknown
}

# Keep source revisions and toolchains alongside each run so generated reports
# identify the exact implementations that produced the measurements.
version_row() {
    local vm="$1" repo="" version="" revision="" toolchain=""
    case "$vm" in
        chrysalis|chrysalis-aot) repo="${CHRYSALIS_REPO:-}"; version="${CHRYSALIS_VERSION:-}"; revision="${CHRYSALIS_SHA:-}"; toolchain=".NET SDK ${DOTNET_VERSION:-unknown}" ;;
        aiken) repo="${AIKEN_REPO:-}"; version="${AIKEN_VERSION:-}"; revision="${AIKEN_SHA:-}"; toolchain="rustc ${AIKEN_RUST_VERSION:-unknown}" ;;
        amaru-uplc) repo="${AMARU_UPLC_REPO:-}"; version="${AMARU_UPLC_VERSION:-}"; toolchain="rustc ${AMARU_UPLC_RUST_TOOLCHAIN:-${AMARU_UPLC_RUST_VERSION:-unknown}}" ;;
        plutus-machine) repo="${PLUTUS_MACHINE_REPO:-}"; version="${PLUTUS_MACHINE_VERSION:-}"; toolchain="Bun $(installed_bun_version)" ;;
        plutus-machine-aot) repo="${PLUTUS_MACHINE_REPO:-}"; version="${PLUTUS_MACHINE_VERSION:-}"; toolchain="Bun $(installed_bun_version) compiled with bytecode" ;;
        plutigo) repo="${PLUTIGO_REPO:-}"; version="${PLUTIGO_VERSION:-}"; revision="${PLUTIGO_SHA:-}"; toolchain="Go ${GO_VERSION:-unknown}" ;;
        blaze-jsc) repo="${BLAZE_REPO:-}"; version="${BLAZE_VERSION:-}"; revision="${BLAZE_SHA:-}"; toolchain="Bun $(installed_bun_version)" ;;
        blaze-v8) repo="${BLAZE_REPO:-}"; version="${BLAZE_VERSION:-}"; revision="${BLAZE_SHA:-}"; toolchain="Node.js ${NODE_MAJOR:-unknown}" ;;
        plutuz) repo="${PLUTUZ_REPO:-}"; version="${PLUTUZ_VERSION:-}"; revision="${PLUTUZ_SHA:-}"; toolchain="Zig ${ZIG_VERSION:-unknown}" ;;
        opshin) repo="${OPSHIN_REPO:-}"; version="${OPSHIN_VERSION:-}"; revision="${OPSHIN_SHA:-}"; toolchain="Python ${PYTHON_VERSION:-unknown}" ;;
        haskell) repo="${HASKELL_REPO:-}"; version="${HASKELL_VERSION:-}"; revision="${HASKELL_SHA:-}"; toolchain="GHC ${GHC_VERSION:-unknown}" ;;
        scalus-cek|scalus-jit) repo="${SCALUS_REPO:-}"; version="${SCALUS_VERSION:-}"; revision="${SCALUS_SHA:-}"; toolchain="JDK ${JDK_VERSION:-unknown} / Scala 3" ;;
        julc-java) repo="${JULC_REPO:-}"; version="${JULC_VERSION:-}"; revision="${JULC_SHA:-}"; toolchain="GraalVM ${JDK_SDK_VERSION:-unknown}" ;;
        bean) repo="${BEAN_REPO:-}"; version="${BEAN_VERSION:-}"; revision="${BEAN_SHA:-}"; toolchain="JDK ${JDK_VERSION:-unknown}" ;;
        nash) repo="${NASH_REPO:-}"; version="${NASH_VERSION:-}"; revision="${NASH_SHA:-}"; toolchain="Blood ${BLOOD_VERSION:-unknown}" ;;
        llvm-uplc-jit) repo="${LLVM_UPLC_REPO:-}"; version="${LLVM_UPLC_VERSION:-}"; revision="${LLVM_UPLC_SHA:-}"; toolchain="LLVM ${LLVM_VERSION:-unknown}" ;;
    esac
    if [[ -z "$version" || "$version" == "commit" ]]; then
        version="commit:${revision:0:7}"
    fi
    printf '%s,%s,%s,%s,%s\n' "$vm" "${repo:-unknown}" "$version" "${revision:-unknown}" "${toolchain:-unknown}"
}

declare -A VERSION_ROWS=()
VERSION_ORDER=()
if [[ -f "$RUN_DIR/versions.csv" ]]; then
    while IFS= read -r row; do
        [[ -z "$row" || "$row" == vm,* ]] && continue
        vm=${row%%,*}
        if [[ -z "${VERSION_ROWS[$vm]+present}" ]]; then
            VERSION_ORDER+=("$vm")
        fi
        VERSION_ROWS[$vm]="$row"
    done < "$RUN_DIR/versions.csv"
fi

IFS=',' read -ra VERSION_VMS <<< "$VMS"
for vm in "${VERSION_VMS[@]}"; do
    vm=$(echo "$vm" | xargs)
    if [[ -z "${VERSION_ROWS[$vm]+present}" ]]; then
        VERSION_ORDER+=("$vm")
    fi
    VERSION_ROWS[$vm]=$(version_row "$vm")
done

{
    echo "vm,repo,version,revision,toolchain"
    for vm in "${VERSION_ORDER[@]}"; do
        printf '%s\n' "${VERSION_ROWS[$vm]}"
    done
} > "$RUN_DIR/versions.csv"

# Without SYS_NICE in the bounding set (plain docker run), exec of the
# capability-bearing nice fails outright, so probe once and fall back.
if nice -n -20 true 2>/dev/null; then
    PRIORITY=(nice -n -20)
else
    echo "WARN: cannot raise priority (add SYS_NICE); running at normal priority"
    PRIORITY=()
fi

# Exit status a runner uses when its benchmark ran on the wrong runtime.
RUNTIME_MISMATCH=3
# Exit status of this script when a VM's native binary is missing or built for
# another architecture. Unlike failing programs, that fails the whole run.
RUNNER_UNUSABLE=4
UNUSABLE_VMS=()

# Native binaries each runner executes that a build stage or Bun produced. VMs
# that run on a runtime installed in this image are not listed. opshin runs on
# the Python, and julc-java on the JDK, copied from its build stage.
OPSHIN_PYTHON="python${PYTHON_VERSION:-3.14}"
declare -A VM_BINARIES=(
    [aiken]="/bench/aiken/bin/aiken-bench"
    [amaru-uplc]="/bench/amaru-uplc/bin/use_cases"
    [plutigo]="/bench/plutigo/plutigo-bench"
    [plutuz]="/bench/plutuz/zig-out/bin/bench"
    [haskell]="/bench/haskell/bin/validation /bench/haskell/bin/validation-flat"
    [llvm-uplc-jit]="/bench/llvm-uplc/uplcbench"
    [plutus-machine-aot]="/bench/plutus-machine/bench/bench-aot"
    [opshin]="$(command -v "$OPSHIN_PYTHON" || echo "/usr/local/bin/$OPSHIN_PYTHON")"
    [julc-java]="/opt/jdk-25/bin/java"
)
# The arm64 image is built without the nash driver.
if [[ "$(uname -m)" == x86_64 ]]; then
    VM_BINARIES[nash]="/bench/nash/pvb"
fi

run_vm() {
    local vm_name="$1"
    local script="/bench/scripts/run-${vm_name}.sh"

    if [[ ! -f "$script" ]]; then
        echo "SKIP: no runner script for ${vm_name}"
        return 0
    fi

    echo ""
    echo "---------------------------------------------"
    echo " Running: ${vm_name}"
    echo "---------------------------------------------"

    # A binary for another architecture (BuildKit falls back to one when a base
    # image has no entry for the platform) fails to exec, and the runner would
    # report every program as failed. Do not run it.
    if [[ -n "${VM_BINARIES[$vm_name]:-}" ]]; then
        local binaries
        read -ra binaries <<< "${VM_BINARIES[$vm_name]}"
        if ! bash /bench/scripts/check-elf-arch.sh host "${binaries[@]}"; then
            echo "ERROR: ${vm_name} cannot run its benchmark binary here (missing or wrong architecture)"
            # versions.csv already names this build, so a reused RUN_DIR must
            # not keep anything this VM's runner wrote for an earlier one.
            rm -f "$RUN_DIR/$vm_name"{,-eval}{.csv,-raw.log,-raw.json,-criterion.csv,-jmh.csv}
            rm -rf "$RUN_DIR/criterion-output-$vm_name"{,-eval}
            UNUSABLE_VMS+=("$vm_name")
            return 0
        fi
    fi

    local rc=0
    "${PRIORITY[@]}" bash "$script" "$RUN_DIR" || rc=$?
    if (( rc == 0 )); then
        echo "OK: ${vm_name} completed"
    elif (( rc == RUNTIME_MISMATCH )); then
        # versions.csv names the intended toolchain, so a run that measured
        # another runtime must not reach the report.
        echo "ERROR: ${vm_name} did not run on its expected runtime; aborting"
        exit "$rc"
    else
        echo "FAIL: ${vm_name} exited with code ${rc}"
    fi
}

IFS=',' read -ra VM_LIST <<< "$VMS"
for vm in "${VM_LIST[@]}"; do
    vm=$(echo "$vm" | xargs)  # trim whitespace
    run_vm "$vm"
done

echo ""
echo "---------------------------------------------"
echo " Normalizing results"
echo "---------------------------------------------"

python3 /bench/parsers/normalize.py "$RUN_DIR"

echo ""
echo "---------------------------------------------"
echo " Generating report"
echo "---------------------------------------------"

python3 /bench/report/generate_report.py "$RUN_DIR"

echo ""
echo "============================================="
echo " Benchmark suite complete"
echo " Results: ${RUN_DIR}"
echo "============================================="

if (( ${#UNUSABLE_VMS[@]} > 0 )); then
    echo ""
    echo "ERROR: run failed: no usable benchmark binary for: ${UNUSABLE_VMS[*]}"
    echo "       These VMs were not measured; do not publish this run."
    exit "$RUNNER_UNUSABLE"
fi
