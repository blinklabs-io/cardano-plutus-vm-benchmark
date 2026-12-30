import json
import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def read_pins():
    return dict(
        line.split("=", 1) for line in (ROOT / "pins.env").read_text().splitlines()
        if "=" in line and not line.startswith("#")
    )


def has_compose():
    return shutil.which("docker") is not None and subprocess.run(
        ["docker", "compose", "version"], capture_output=True,
    ).returncode == 0


@unittest.skipUnless(has_compose(), "docker compose is not available")
class ComposePinTests(unittest.TestCase):
    def render(self, *flags, **extra):
        pins = read_pins()
        env = {k: v for k, v in os.environ.items() if k not in pins}
        env.update(extra)
        return subprocess.run(
            ["docker", "compose", *flags, "config", "--format", "json"],
            text=True, capture_output=True, cwd=ROOT, env=env,
        )

    def test_pin_file_fills_every_build_arg(self):
        result = self.render("--env-file", "pins.env")
        self.assertEqual(result.returncode, 0, result.stderr)
        pins = read_pins()
        args = json.loads(result.stdout)["services"]["benchmark"]["build"]["args"]
        self.assertEqual(args, {name: pins.get(name) for name in args})
        self.assertNotIn(None, args.values())

    def test_missing_pin_file_flag_is_an_error(self):
        result = self.render("--env-file", os.devnull)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("pass --env-file pins.env", result.stderr)

    def test_overriding_one_pin_does_not_hide_the_missing_flag(self):
        for name in (n for n in read_pins() if n.endswith("_SHA")):
            with self.subTest(name=name):
                result = self.render("--env-file", os.devnull, **{name: "x"})
                self.assertNotEqual(result.returncode, 0)


class RunScriptTests(unittest.TestCase):
    def test_finds_the_pin_file_from_another_directory(self):
        with tempfile.TemporaryDirectory() as directory:
            docker = Path(directory) / "docker"
            docker.write_text('#!/bin/sh\npwd -P\nprintf "%s\\n" "$@"\n')
            docker.chmod(0o755)
            result = subprocess.run(
                ["bash", str(ROOT / "run.sh"), "extra"],
                text=True, capture_output=True, cwd=directory,
                env={**os.environ, "PATH": directory + os.pathsep + os.environ["PATH"]},
            )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(
            result.stdout.splitlines(),
            [str(ROOT), "compose", "--env-file", "pins.env",
             "run", "--rm", "benchmark", "extra"],
        )


if __name__ == "__main__":
    unittest.main()
