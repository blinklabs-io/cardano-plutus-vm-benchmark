#!/usr/bin/env python3
"""Tests for check-elf-arch.sh.

The ELF files are hand-built headers: the check reads only e_ident and
e_machine, so a header is enough to be "a binary for machine N".
"""

import shutil
import struct
import subprocess
import tempfile
import unittest
from pathlib import Path

SCRIPTS = Path(__file__).parent
CHECK = SCRIPTS / "check-elf-arch.sh"

EM_386, EM_X86_64, EM_AARCH64 = 3, 62, 183


def elf(machine, bits=64):
    ident = b"\x7fELF" + bytes([1 if bits == 32 else 2, 1, 1]) + bytes(9)
    return ident + struct.pack("<HH", 2, machine) + bytes(44)


def check(arch, *paths):
    return subprocess.run(
        [str(CHECK), arch, *map(str, paths)], capture_output=True, text=True,
    )


class CheckElfArchTests(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.tmp)
        self.amd64 = self.tmp / "amd64"
        self.amd64.write_bytes(elf(EM_X86_64))
        self.arm64 = self.tmp / "arm64"
        self.arm64.write_bytes(elf(EM_AARCH64))
        # The binary from the 2026-12-29 run: ELF32, machine 3.
        self.i386 = self.tmp / "i386"
        self.i386.write_bytes(elf(EM_386, bits=32))

    def test_matching_architecture_passes(self):
        self.assertEqual(check("amd64", self.amd64).returncode, 0)
        self.assertEqual(check("x86_64", self.amd64).returncode, 0)
        self.assertEqual(check("arm64", self.arm64).returncode, 0)
        self.assertEqual(check("aarch64", self.arm64).returncode, 0)

    def test_i386_binary_is_rejected_for_amd64_and_arm64(self):
        for arch in ("amd64", "arm64"):
            result = check(arch, self.i386)
            self.assertEqual(result.returncode, 1, arch)
            self.assertIn("machine 3", result.stderr)
            self.assertIn(str(self.i386), result.stderr)

    def test_other_64_bit_architecture_is_rejected(self):
        self.assertEqual(check("amd64", self.arm64).returncode, 1)
        self.assertEqual(check("arm64", self.amd64).returncode, 1)

    def test_every_file_is_checked(self):
        result = check("amd64", self.amd64, self.i386)
        self.assertEqual(result.returncode, 1)
        self.assertIn(str(self.i386), result.stderr)

    def test_non_elf_and_missing_files_fail(self):
        text = self.tmp / "script.sh"
        text.write_text("#!/bin/sh\n")
        self.assertEqual(check("amd64", text).returncode, 1)
        self.assertEqual(check("amd64", self.tmp / "absent").returncode, 2)

    def test_empty_or_unknown_architecture_is_an_error(self):
        # A builder without BuildKit leaves TARGETARCH empty.
        for arch in ("", "riscv64"):
            self.assertEqual(check(arch, self.amd64).returncode, 2, arch)

    def test_host_matches_a_real_system_binary(self):
        true = shutil.which("true")
        self.assertEqual(check("host", true).returncode, 0)

    def test_host_rejects_i386(self):
        self.assertEqual(check("host", self.i386).returncode, 1)


if __name__ == "__main__":
    unittest.main()
