"""Run the pinned VIctory patch's planner against the Wave 14 reference."""

import argparse
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
PATCH = ROOT / "docs/graphics-wave15.1.1-descriptor-jobs.patch"
MODULE = "crates/victory-gpu/src/descriptor/dirty_jobs.rs"


def run_fixture(rustc: str, benchmark: bool = False) -> None:
    with tempfile.TemporaryDirectory(prefix="wave15-jobs-") as directory:
        work = Path(directory)
        subprocess.run(["git", "apply", f"--include={MODULE}", str(PATCH)], cwd=work, check=True)
        shutil.copyfile(work / MODULE, work / "dirty_jobs.rs")
        shutil.copyfile(ROOT / "tests/wave15_descriptor_jobs.rs", work / "fixture.rs")
        executable = work / ("fixture.exe" if os.name == "nt" else "fixture")
        subprocess.run(
            [rustc, "--edition=2024", "-O", "fixture.rs", "-o", str(executable)], cwd=work, check=True
        )
        subprocess.run([str(executable), *(["--benchmark"] if benchmark else [])], cwd=work, check=True)


class Wave15DescriptorJobs(unittest.TestCase):
    @unittest.skipUnless(shutil.which("rustc"), "Rust compiler unavailable")
    def test_wave14_equivalence(self):
        run_fixture(shutil.which("rustc"))


if __name__ == "__main__":
    if "--benchmark" in sys.argv:
        parser = argparse.ArgumentParser(description=__doc__)
        parser.add_argument("--benchmark", action="store_true")
        parser.add_argument("--rustc", default="rustc")
        args = parser.parse_args()
        run_fixture(args.rustc, args.benchmark)
    else:
        unittest.main()
