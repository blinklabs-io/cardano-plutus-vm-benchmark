import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest


class PeerUpdateTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        script = Path(__file__).with_name("update-pins.sh").read_text()
        cls.program = script.split("node <<'JS'\n", 1)[1].split("\nJS\n", 1)[0]

    def run_update(self, peer_response, version_response=None, failed=False):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            package = {"dependencies": {"@harmoniclabs/uplc": "2.0.7", "other": "1.0.0"}}
            manifest = root / "package.json"
            manifest.write_text(json.dumps(package))
            npm = root / "npm"
            npm.write_text("""#!/usr/bin/env python3
import json, os, sys
if os.environ['NPM_VIEW_FAIL'] == '1':
    sys.exit(17)
responses = json.loads(os.environ['NPM_VIEW_RESPONSES'])
sys.stdout.write(responses[sys.argv[2] + ' ' + sys.argv[3]])
""")
            npm.chmod(0o755)
            responses = {"@harmoniclabs/plutus-machine@3.1.0 peerDependencies": peer_response}
            if version_response is not None:
                responses["@harmoniclabs/uplc@^2.0.8 version"] = version_response
            result = subprocess.run(
                ["node"], input=self.program, text=True, capture_output=True,
                cwd=root, env={**os.environ, "PM": "3.1.0", "PATH": str(root) + os.pathsep + os.environ["PATH"],
                               "NPM_VIEW_RESPONSES": json.dumps(responses), "NPM_VIEW_FAIL": str(int(failed))},
            )
            return result, json.loads(manifest.read_text()), package

    def test_missing_peer_dependencies(self):
        for response in ("", " \n\t", "null", "{}"):
            with self.subTest(response=response):
                result, actual, original = self.run_update(response)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertEqual(actual, original)

    def test_highest_semantic_version(self):
        cases = [
            (["2.0.8", "2.1.0", "2.0.9"], "2.1.0"),
            (["2.0.10", "2.0.9"], "2.0.10"),
            (["2.10.0", "2.9.99"], "2.10.0"),
            (["10.0.0", "9.99.99"], "10.0.0"),
            (["2.1.0", "2.1.0-rc.10"], "2.1.0"),
            (["2.1.0-rc.10", "2.1.0-rc.2"], "2.1.0-rc.10"),
            (["2.1.0-alpha.beta", "2.1.0-alpha.1"], "2.1.0-alpha.beta"),
            (["2.1.0-alpha.1", "2.1.0-alpha"], "2.1.0-alpha.1"),
            (["2.1.0-a-b", "2.1.0-a-a"], "2.1.0-a-b"),
            (["2.1.0+build.9", "2.1.0+build.1"], "2.1.0+build.9"),
            (["2.0.8"], "2.0.8"),
            ("2.0.8", "2.0.8"),
        ]
        for versions, expected in cases:
            with self.subTest(versions=versions):
                result, actual, _ = self.run_update(
                    json.dumps({"@harmoniclabs/uplc": "^2.0.8", "unused": "*"}), json.dumps(versions)
                )
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertEqual(actual["dependencies"]["@harmoniclabs/uplc"], expected)
                self.assertEqual(actual["dependencies"]["other"], "1.0.0")
                self.assertNotIn("unused", actual["dependencies"])

    def test_lookup_failures_remain_fatal(self):
        for peer_response, versions, failed, message in [
            ("{}", None, True, "Command failed: npm view"),
            ("not JSON", None, False, "SyntaxError"),
            ('{"@harmoniclabs/uplc":"^2.0.8"}', "[]", False,
             "no @harmoniclabs/uplc version matches ^2.0.8"),
        ]:
            with self.subTest(peer_response=peer_response, versions=versions, failed=failed):
                result, actual, original = self.run_update(peer_response, versions, failed)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn(message, result.stderr)
                self.assertEqual(actual, original)


class BloodPinTests(unittest.TestCase):
    """Runs the whole script against stubbed git and curl."""

    SHA = "a" * 40
    OLD_SHA = "b" * 40
    ARCHIVE = b"blood archive"
    CI = 'env:\n  BLOOD_VERSION: "0.0.25"\n\njobs:\n  blood:\n    key: ${{ env.BLOOD_VERSION }}\n'

    def run_script(self, ci):
        """Run update-pins.sh; `ci` is nash's workflow, or None when it is absent."""
        script = Path(__file__).with_name("update-pins.sh").resolve()
        vms = script.read_text().split("GIT_VMS=(", 1)[1].split(")", 1)[0].split()
        env = "".join(f"{vm}_REPO=https://example.invalid/{vm}\n{vm}_SHA={self.SHA}\n" for vm in vms)
        env = env.replace(f"NASH_SHA={self.SHA}", f"NASH_SHA={self.OLD_SHA}")
        env += "BLOOD_VERSION=0.0.24\nBLOOD_SHA256=old\n"
        env += "AMARU_UPLC_VERSION=1.0.0\nAMARU_UPLC_REPO=x\n"
        env += "PLUTUS_MACHINE_VERSION=3.1.0\nPLUTUS_MACHINE_REPO=x\n"
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "pins.env").write_text(env)
            (root / "Dockerfile").write_text("")
            bindir = root / "bin"
            bindir.mkdir()
            urls = root / "urls"
            stubs = {
                "git": f"""#!/usr/bin/env python3
import sys
if "--symref" in sys.argv:
    print("ref: refs/heads/main\\tHEAD")
if "--tags" not in sys.argv:
    print("{self.SHA}\\tHEAD")
""",
                "curl": f"""#!/usr/bin/env python3
import sys
url = sys.argv[-1]
open({str(urls)!r}, "a").write(url + "\\n")
ci = {ci!r}
if "/orbistry/nash/" in url:
    if ci is None:
        sys.exit(22)
    sys.stdout.write(ci)
elif "/blood/releases/" in url:
    sys.stdout.buffer.write({self.ARCHIVE!r})
elif "crates.io" in url:
    print('{{"crate": {{"max_version": "1.0.0"}}}}')
else:
    print('{{"time": {{"3.1.0": "2026-01-01"}}}}')
""",
                "docker": "#!/bin/sh\nexit 97\n",
            }
            for name, body in stubs.items():
                (bindir / name).write_text(body)
                (bindir / name).chmod(0o755)
            result = subprocess.run(
                ["bash", str(script)], text=True, capture_output=True, cwd=root,
                env={**os.environ, "PATH": str(bindir) + os.pathsep + os.environ["PATH"]},
            )
            pins = dict(
                line.split("=", 1) for line in (root / "pins.env").read_text().splitlines()
                if "=" in line and not line.startswith("#")
            )
            return result, pins, urls.read_text().splitlines()

    def test_blood_follows_the_pinned_nash_revision(self):
        result, pins, urls = self.run_script(self.CI)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(pins["NASH_SHA"], self.SHA)
        self.assertEqual(pins["BLOOD_VERSION"], "0.0.25")
        self.assertEqual(pins["BLOOD_SHA256"], hashlib.sha256(self.ARCHIVE).hexdigest())
        self.assertIn(
            f"https://raw.githubusercontent.com/orbistry/nash/{self.SHA}/.github/workflows/ci.yml", urls
        )
        self.assertIn("/v0.0.25/blood-0.0.25-linux-x86_64.tar.gz", "\n".join(urls))

    def test_missing_nash_workflow_or_version_keeps_the_nash_and_blood_pins(self):
        for ci, message in [
            (None, "BLOOD: cannot fetch nash CI at " + self.SHA),
            ("jobs: {}\n", "BLOOD: no BLOOD_VERSION in nash CI at " + self.SHA),
        ]:
            with self.subTest(ci=ci):
                result, pins, _ = self.run_script(ci)
                self.assertEqual(result.returncode, 1, result.stderr)
                self.assertIn(message, result.stderr)
                self.assertEqual(pins["NASH_SHA"], self.OLD_SHA)
                self.assertEqual(pins["BLOOD_VERSION"], "0.0.24")
                self.assertEqual(pins["BLOOD_SHA256"], "old")


class PinFileTests(unittest.TestCase):
    def test_refuses_to_run_without_the_pin_file(self):
        script = Path(__file__).with_name("update-pins.sh").resolve()
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "Dockerfile").write_text("")
            (root / ".env").write_text("NASH_SHA=x\n")  # the old name is not a pin file
            result = subprocess.run(
                ["bash", str(script)], text=True, capture_output=True, cwd=root,
            )
            self.assertEqual(result.returncode, 1, result.stderr)
            self.assertIn("pins.env or Dockerfile not found", result.stderr)
            self.assertEqual((root / ".env").read_text(), "NASH_SHA=x\n")


if __name__ == "__main__":
    unittest.main()
