#!/usr/bin/env python3
"""Smoke test for run-bean.sh with a stubbed `java`.

Runs the real runner script (with /bench rewritten to a temporary tree) and
the real parsers, with `java` replaced by a stub that emits canned JMH CSVs.
This exercises the tier loop, including the verifier-log seeding that must
not copy bean-raw.log onto itself for the full tier.
"""

import os
import shutil
import sys
import subprocess
import tempfile
import unittest
from pathlib import Path

SCRIPTS = Path(__file__).parent
REPO = SCRIPTS.parent

JAVA_STUB = """#!/usr/bin/env python3
import sys

args = sys.argv[1:]
if any("BeanVerify" in a for a in args):
    sys.exit(0)
rff = args[args.index("-rff") + 1]
files = [p for p in args if p.startswith("file=")][0][len("file="):].split(",")
method = "benchEval" if any("benchEval" in a for a in args) else "bench"
benchmark = f"org.cardanoplutus.benchmark.bean.BeanCekBenchmark.{method}"
with open(rff, "w") as f:
    f.write('"Benchmark","Mode","Threads","Samples","Score","Score Error (99.9%)","Unit","Param: file"\\n')
    for name in files:
        f.write(f'"{benchmark}","avgt",1,3,12345.0,1.0,"ns/op",{name}\\n')
"""


class RunBeanTests(unittest.TestCase):
    def test_tiers_produce_csvs(self):
        self.assertTrue(os.access(SCRIPTS / "run-bean.sh", os.X_OK))
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            bench = root / "bench"
            (bench / "bean").mkdir(parents=True)
            shutil.copytree(REPO / "parsers", bench / "parsers")
            script = (SCRIPTS / "run-bean.sh").read_text().replace("/bench", str(bench))
            runner = root / "run-bean.sh"
            runner.write_text(script)
            bindir = root / "bin"
            bindir.mkdir()
            java = bindir / "java"
            java.write_text(JAVA_STUB)
            java.chmod(0o755)
            # The runner calls `python3` for the parsers (3.10+ syntax); point
            # it at this interpreter so the test does not depend on the host's.
            os.symlink(sys.executable, bindir / "python3")
            data = root / "data"
            data.mkdir()
            for name in ("one.flat", "two.flat"):
                (data / name).write_bytes(b"stub")
            run_dir = root / "out"
            run_dir.mkdir()
            env = {**os.environ, "PATH": str(bindir) + os.pathsep + os.environ["PATH"], "BENCH_DATA_DIR": str(data)}
            result = subprocess.run(
                ["bash", str(runner), str(run_dir)],
                capture_output=True, text=True, env=env, cwd=root,
            )
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            for tier_file, tier in (("bean.csv", "full"), ("bean-eval.csv", "eval")):
                rows = (run_dir / tier_file).read_text().strip().splitlines()
                self.assertEqual(rows[0], "vm,script,mean_ns,median_ns,min_ns,max_ns,stddev_ns,iterations")
                self.assertEqual(
                    sorted(r.split(",")[1] for r in rows[1:]), ["one", "two"], tier,
                )
                self.assertTrue(all(r.startswith("bean,") for r in rows[1:]), tier)


if __name__ == "__main__":
    unittest.main()
