# Graphics V5 runtime: build manifest and opt-in reproducibility check

The runtime that `Setup.command` builds (`victory.exe`) is not bit-identical across machines or accounts. The
`runtime.sha256` file it writes is a **local integrity check**: it shows that your installed files haven't changed
since your own setup. It is not a hash anyone else can expect to match. This page covers two things:

- the manifest Setup now writes beside the runtime;
- an opt-in check that tests whether the build reproduces.

Neither changes the runtime, `runtime.sha256`, the launch settings or anything else that `Play.command` uses.

## Why two builds differ

Measured on a VIctory `d28238f` build with the two Graphics V5 patches (see #22):

| Source of difference | Where it is in the executable | Handled by |
| --- | --- | --- |
| The build directory. `debug = "line-tables-only"` in upstream `[profile.release]` records source paths | line tables and panic locations | same `--work-dir` on every build |
| `env!("CARGO_MANIFEST_DIR")`, which the runtime compiles in for its source-tree guard (`victory-core/src/policy.rs`: it refuses game-derived output inside the tree it was built from) | `.rdata` | same `--work-dir` on every build; `--remap-path-prefix` does **not** change it |
| The Cargo registry path (`~/.cargo/registry/...`) and the Rust sysroot | line tables and panic locations | `--remap-path-prefix` for `CARGO_HOME` and the sysroot |
| The PE link timestamp | COFF header | `-Wl,--no-insert-timestamp` |
| Temporary object names (`rustcXXXXXX`) in the COFF symbol table | symbol table, outside every section | compare stripped copies (`objcopy --strip-all`) |
| `objcopy` itself, which stamps the stripped copy with the current time | COFF header of the stripped copy | `SOURCE_DATE_EPOCH=0` for that one command |

The source-tree guard is why the check builds in one fixed directory instead of remapping the build path. Remapping
it would leave `env!("CARGO_MANIFEST_DIR")` unchanged, so the two builds would still differ. And a build placed
anywhere else would point its guard at that other place.

## The manifest

After a fresh build, Setup writes `build-manifest.txt` next to `runtime.sha256` in the runtime folder. It lists:

- the upstream URL and pinned revision;
- each patch with its SHA-256, in the order applied;
- `rustc`, its host, `cargo`, the MinGW linker and binutils versions;
- the build command, the release profile setting and `RUSTFLAGS`, if any were set;
- the SHA-256 of the unstripped `victory.exe`.

It names no user, game or build paths. It is **not** listed in `runtime.sha256`, so `Play.command`'s integrity
check is unchanged. Runtimes installed before this change have no manifest. Setup only builds when the runtime
folder is missing; use `GRAPHICS_V5_HOME` to build a second, separate installation if you want one with a manifest.

## The opt-in check

```bash
bash scripts/graphics-v5-repro-check.sh --work-dir /absolute/path/without/spaces --runs 2
```

The script:

- builds the pinned revision with the same patches `--runs` times. Each run starts from a clean checkout in
  `<work-dir>/src` with a fresh target directory, and with
  `-C link-arg=-Wl,--no-insert-timestamp --remap-path-prefix=<CARGO_HOME>=/cargo --remap-path-prefix=<rustc sysroot>=/rustc`;
- keeps each **unstripped** `victory.exe` in `<work-dir>/out/run-N/`. That is the executable you would run and
  debug, line tables included;
- makes a stripped copy of each one (`victory.stripped.exe`, `x86_64-w64-mingw32-objcopy --strip-all` with `SOURCE_DATE_EPOCH=0`) and
  compares those separately;
- writes per-section hashes for each pair of unstripped builds (`out/sections-1-N.txt`) using
  `python -I tools/pe_section_hashes.py`. Those hashes zero the timestamp, checksum and symbol-table pointer in the
  headers, so they show which section differs, if any;
- writes `<work-dir>/build-manifest.txt` and `<work-dir>/report.txt`. It exits 0 when the stripped copies match.

Options as for Setup: `--source-repo` takes a local VIctory checkout that contains the pinned revision, and
`--offline` uses only Cargo's cache.

The script sets its flags for its own builds only. It does not change Cargo's or Git's global configuration,
`~/.cargo`, the installed runtime or `runtime.sha256`. It needs no game files. The work dir must be outside any
VIctory source tree.

## Checking across accounts

1. In account A, run the check with a work dir both accounts can create at the **same absolute path**. For example,
   a directory under `/Users/Shared` that each account creates for itself, or a fresh `/tmp/victory-repro`.
2. In account B, run it with the same `--work-dir` path. Use the same revision, patches, Rust 1.98.1 and the same
   MinGW/binutils versions: compare the `rustc:`, `linker:` and `binutils:` lines of the two manifests first.
3. Compare the `stripped:` lines of the two `build-manifest.txt` files. To see where they differ, run
   `python -I tools/pe_section_hashes.py` on account A's and account B's unstripped executables.

A different work dir path is expected to change `.rdata`, through `CARGO_MANIFEST_DIR`. A different toolchain
version changes code. Report which lines differ, not only that the hashes don't match.

## What this does not do

- It does not make the default Setup build deterministic. The installed runtime is built exactly as before.
- It does not publish a hash anyone else can expect to match. A matching stripped hash across accounts is evidence
  of reproducibility under those conditions, not a reference value for the runtime.
- It says nothing about the game: no game files are read or hashed.
