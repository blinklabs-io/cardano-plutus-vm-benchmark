import csv
import importlib.util
import io
import os
from pathlib import Path
import sys
import tempfile
import threading
import unittest
from contextlib import redirect_stderr

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "parsers"))

import fill_failures  # noqa: E402
import parse_opshin  # noqa: E402

spec = importlib.util.spec_from_file_location("opshin_bench", ROOT / "scripts" / "opshin_bench.py")
opshin_bench = importlib.util.module_from_spec(spec)
spec.loader.exec_module(opshin_bench)


def depth(n):
    return 0 if n == 0 else 1 + depth(n - 1)


class LargeStackTests(unittest.TestCase):
    def test_deep_recursion_fails_without_the_runner(self):
        # Control: the depth used below exceeds Python's default limit.
        with self.assertRaises(RecursionError):
            depth(20_000)

    def test_deep_recursion_succeeds_on_the_large_stack_thread(self):
        self.assertEqual(opshin_bench.run_with_large_stack(lambda: depth(20_000)), 20_000)

    def test_runs_off_the_main_thread_and_restores_stack_size(self):
        before = threading.stack_size()
        ident = opshin_bench.run_with_large_stack(threading.get_ident)
        self.assertNotEqual(ident, threading.main_thread().ident)
        self.assertEqual(threading.stack_size(), before)

    def test_raises_the_recursion_limit_only_for_the_call(self):
        self.addCleanup(sys.setrecursionlimit, sys.getrecursionlimit())
        sys.setrecursionlimit(1000)
        before = sys.getrecursionlimit()
        inside = opshin_bench.run_with_large_stack(sys.getrecursionlimit)
        self.assertEqual(inside, opshin_bench.RECURSION_LIMIT)
        self.assertEqual(sys.getrecursionlimit(), before)
        with self.assertRaises(ValueError):
            opshin_bench.run_with_large_stack(lambda: int("x"))
        self.assertEqual(sys.getrecursionlimit(), before)

    def test_worker_is_a_daemon_thread(self):
        # An interrupt of the caller's join() must not leave a non-daemon
        # worker running past the restored recursion limit.
        self.assertTrue(opshin_bench.run_with_large_stack(lambda: threading.current_thread().daemon))

    def test_propagates_exit_status_and_errors(self):
        with self.assertRaises(SystemExit) as raised:
            opshin_bench.run_with_large_stack(lambda: sys.exit(1))
        self.assertEqual(raised.exception.code, 1)
        with self.assertRaises(ValueError):
            opshin_bench.run_with_large_stack(lambda: int("x"))


class FailureReasonTests(unittest.TestCase):
    def test_reason_names_the_exception_type_and_message(self):
        reason = opshin_bench.failure_reason(RuntimeError("Scrutinized non-constr in case"))
        self.assertEqual(reason, "RuntimeError: Scrutinized non-constr in case")

    def test_reason_is_one_short_line(self):
        reason = opshin_bench.failure_reason(ValueError("a\nb  c\n" + "x" * 500))
        self.assertNotIn("\n", reason)
        self.assertTrue(reason.startswith("ValueError: a b c x"))
        self.assertLessEqual(len(reason), 120)

    def test_reason_without_a_message_is_the_type(self):
        self.assertEqual(opshin_bench.failure_reason(RecursionError()), "RecursionError")

    def test_skip_line_keeps_the_marker_the_runner_greps_for(self):
        line = opshin_bench.skip_line("coop-1", "RuntimeError: boom")
        self.assertIn("SKIP (eval error)", line)
        self.assertEqual(line.split()[0], "coop-1")
        self.assertTrue(line.endswith("RuntimeError: boom"))


class DownstreamParsingTests(unittest.TestCase):
    """Skip lines with a reason must read as before to the parser and filler."""

    LOG = "\n".join(
        [
            "Found 4 benchmark files",
            "",
            "plutus_use_cases benchmarks (Python / OpShin uplc)",
            "=" * 90,
            "  good-1                                 20 runs     1.50 ms  +/-    0.10 ms  [  1.40 ms ..   1.90 ms]",
            opshin_bench.skip_line("deep-1", "RecursionError: maximum recursion depth exceeded"),
            "  good-2                                 20 runs     2.50 ms  +/-    0.10 ms  [  2.40 ms ..   2.90 ms]",
            opshin_bench.skip_line("case-1", "RuntimeError: Scrutinized non-constr in case"),
            "=" * 90,
            "  Grand total: 40 iterations, mean 2.00 ms/eval",
            "",
        ]
    )

    def test_parser_and_filler_treat_reasoned_skips_as_failures(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            data = root / "data"
            data.mkdir()
            for name in ("good-1", "good-2", "deep-1", "case-1"):
                (data / f"{name}.flat").write_bytes(b"")
            log = root / "opshin-raw.log"
            log.write_text(self.LOG)
            out = io.StringIO()
            real_stdout = sys.stdout
            sys.stdout = out
            try:
                parse_opshin.parse(str(log))
            finally:
                sys.stdout = real_stdout
            csv_path = root / "opshin.csv"
            csv_path.write_text(out.getvalue())
            with redirect_stderr(io.StringIO()):
                fill_failures.fill_failures(str(csv_path), str(data), "opshin", str(log))
            with open(csv_path) as f:
                rows = {r["script"]: r for r in csv.DictReader(f)}
        self.assertEqual(sorted(rows), ["case-1", "deep-1", "good-1", "good-2"])
        for name in ("deep-1", "case-1"):
            self.assertEqual(rows[name]["mean_ns"], "-1", name)
            self.assertEqual(rows[name]["iterations"], "0", name)
        for name in ("good-1", "good-2"):
            self.assertGreater(int(rows[name]["mean_ns"]), 0, name)


if __name__ == "__main__":
    unittest.main()
