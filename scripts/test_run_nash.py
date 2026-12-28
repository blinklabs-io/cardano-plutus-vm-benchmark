#!/usr/bin/env python3
"""Smoke test for run-nash.sh with a stubbed `pvb` driver.

Runs the real runner script (with /bench rewritten to a temporary tree) and
the real parsers, with the native driver replaced by a stub that emits the
JSON and log lines the Blood driver writes. The stub fails one script the way
the driver does (an `EVAL_FAIL: <script>: <reason>` line and no JSON row), so
the test checks that both tiers run, that each writes its own CSV, and that a
failed script becomes a -1 row whose reason is visible in the raw log.
"""

import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SCRIPTS = Path(__file__).parent
REPO = SCRIPTS.parent

PVB_STUB = """#!/usr/bin/env python3
import json
import os
import sys

tier, data_dir, out = sys.argv[1:4]
rows = []
for name in sorted(os.listdir(data_dir)):
    if not name.endswith(".flat"):
        continue
    script = name[: -len(".flat")]
    if script == "bad":
        print(f"EVAL_FAIL: {script}: Eval(ErrorTerm)", file=sys.stderr)
        continue
    print(f"RESULT {script} cpu=1 mem=2 value=()", file=sys.stderr)
    rows.append({
        "name": script,
        "mean_ns": 100 if tier == "full" else 50,
        "median_ns": 99,
        "min_ns": 90,
        "max_ns": 120,
        "stddev_ns": 5,
        "iterations": 60,
    })
with open(out, "w") as f:
    json.dump({"benchmarks": rows}, f)
"""


class RunNashTests(unittest.TestCase):
    def test_tiers_produce_csvs_and_failures_are_visible(self):
        self.assertTrue(os.access(SCRIPTS / "run-nash.sh", os.X_OK))
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            bench = root / "bench"
            (bench / "nash").mkdir(parents=True)
            shutil.copytree(REPO / "parsers", bench / "parsers")
            pvb = bench / "nash" / "pvb"
            pvb.write_text(PVB_STUB)
            pvb.chmod(0o755)
            script = (SCRIPTS / "run-nash.sh").read_text().replace("/bench", str(bench))
            runner = root / "run-nash.sh"
            runner.write_text(script)
            bindir = root / "bin"
            bindir.mkdir()
            # The runner and the stub call `python3`; use this interpreter.
            os.symlink(sys.executable, bindir / "python3")
            data = root / "data"
            data.mkdir()
            for name in ("one.flat", "two.flat", "bad.flat"):
                (data / name).write_bytes(b"stub")
            run_dir = root / "out"
            run_dir.mkdir()
            env = {
                **os.environ,
                "PATH": str(bindir) + os.pathsep + os.environ["PATH"],
                "BENCH_DATA_DIR": str(data),
            }
            result = subprocess.run(
                ["bash", str(runner), str(run_dir)],
                capture_output=True, text=True, env=env, cwd=root,
            )
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            for tier_file, tier, mean in (("nash.csv", "full", "100"), ("nash-eval.csv", "eval", "50")):
                rows = (run_dir / tier_file).read_text().strip().splitlines()
                self.assertEqual(rows[0], "vm,script,mean_ns,median_ns,min_ns,max_ns,stddev_ns,iterations")
                by_script = {r.split(",")[1]: r.split(",") for r in rows[1:]}
                self.assertEqual(sorted(by_script), ["bad", "one", "two"], tier)
                self.assertTrue(all(r[0] == "nash" for r in by_script.values()), tier)
                self.assertEqual(by_script["one"][2], mean, tier)
                self.assertEqual(by_script["bad"][2], "-1", tier)
            for log in ("nash-raw.log", "nash-eval-raw.log"):
                self.assertIn(
                    "EVAL_FAIL: bad: Eval(ErrorTerm)", (run_dir / log).read_text(), log,
                )
            # Both tiers keep the driver's raw JSON for the report.
            for raw in ("nash-raw.json", "nash-eval-raw.json"):
                self.assertEqual(len(json.loads((run_dir / raw).read_text())["benchmarks"]), 2, raw)

    def test_missing_driver_is_an_error_and_leaves_no_earlier_csv(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "bench" / "nash").mkdir(parents=True)
            runner = root / "run-nash.sh"
            runner.write_text(
                (SCRIPTS / "run-nash.sh").read_text().replace("/bench", str(root / "bench"))
            )
            run_dir = root / "out"
            run_dir.mkdir()
            for name in ("nash.csv", "nash-eval.csv"):
                (run_dir / name).write_text("from an earlier run\n")
            result = subprocess.run(
                ["bash", str(runner), str(run_dir)], capture_output=True, text=True, cwd=root,
            )
            self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
            self.assertIn("no benchmark driver in this image", result.stderr)
            self.assertEqual(list(run_dir.iterdir()), [])


if __name__ == "__main__":
    unittest.main()
