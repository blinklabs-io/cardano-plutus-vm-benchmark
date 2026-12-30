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


def run_all(vms, runners, binaries=None):
    """Run run-all.sh with fake runner scripts {vm: exit status} and binaries
    {path under /bench: contents}."""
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
        )
        script = root / "run-all.sh"
        script.write_text(text)
        results = root / "results"
        results.mkdir()
        env = {
            **os.environ,
            "RESULTS_DIR": str(results),
            "BENCH_VMS": ",".join(vms),
            "HOST_CPU": "test",
        }
        return subprocess.run(
            ["bash", str(script)], capture_output=True, text=True, env=env, cwd=root,
        )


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
        }
        binaries = {p: elf(HOST_MACHINE) for paths in vms.values() for p in paths}
        result = run_all(list(vms), {vm: 0 for vm in vms}, binaries)
        out = result.stdout + result.stderr
        self.assertEqual(result.returncode, 0, out)
        for vm in vms:
            self.assertIn(f"OK: {vm} completed", out)

    def test_vm_without_a_listed_binary_is_not_checked(self):
        # nash is absent on arm64 by design; managed-runtime VMs have no ELF.
        result = run_all(["nash"], {"nash": 1})
        out = result.stdout + result.stderr
        self.assertEqual(result.returncode, 0, out)
        self.assertIn("FAIL: nash exited with code 1", out)

    def test_runtime_mismatch_still_aborts_immediately(self):
        result = run_all(["mismatch", "good"], {"mismatch": 3, "good": 0})
        out = result.stdout + result.stderr
        self.assertEqual(result.returncode, 3, out)
        self.assertNotIn("fake good", out)


if __name__ == "__main__":
    unittest.main()
