#!/usr/bin/env python3
"""Game-free regression tests for opt-in macOS Rosetta wide-stores & perf patches."""

import hashlib
import os
import shutil
import stat
import subprocess
import tempfile
import unittest
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
SETUP_COMMAND = REPO_ROOT / "Setup.command"
PLAY_COMMAND = REPO_ROOT / "Play.command"
WIDE_PATCH = REPO_ROOT / "docs" / "graphics-v5-rosetta-wide-stores.patch"
PERF_PATCH = REPO_ROOT / "docs" / "graphics-v5-macos-perf.patch"


def _find_bash() -> str | None:
    """Resolve Git for Windows' bash on Windows (not WSL's System32 stub), PATH's elsewhere."""
    if os.name != "nt":
        return shutil.which("bash")
    git = shutil.which("git")
    if git:
        folder = os.path.dirname(os.path.realpath(git))
        for _ in range(3):
            folder = os.path.dirname(folder)
            for candidate in (
                os.path.join(folder, "bin", "bash.exe"),
                os.path.join(folder, "usr", "bin", "bash.exe"),
            ):
                if os.path.isfile(candidate):
                    return candidate
    return None


class TestMacosPerfPatches(unittest.TestCase):
    def test_bash_syntax(self) -> None:
        bash = _find_bash()
        if not bash:
            self.skipTest("bash not available")
        for script in (SETUP_COMMAND, PLAY_COMMAND):
            rel = script.relative_to(REPO_ROOT).as_posix()
            res = subprocess.run([bash, "-n", rel], cwd=REPO_ROOT, capture_output=True, text=True, check=False)
            self.assertEqual(res.returncode, 0, f"{script}: {res.stderr}")

    def test_patch_files_are_present_and_well_formed(self) -> None:
        for patch in (WIDE_PATCH, PERF_PATCH):
            self.assertTrue(patch.is_file(), f"missing patch {patch}")
            text = patch.read_text(encoding="utf-8")
            self.assertIn("diff --git ", text)
            self.assertIn("+++ b/", text)
            self.assertNotIn("/Users/", text)

        wide_text = WIDE_PATCH.read_text(encoding="utf-8")
        self.assertIn("+++ b/crates/victory-loader/src/wide.rs", wide_text)
        self.assertIn("+++ b/xtask/src/wide_stores.rs", wide_text)

        perf_text = PERF_PATCH.read_text(encoding="utf-8")
        self.assertIn("+++ b/crates/victory-gpu/src/read_mostly.rs", perf_text)
        self.assertIn("+++ b/crates/victory-gpu/src/list_copies.rs", perf_text)
        self.assertIn("+++ b/crates/victory-gpu/src/descriptor/host.rs", perf_text)
        self.assertIn("+++ b/crates/victory-gpu/src/safecopy.rs", perf_text)
        self.assertIn("+++ b/crates/victory-gpu/src/frame.rs", perf_text)
        self.assertIn("+++ b/crates/victory-gpu/src/machalias.rs", perf_text)
        self.assertIn("+++ b/crates/victory-gpu/src/ambient.rs", perf_text)
        self.assertIn("+++ b/crates/victory-gpu/src/gpu_profile.rs", perf_text)
        self.assertIn("+++ b/crates/victory-gpu/src/pipeline/make.rs", perf_text)
        self.assertIn("+++ b/crates/victory-gpu/src/pipeline/library.rs", perf_text)
        self.assertIn("+++ b/crates/victory-gpu/src/texback.rs", perf_text)
        self.assertIn("VICTORY_PIPELINE_WORLD_WORKERS", perf_text)
        self.assertIn("VICTORY_INDIRECT_CARD_BUDGET", perf_text)
        self.assertIn("ReadbackBuffer", perf_text)
        self.assertIn("+++ b/crates/victory-shader/src/emit/lower.rs", perf_text)
        self.assertIn("+++ b/crates/victory-shader/src/emit/intersect.rs", perf_text)
        self.assertIn("+++ b/crates/victory-shader/src/emit/bitcode/opt.rs", perf_text)
        self.assertIn("+++ b/crates/victory-shader/src/emit/mesh_varyings.rs", perf_text)
        # Must not touch shader_cache.rs, revert base patch's ordinary mesh recovery,
        # include benchmark-only gameinput, or include removed dead-RT skip hacks.
        self.assertNotIn("+++ b/crates/victory-gpu/src/shader_cache.rs", perf_text)
        self.assertNotIn("3r1 GRAPHICS V1: ordinary mesh recovered", perf_text)
        self.assertNotIn("crates/victory-hle/src/modules/gameinput.rs", perf_text)
        self.assertNotIn("VICTORY_SKIP_DEAD_RT", perf_text)
        self.assertNotIn("VICTORY_SKIP_HASHES", perf_text)

    @unittest.skipUnless(
        Path("/usr/bin/caffeinate").is_file() and Path("/usr/bin/shasum").is_file(),
        "macOS /usr/bin/caffeinate and /usr/bin/shasum required",
    )
    def test_play_command_opt_in_perf_flags_preserve_default_profile(self) -> None:
        with tempfile.TemporaryDirectory(prefix="macos perf test ") as tmp:
            root = Path(tmp)
            state = root / "GraphicsV5"
            perf_state = root / "GraphicsV5-macos-perf"
            bottles = root / "Bottles"
            bottle = "GraphicsV5"
            (bottles / bottle / "drive_c").mkdir(parents=True)
            game_dir = root / "Game"
            game_dir.mkdir(parents=True)
            (game_dir / "game_scarlett_master.exe").write_bytes(b"stub")

            for profile_state in (state, perf_state):
                bin_dir = profile_state / "bin"
                bin_dir.mkdir(parents=True)
                checksums = []
                for name in ("victory.exe", "dxcompiler.dll", "dxil.dll"):
                    payload = f"stub-{name}\n".encode()
                    (bin_dir / name).write_bytes(payload)
                    digest = hashlib.sha256(payload).hexdigest()
                    checksums.append(f"{digest}  {name}\n")
                (bin_dir / "runtime.sha256").write_text("".join(checksums), encoding="utf-8")
                (profile_state / "settings").write_text(f"{game_dir}\n{bottle}\n\n", encoding="utf-8")

            cx_app = root / "CrossOver.app"
            wine = cx_app / "Contents" / "SharedSupport" / "CrossOver" / "bin" / "wine"
            wine.parent.mkdir(parents=True)
            env_dump = root / "wine_env.txt"
            wine.write_text(
                "#!/bin/sh\n"
                f'env | sort > "{env_dump}"\n'
                "exit 0\n",
                encoding="utf-8",
            )
            wine.chmod(wine.stat().st_mode | stat.S_IXUSR)

            env = os.environ.copy()
            env["GRAPHICS_V5_HOME"] = str(state)
            env["GRAPHICS_V5_BOTTLES"] = str(bottles)
            env["GRAPHICS_V5_CROSSOVER_APP"] = str(cx_app)
            env.pop("VICTORY_FPS_LIMIT", None)

            # Default profile: unchanged (even if VICTORY_FPS_LIMIT is set in caller env)
            default_call_env = env.copy()
            default_call_env["VICTORY_FPS_LIMIT"] = "0"
            res = subprocess.run(
                ["bash", str(PLAY_COMMAND)],
                env=default_call_env,
                capture_output=True,
                text=True,
                check=False,
            )
            self.assertEqual(res.returncode, 0, f"stdout={res.stdout}\nstderr={res.stderr}")
            default_env = env_dump.read_text(encoding="utf-8")
            self.assertIn("VICTORY_INDIRECT_BATCH=1\n", default_env)
            self.assertNotIn("VICTORY_THIN=1\n", default_env)
            self.assertNotIn("VICTORY_WAIT_RESIDENT=0\n", default_env)
            self.assertNotIn("VICTORY_ALIAS_HOLES=1\n", default_env)
            self.assertNotIn("VICTORY_RELAY=1\n", default_env)
            self.assertNotIn("VICTORY_RDNA_FLOAT=", default_env)
            self.assertNotIn("VICTORY_FPS_LIMIT=", default_env)

            # Opt-in --macos-perf profile (isolated sibling state, title 30 FPS cap honored by default)
            res = subprocess.run(
                ["bash", str(PLAY_COMMAND), "--macos-perf"],
                env=env,
                capture_output=True,
                text=True,
                check=False,
            )
            self.assertEqual(res.returncode, 0, f"stdout={res.stdout}\nstderr={res.stderr}")
            perf_env = env_dump.read_text(encoding="utf-8")
            self.assertIn(f"VICTORY_CACHE_DIR=Z:{perf_state}/cache\n", perf_env)
            for expected in (
                "VICTORY_WAIT_RESIDENT=0",
                "VICTORY_TEXTURE_NO_WAIT=1",
                "VICTORY_WIDE_SPIN=150",
                "VICTORY_INDIRECT_BATCH=2",
                "VICTORY_LIST_FAST=1",
                "VICTORY_PIPELINE_EVERY_DRAW=0",
                "VICTORY_THIN=1",
                "VICTORY_THIN_MAC=1",
                "VICTORY_THIN_THREADS=10",
                "VICTORY_LATE_WAIT_LISTS=1024",
                "VICTORY_HEAP_SYNC_EARLY=0",
                "VICTORY_EARLY_TEXTURES_MS=6",
                "VICTORY_ALIAS_HOLES=1",
                "VICTORY_RELAY=1",
                "VICTORY_RDNA_FLOAT=15",
            ):
                self.assertIn(f"{expected}\n", perf_env)
            self.assertNotIn("VICTORY_FPS_LIMIT=", perf_env)

            # Opt-in --macos-perf profile with explicit VICTORY_FPS_LIMIT=0 override
            uncap_env = env.copy()
            uncap_env["VICTORY_FPS_LIMIT"] = "0"
            res = subprocess.run(
                ["bash", str(PLAY_COMMAND), "--macos-perf"],
                env=uncap_env,
                capture_output=True,
                text=True,
                check=False,
            )
            self.assertEqual(res.returncode, 0, f"stdout={res.stdout}\nstderr={res.stderr}")
            self.assertIn("VICTORY_FPS_LIMIT=0\n", env_dump.read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
