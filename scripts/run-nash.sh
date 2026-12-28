#!/bin/bash
set -euo pipefail

RUN_DIR="$1"
DATA_DIR="${BENCH_DATA_DIR:-/bench/data/${BENCH_CORPUS:-plutus_use_cases}}"
BENCH_DIR="/bench/nash"

echo "Nash UPLC VM (Blood / native)"

# A run directory can be reused; a tier that fails must not keep the CSV of an
# earlier run.
rm -f "$RUN_DIR/nash.csv" "$RUN_DIR/nash-eval.csv"

# The image contains the driver only on x86-64 (see the build-nash stages).
if [[ ! -x "$BENCH_DIR/pvb" ]]; then
    echo "nash: no benchmark driver in this image (x86-64 only)" >&2
    exit 1
fi

cd "$BENCH_DIR"

# The full tier decodes the .flat file, compiles it to IR and evaluates it in
# each timed iteration; the eval tier decodes and compiles once and times the
# evaluation only. Each tier runs on its own so a failure logged by one cannot
# override the other tier's result.
#
# Before timing, the driver evaluates every program once and prints
# `RESULT <script> cpu=<n> mem=<n> value=<v>`, or `EVAL_FAIL: <script>: <reason>`
# when it cannot; fill_failures.py turns an EVAL_FAIL line into a -1 row, and
# the reason stays on that line in the raw log.
run_tier() {
    local tier="$1" suffix="$2"
    local raw="$RUN_DIR/nash${suffix}-raw.log"

    ./pvb "$tier" "$DATA_DIR" "$RUN_DIR/nash${suffix}-raw.json" 2>&1 | tee "$raw"

    python3 /bench/parsers/parse_nash_json.py "$RUN_DIR/nash${suffix}-raw.json" > "$RUN_DIR/nash${suffix}.csv"

    # Fill in -1 for any scripts that were given but produced no result
    python3 /bench/parsers/fill_failures.py "$RUN_DIR/nash${suffix}.csv" "$DATA_DIR" nash "$raw"
}

run_tier full ""
run_tier eval "-eval"
