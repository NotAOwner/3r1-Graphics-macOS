#!/usr/bin/env python3
"""Game-free test: Setup.command's source preflight fails fast and never falls back."""

import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
COMMON = "scripts/graphics-v5-common.sh"


@unittest.skipIf(os.name == "nt" or not shutil.which("bash") or not shutil.which("git"),
                 "POSIX bash and git required")
class TestSetupSourcePreflight(unittest.TestCase):
    def run_check(self, repo: str, home: str) -> subprocess.CompletedProcess:
        env = dict(os.environ, GRAPHICS_V5_HOME=home, GIT_TERMINAL_PROMPT="0")
        return subprocess.run(
            ["bash", "-c", 'source "$1"; require_source_available "$2"; echo reachable',
             "_", COMMON, repo],
            cwd=REPO_ROOT, env=env, capture_output=True, text=True, check=False, timeout=60,
        )

    def test_missing_source_fails_with_issue_reference(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            result = self.run_check(str(Path(tmp) / "no-such-checkout"), tmp)
            self.assertNotEqual(result.returncode, 0)
            self.assertNotIn("reachable", result.stdout)
            self.assertIn("issue #51", result.stderr)
            self.assertIn("No runtime installed or modified", result.stderr)

    def test_local_checkout_passes(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            repo = Path(tmp) / "checkout"
            repo.mkdir()
            git = ["git", "-C", str(repo), "-c", "user.name=t", "-c", "user.email=t@example.invalid"]
            subprocess.run(["git", "init", "-q", str(repo)], check=True)
            (repo / "f").write_text("x", encoding="utf-8")
            subprocess.run([*git, "add", "f"], check=True)
            subprocess.run([*git, "commit", "-q", "-m", "init"], check=True)
            result = self.run_check(str(repo), tmp)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertIn("reachable", result.stdout)

    def test_preflight_runs_before_toolchain_and_dxc_prompt(self) -> None:
        text = (REPO_ROOT / "Setup.command").read_text(encoding="utf-8")
        check = text.index('require_source_available "$SOURCE_REPO"')
        self.assertLess(check, text.index("DirectX Shader Compiler"))
        self.assertLess(check, text.index("rustup toolchain install"))


if __name__ == "__main__":
    unittest.main()
