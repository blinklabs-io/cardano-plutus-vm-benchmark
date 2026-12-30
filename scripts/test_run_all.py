#!/usr/bin/env python3
"""Tests for how run-all.sh treats runner exit statuses.

Runs the real run-all.sh (with /bench rewritten to a temporary tree) against
fake runners: a runner whose programs fail must not fail the run, and a runner
whose native binary is missing or for another architecture must fail the run
after the other VMs finish.
"""

import os
import platform
import struct
import re
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

SCRIPTS = Path(__file__).parent
REPO = SCRIPTS.parent


def elf(machine, bits=64):
    ident = b"\x7fELF" + bytes([1 if bits == 32 else 2, 1, 1]) + bytes(9)
    return ident + struct.pack("<HH", 2, machine) + bytes(44)


HOST_MACHINE = {"x86_64": 62, "aarch64": 183, "arm64": 183}[platform.machine()]
I386 = elf(3, bits=32)


def run_all(vms, runners, binaries=None, stale=(), machine=None):
    """Run run-all.sh with fake runner scripts {vm: exit status}, binaries
    {path under /bench: contents} and files already in the run directory (a
    name with a slash makes a directory). /opt/jdk-25 becomes /bench/jdk-25,
    /bench/path is on PATH, and machine overrides what uname -m prints.
    The result's `files` lists the run directory afterwards."""
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        bench = root / "bench"
        (bench / "scripts").mkdir(parents=True)
        (bench / "data" / "plutus_use_cases").mkdir(parents=True)
        (bench / "data" / "plutus_use_cases" / "one.flat").write_bytes(b"stub")
        for tree in ("parsers", "report"):
            shutil.copytree(REPO / tree, bench / tree)
        for helper in ("select_corpus.py", "check-elf-arch.sh"):
            shutil.copy(SCRIPTS / helper, bench / "scripts")
        for path, content in (binaries or {}).items():
            target = bench / path
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(content)
            target.chmod(0o755)
        for vm, status in runners.items():
            runner = bench / "scripts" / f"run-{vm}.sh"
            runner.write_text(f'#!/bin/bash\necho "fake {vm}"\nexit {status}\n')
        text = re.sub(
            r"(?<!\w)/bench(?=[/\"\s])", str(bench), (SCRIPTS / "run-all.sh").read_text()
        ).replace("/opt/jdk-25/", f"{bench}/jdk-25/")
        script = root / "run-all.sh"
        script.write_text(text)
        run_dir = root / "results" / "run"
        run_dir.mkdir(parents=True)
        for name in stale:
            (run_dir / name).parent.mkdir(exist_ok=True)
            (run_dir / name).write_text("stale\n")
        path = bench / "path"
        path.mkdir(exist_ok=True)
        if machine:
            uname = path / "uname"
            uname.write_text(f'#!/bin/sh\n[ "$1" = -m ] && echo {machine} || echo test\n')
            uname.chmod(0o755)
        env = {
            **os.environ,
            "PATH": f"{path}:{os.environ['PATH']}",
            "PYTHON_VERSION": "0.0-test",
            "RUN_DIR": str(run_dir),
            "BENCH_VMS": ",".join(vms),
            "HOST_CPU": "test",
        }
        result = subprocess.run(
            ["bash", str(script)], capture_output=True, text=True, env=env, cwd=root,
        )
        result.files = {f.name for f in run_dir.iterdir()}
        return result


class RunAllTests(unittest.TestCase):
    def test_failing_programs_do_not_fail_the_run(self):
        result = run_all(["good", "someprograms"], {"good": 0, "someprograms": 1})
        out = result.stdout + result.stderr
        self.assertEqual(result.returncode, 0, out)
        self.assertIn("FAIL: someprograms exited with code 1", out)

    def test_wrong_architecture_binary_fails_the_run_after_the_others_finish(self):
        result = run_all(
            ["aiken", "good"], {"aiken": 0, "good": 0},
            {"aiken/bin/aiken-bench": I386},
        )
        out = result.stdout + result.stderr
        self.assertEqual(result.returncode, 4, out)
        self.assertIn("machine 3", out)
        self.assertIn("ERROR: aiken cannot run its benchmark binary", out)
        self.assertIn("no usable benchmark binary for: aiken", out)
        self.assertNotIn("fake aiken", out)  # its runner never ran
        self.assertIn("OK: good completed", out)  # the other VM still did

    def test_missing_binary_fails_the_run(self):
        result = run_all(["plutuz"], {"plutuz": 0})
        out = result.stdout + result.stderr
        self.assertEqual(result.returncode, 4, out)
        self.assertIn("no such file", out)
        self.assertIn("no usable benchmark binary for: plutuz", out)

    def test_host_architecture_binaries_run_every_native_vm(self):
        vms = {
            "aiken": ["aiken/bin/aiken-bench"],
            "amaru-uplc": ["amaru-uplc/bin/use_cases"],
            "plutigo": ["plutigo/plutigo-bench"],
            "plutuz": ["plutuz/zig-out/bin/bench"],
            "haskell": ["haskell/bin/validation", "haskell/bin/validation-flat"],
            "llvm-uplc-jit": ["llvm-uplc/uplcbench"],
            "plutus-machine-aot": ["plutus-machine/bench/bench-aot"],
            "opshin": ["path/python0.0-test"],
            "julc-java": ["jdk-25/bin/java"],
        }
        binaries = {p: elf(HOST_MACHINE) for paths in vms.values() for p in paths}
        result = run_all(list(vms), {vm: 0 for vm in vms}, binaries)
        out = result.stdout + result.stderr
        self.assertEqual(result.returncode, 0, out)
        for vm in vms:
            self.assertIn(f"OK: {vm} completed", out)

    def test_vm_without_a_listed_binary_is_not_checked(self):
        result = run_all(["bean"], {"bean": 1})
        out = result.stdout + result.stderr
        self.assertEqual(result.returncode, 0, out)
        self.assertIn("FAIL: bean exited with code 1", out)

    def test_nash_is_required_on_x86_64_only(self):
        # The arm64 image is built without the nash driver.
        result = run_all(["nash"], {"nash": 1}, machine="aarch64")
        out = result.stdout + result.stderr
        self.assertEqual(result.returncode, 0, out)
        self.assertIn("FAIL: nash exited with code 1", out)

        result = run_all(["nash"], {"nash": 0}, machine="x86_64")
        out = result.stdout + result.stderr
        self.assertEqual(result.returncode, 4, out)
        self.assertIn("no usable benchmark binary for: nash", out)

    def test_wrong_architecture_opshin_python_fails_the_run(self):
        result = run_all(["opshin"], {"opshin": 0}, {"path/python0.0-test": I386})
        out = result.stdout + result.stderr
        self.assertEqual(result.returncode, 4, out)
        self.assertIn("no usable benchmark binary for: opshin", out)

    def test_unusable_vm_leaves_no_results_from_an_earlier_run(self):
        # versions.csv already names the new revision, so rows kept from an
        # earlier run would be reported as measurements of it.
        result = run_all(
            ["plutuz"], {"plutuz": 0},
            stale=["plutuz.csv", "plutuz-eval.csv", "aiken.csv"],
        )
        self.assertEqual(result.returncode, 4, result.stdout + result.stderr)
        self.assertNotIn("plutuz.csv", result.files)
        self.assertNotIn("plutuz-eval.csv", result.files)
        self.assertIn("aiken.csv", result.files)

    def test_wrong_architecture_julc_jdk_fails_the_run(self):
        result = run_all(["julc-java"], {"julc-java": 0}, {"jdk-25/bin/java": I386})
        out = result.stdout + result.stderr
        self.assertEqual(result.returncode, 4, out)
        self.assertIn("no usable benchmark binary for: julc-java", out)
        self.assertNotIn("fake julc-java", out)

    def test_unusable_vm_leaves_none_of_its_runner_outputs(self):
        # What each run-<vm>.sh writes to the run directory.
        tiers = ("", "-eval")
        logs = {
            vm: [f"{vm}{t}{kind}" for t in tiers for kind in (".csv", "-raw.log")]
            for vm in ("aiken", "amaru-uplc", "plutigo", "plutuz", "haskell",
                       "opshin", "nash", "plutus-machine-aot")
        }
        for vm in ("aiken", "amaru-uplc"):
            logs[vm] += [f"criterion-output-{vm}{t}/estimates.json" for t in tiers]
        for vm in ("plutuz", "nash", "plutus-machine-aot"):
            logs[vm] += [f"{vm}{t}-raw.json" for t in tiers]
        logs["haskell"] += [f"haskell{t}-criterion.csv" for t in tiers]
        logs["llvm-uplc-jit"] = [
            "llvm-uplc-jit-eval.csv", "llvm-uplc-jit-raw.log", "llvm-uplc-jit-raw.json",
        ]
        logs["julc-java"] = [
            "julc-java-eval.csv", "julc-java-raw.log", "julc-java-jmh.csv",
        ]
        for vm, outputs in logs.items():
            with self.subTest(vm=vm):
                others = [f for v, fs in logs.items() if v != vm for f in fs]
                others += ["plutus-machine.csv", "bean-jmh.csv"]
                # No binaries exist, so the VM is unusable.
                result = run_all(
                    [vm], {vm: 0}, stale=outputs + others, machine="x86_64",
                )
                self.assertEqual(result.returncode, 4, result.stdout + result.stderr)
                left = {f.split("/")[0] for f in outputs} & result.files
                self.assertEqual(left, set())
                kept = {f.split("/")[0] for f in others}
                self.assertEqual(kept - result.files, set())

    def test_runtime_mismatch_still_aborts_immediately(self):
        result = run_all(["mismatch", "good"], {"mismatch": 3, "good": 0})
        out = result.stdout + result.stderr
        self.assertEqual(result.returncode, 3, out)
        self.assertNotIn("fake good", out)


if __name__ == "__main__":
    unittest.main()
