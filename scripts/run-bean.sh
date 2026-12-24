#!/bin/bash
set -euo pipefail

RUN_DIR="$1"
DATA_DIR="${BENCH_DATA_DIR:-/bench/data/${BENCH_CORPUS:-plutus_use_cases}}"
BENCH_DIR="/bench/bean"

echo "Bean CEK (Java / JVM / JMH)"

# Copy canonical flat files into data/ (the benchmark loads them from disk)
rm -rf "$BENCH_DIR/data"
mkdir -p "$BENCH_DIR/data"
cp "$DATA_DIR"/*.flat "$BENCH_DIR/data/"

cd "$BENCH_DIR"

# Build file list for JMH -p parameter
FILE_LIST=$(ls data/*.flat | xargs -I{} basename {} | paste -sd, -)

# Bean's FFM crypto bindings (libsodium, libblst) need native access on JDK 25,
# in this JVM (-D flags for forks) as well as in the JMH process itself.
NATIVE_ACCESS="--enable-native-access=ALL-UNNAMED"

# JMH times failed evaluations too, so record them first (EVAL_FAIL lines are
# turned into -1 rows by fill_failures.py). Capture the verifier output to a
# temporary file so each tier seeds its own raw log cleanly without copying the
# full tier's JMH output into the eval tier's log.
VERIFY_LOG=$(mktemp)
trap 'rm -f "$VERIFY_LOG"' EXIT
java \
    "$NATIVE_ACCESS" \
    -cp bean-benchmark-jmh.jar \
    org.cardanoplutus.benchmark.bean.BeanVerify "$DATA_DIR" \
    2>&1 | tee "$VERIFY_LOG"

# bench decodes the .flat file in the timed method (full tier); benchEval
# evaluates the program decoded in @Setup (eval tier). Each tier runs on its
# own so a failure logged by one cannot override the other tier's result.
for tier in full eval; do
    suffix="" method="bench\$"
    if [[ "$tier" == eval ]]; then
        suffix="-eval"
        method="benchEval\$"
    fi
    cp "$VERIFY_LOG" "$RUN_DIR/bean${suffix}-raw.log"
    java \
        "$NATIVE_ACCESS" \
        -jar bean-benchmark-jmh.jar \
        -i 3 -wi 1 -w 5s -r 5s -f 1 -t 1 \
        -jvmArgs "$NATIVE_ACCESS -Dbean.data.dir=$BENCH_DIR/data" \
        -rff "$RUN_DIR/bean${suffix}-jmh.csv" \
        -p "file=$FILE_LIST" \
        ".*BeanCekBenchmark.${method}" \
        2>&1 | tee -a "$RUN_DIR/bean${suffix}-raw.log"
    python3 /bench/parsers/parse_jmh.py "$RUN_DIR/bean${suffix}-jmh.csv" bean "$tier" > "$RUN_DIR/bean${suffix}.csv"
    # Fill in -1 for any scripts that were given but produced no result
    python3 /bench/parsers/fill_failures.py "$RUN_DIR/bean${suffix}.csv" "$DATA_DIR" bean "$RUN_DIR/bean${suffix}-raw.log"
done
