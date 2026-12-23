"""Benchmark UPLC CEK machine using plutus_use_cases flat-encoded scripts.

The full tier (the default) decodes each script in the timed loop. With
PVB_TIER=eval, each script is decoded once before timing and the loop times
evaluation only; the script then checks that evaluation left the decoded
program unchanged.

OpShin's decoder, variable transformers and CEK machine are recursive, so a
deep program overruns CPython's default recursion limit of 1000 (the uplc
command line offers --recursion-limit for the same reason). The whole
benchmark, decoding and evaluation included, runs on a thread with a large
stack and a raised limit, so a script fails only when the machine itself
cannot evaluate it. Each skipped script prints the exception that skipped it.
"""

import os
import sys
import threading
import time

BENCH_DIR = os.path.expanduser(
    "~/Projects/Chrysalis-Plutus/benchmarks/data/plutus_use_cases"
)
WARMUP = 3
MIN_ITERS = 20
TIME_BUDGET_S = 2.0
EVAL_TIER = os.environ.get("PVB_TIER") == "eval"

RECURSION_LIMIT = 1_000_000
STACK_BYTES = 512 * 1024 * 1024
MAX_REASON_CHARS = 120


def fmt_ns(ns: int) -> str:
    if ns >= 1_000_000_000:
        return f"{ns / 1e9:.2f} s "
    if ns >= 1_000_000:
        return f"{ns / 1e6:.2f} ms"
    if ns >= 1_000:
        return f"{ns / 1e3:.2f} us"
    return f"{ns} ns"


def run_with_large_stack(fn):
    """Call fn on a thread with a large stack and a raised recursion limit."""
    outcome = {}

    def target():
        try:
            outcome["value"] = fn()
        except BaseException as exc:  # re-raised on the calling thread
            outcome["error"] = exc

    previous_limit = sys.getrecursionlimit()
    previous_stack = threading.stack_size()
    try:
        sys.setrecursionlimit(RECURSION_LIMIT)
        threading.stack_size(STACK_BYTES)
        # A daemon thread ends with the main thread, so an interrupt of join()
        # does not leave a worker running past the restored recursion limit.
        thread = threading.Thread(target=target, daemon=True)
        thread.start()
        thread.join()
    finally:
        threading.stack_size(previous_stack)
        sys.setrecursionlimit(previous_limit)
    if "error" in outcome:
        raise outcome["error"]
    return outcome.get("value")


def failure_reason(exc: BaseException) -> str:
    """One short line naming an exception: its type and message."""
    message = " ".join(str(exc).split())
    reason = f"{type(exc).__name__}: {message}" if message else type(exc).__name__
    if len(reason) > MAX_REASON_CHARS:
        reason = reason[: MAX_REASON_CHARS - 3] + "..."
    return reason


def skip_line(name: str, reason: str) -> str:
    # The runner and parsers key on the "SKIP (eval error)" marker; the
    # reason follows it on the same line.
    return f"  {name:<35} SKIP (eval error)  {reason}"


def main():
    import logging

    import cbor2
    from uplc.tools import unflatten, eval

    # The machine logs a traceback for any non-RuntimeError it catches, and the
    # failure is reported on the script's SKIP line instead.
    logging.getLogger("uplc").setLevel(logging.CRITICAL)

    files = sorted(f for f in os.listdir(BENCH_DIR) if f.endswith(".flat"))
    if not files:
        print(f"No .flat files in {BENCH_DIR}", file=sys.stderr)
        sys.exit(1)

    # CBOR-wrap raw flat bytes for unflatten()
    scripts = {}
    for f in files:
        raw = open(os.path.join(BENCH_DIR, f), "rb").read()
        scripts[f.removesuffix(".flat")] = cbor2.dumps(raw)

    # JIT warmup
    first = list(scripts.values())[0]
    for _ in range(20):
        prog = unflatten(first)
        eval(prog)

    print(f"Found {len(files)} benchmark files\n")
    print("plutus_use_cases benchmarks (Python / OpShin uplc)")
    print("=" * 90)

    grand_total_ns = 0
    grand_total_iters = 0

    for name, cbor_flat in scripts.items():
        # Verify it works; eval() returns an evaluation error as the result
        # rather than raising it
        try:
            prog = unflatten(cbor_flat)
            result = eval(prog).result
            if isinstance(result, Exception):
                raise result
        except Exception as exc:
            print(skip_line(name, failure_reason(exc)))
            continue

        # Warmup
        if EVAL_TIER:
            prog = unflatten(cbor_flat)
            decoded = prog.dumps()
            for _ in range(WARMUP):
                eval(prog)
            if prog.dumps() != decoded:
                print(skip_line(name, "evaluation modified the decoded program"))
                continue
        else:
            for _ in range(WARMUP):
                prog = unflatten(cbor_flat)
                eval(prog)

        # Measured
        samples = []
        total_s = 0.0
        while len(samples) < MIN_ITERS or total_s < TIME_BUDGET_S:
            t0 = time.perf_counter_ns()
            if not EVAL_TIER:
                prog = unflatten(cbor_flat)
            eval(prog)
            elapsed = time.perf_counter_ns() - t0
            samples.append(elapsed)
            total_s += elapsed / 1e9
            if len(samples) >= 10_000:
                break

        samples.sort()
        n = len(samples)
        mean = sum(samples) // n
        median = (
            samples[n // 2]
            if n % 2
            else (samples[n // 2 - 1] + samples[n // 2]) // 2
        )
        mn, mx = samples[0], samples[-1]
        var = sum((s - mean) ** 2 for s in samples) / n
        stddev = int(var**0.5)

        grand_total_ns += sum(samples)
        grand_total_iters += n

        print(
            f"  {name:<35} {n:5} runs  {fmt_ns(mean):>12}  "
            f"+/- {fmt_ns(stddev):>10}  [{fmt_ns(mn):>10} .. {fmt_ns(mx):>10}]"
        )

    print("=" * 90)
    if grand_total_iters > 0:
        grand_mean = grand_total_ns // grand_total_iters
        print(
            f"  Grand total: {grand_total_iters} iterations, "
            f"mean {fmt_ns(grand_mean)}/eval"
        )


if __name__ == "__main__":
    run_with_large_stack(main)
