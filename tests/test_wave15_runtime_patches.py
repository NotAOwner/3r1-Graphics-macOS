"""Portable synthetic tests of the Wave 15.1 pipeline and submission patches."""

import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
RUSTC = shutil.which("rustc")


def run_module(patch_name: str, module: str, *arguments: str) -> None:
    with tempfile.TemporaryDirectory(prefix="wave15-runtime-tests-") as directory:
        work = Path(directory)
        patch = ROOT / "docs" / patch_name
        subprocess.run(["git", "apply", f"--include={module}", str(patch)], cwd=work, check=True)
        shutil.copyfile(work / module, work / "candidate.rs")
        (work / "fixture.rs").write_text("mod candidate;\n", encoding="utf-8", newline="\n")
        executable = work / ("fixture.exe" if os.name == "nt" else "fixture")
        subprocess.run(
            [RUSTC, "--edition=2024", "-O", "--test", "fixture.rs", "-o", str(executable)], cwd=work, check=True
        )
        subprocess.run([str(executable), *arguments], cwd=work, check=True)


def run_ordered_batching(*arguments: str) -> None:
    run_module("graphics-wave15.1.3-ordered-batching.patch",
               "crates/victory-gpu/src/host/ordered_batches.rs", *arguments)


def run_heap_ranges(*arguments: str) -> None:
    run_module("graphics-wave15.1.8-sparse-heap-ranges.patch",
               "crates/victory-gpu/src/draw/heap_ranges.rs", *arguments)


@unittest.skipUnless(RUSTC, "Rust compiler unavailable")
class Wave15RuntimePatches(unittest.TestCase):
    def test_pipeline_classification(self):
        run_module("graphics-wave15.1.2-pipeline-misses.patch", "crates/victory-gpu/src/pipeline/status.rs")

    def test_execute_batches(self):
        run_ordered_batching()

    def test_heap_range_order_and_updates(self):
        run_heap_ranges()


if __name__ == "__main__":
    if sys.argv[1:] == ["--benchmark"]:
        run_ordered_batching("--ignored", "--nocapture")
        run_heap_ranges("--ignored", "--nocapture")
    else:
        unittest.main()
