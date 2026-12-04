# Wave 15.1 · Descriptor & Pipeline Engine

Tracking issue [#47](https://github.com/fabriziodee/3r1-MetalBridge/issues/47).

## 15.1.1 · Dirty descriptor jobs

The candidate patch targets the existing VIctory source pin
`d28238f9da092b4d6a851de01ff5191cfaf295c1` after the Wave 14.1 chain.
`Tracked::take` already emits sorted, coalesced dirty ranges. The new planner
groups them in a flat range array with job offsets and skips clean heaps after
the existing retirement work. It retains the previous job boundaries, clipping,
page rounding, record comparisons, view-generation checks and host updates.

The portable fixture compares 1,028 deterministic inputs against Wave 14.1
including empty and clipped ranges, job boundaries and seeded churn. It checks
the exact range sequence in each job and that each dirty byte is included once.

```sh
RUSTUP_TOOLCHAIN=1.98.1 python3 -I tests/test_wave15_descriptor_jobs.py --benchmark
```

M1 Max, 32 GB, macOS 27.3, Rust 1.98.1. Each row represents 3,001 paired CPU
samples, alternating execution order. Throughput is the number of plans divided
by their summed durations. Timings include planner allocation and destruction.

| Workload | Median (ns), Wave 14.1 → 15.1.1 | P95 (ns), Wave 14.1 → 15.1.1 | Plans/s, Wave 14.1 → 15.1.1 |
| --- | ---: | ---: | ---: |
| 256 disjoint 4 KiB ranges | 1,584 → 708 | 1,708 → 750 | 619,063 → 1,405,543 |
| One contiguous 64 MiB range | 3,708 → 792 | 4,000 → 916 | 265,635 → 1,240,230 |
| 1,021 ranges, seed 42 | 7,208 → 2,708 | 7,666 → 2,875 | 136,824 → 366,749 |

Windows x64 release and diagnostics test sources passed offline Cargo
type-checking on the complete patch stack. Native tests of the full
`victory-gpu` crate are blocked by existing Windows-only references in the
Wave 14.1 `list.rs` and `resource.rs`; the standalone fixture runs on macOS.
The planner timings are CPU measurements. The physical checks are recorded below.

## Selection from earlier waves

Wave 12's write-watch and descriptor-byte cache remain the reference, with
existing grouped host updates. Wave 13's descriptor lifetimes, upload completion
and fence correctness remain prerequisites. Wave 14.1's catalog and texture alias
experiments have recorded crashes and are excluded from this comparison.
Test the scheduler and fence options separately against matched workloads.
See the [Wave 14.1 evidence](graphics-wave14.md).

The public MacBox design documents a pinned external engine and validation stages
for the launcher, native tests and Wine tests. It provides context for keeping
launcher checks, host correctness and gameplay measurements independent.
The changes here were implemented against the licensed VIctory pin and public
D3D12 contracts. [MacBox public design](https://github.com/aykhanium/MacBox) ·
[Microsoft descriptor copying](https://learn.microsoft.com/en-us/windows/win32/direct3d12/copying-descriptors)

## 15.1.2 · Pipeline outcomes

The worker publishes a completed result separately from a compile that is
still pending. Diagnostics identify a terminal translation or creation error,
an explicit backend incompatibility, and a lost/unavailable host. Library
adapter or driver mismatch and an unrecognized whole cache have a separate
`cache-invalidated` event. A missing entry can also return `E_INVALIDARG`, so
that result at entry lookup falls back to compilation as before. The new
classification retains the existing PSO creation, fallback and scheduling
policy. [Microsoft pipeline library contract](https://learn.microsoft.com/en-us/windows/win32/api/d3d12/nf-d3d12-id3d12device1-createpipelinelibrary)

## 15.1.3 · Ordered command batches

The late submission path sends the same slices of closed command lists, with
the same prelude and barrier ordering, and signals the same fence afterward.
It consumes existing cut indices directly. The joined and GPU profiling paths
retain their original submission policy. The fixture compares 1,024 seeded
command-list layouts and asserts an exact write/barrier/read/copy-back/signal
trace. The benchmark measures batch planning with a synthetic submit callback.

| Workload | Median (ns), Wave 14.1 → 15.1.3 | P95 (ns), Wave 14.1 → 15.1.3 | Plans/s, Wave 14.1 → 15.1.3 |
| --- | ---: | ---: | ---: |
| Joined submission | 41 → 41 | 42 → 42 | 42,516,115 → 45,959,232 |
| 64 cut indices | 375 → 84 | 417 → 125 | 2,549,261 → 10,204,533 |

The joined case is at timer granularity. Treat those throughput numbers as
timing noise. The cut-heavy case measures CPU planning, independent of GPU
execution and FPS.

```sh
RUSTUP_TOOLCHAIN=1.98.1 python3 -I tests/test_wave15_runtime_patches.py
RUSTUP_TOOLCHAIN=1.98.1 python3 -I tests/test_wave15_runtime_patches.py --benchmark
```

## 15.1.4 · Generation-aware staged buffer views

Both descriptor-table builders now check the originating record's generation
before reusing a staged buffer view. A backing shadow can remain live while
one of its resource views is released and its address reused. The existing
shadow-liveness check still applies. The release/reuse fixture now tests that
the lock-free generation mirror invalidates the old record and accepts the
new one.

## Patch provenance and build verification

```sh
bash scripts/check-wave15-source.sh /path/to/existing/licensed/victory-source
```

The check uses an isolated Git index and object store, applying the full
Wave 14.1 chain and all Wave 15.1 patches to the source pin without checking
out files. The Windows x64 release and diagnostics test sources passed
offline Cargo checking. The candidate sources also linked into the existing
test build directory with Rust 1.98.1 and MinGW. The installed Wave 14.1
runtime retains its original executable and configuration.

## 15.1.5 · Physical synthetic checks

On M1 Max (32 GB), macOS 27.3, CrossOver 26.3 and D3DMetal 4.0b3,
six focused Windows tests passed on the candidate. A sampler written as
raw bytes was mirrored, survived a clean round and was cleared on the
next dirty round. Upload and readback matched all 64 bytes of an original
4 × 4 texture. Generation reuse, pipeline worker state and cross-queue
fence order passed their focused tests.

The existing `views_are_made_beside_the_heap_and_copied_in` test failed on
both Wave 14.1 and Wave 15.1 in the same backend. Both direct reads of
opaque CPU descriptor storage returned `None`. This comparison establishes
the fixture failure precedes Wave 15.1. Wave 15.1.6 replaces the direct
reads with a shader readback through the D3D12 API.

The exact test stack can be built with Rust 1.98.1 using
`cargo test --release --no-run --locked --offline --target x86_64-pc-windows-gnu -p victory-gpu --lib --features diagnostics`.
The physical test run used the existing bottle, disabled WARP, used
scratch data and cache paths, and set `VICTORY_REQUIRE_TEST_GPU=1`,
`VICTORY_LATE_WAIT=3`, `VICTORY_CUT_WAITS=1` and
`VICTORY_JOIN_EXEC=0`. Under Wine, run the focused tests by exact name and
require the printed descriptor mirror and texture readback markers.
The installed runtime was neither rebuilt nor used to launch the game.
No gameplay FPS was measured.

## 15.1.6 · Staged descriptor readback

The legacy fixture treated a CPU descriptor handle as addressable memory.
The replacement retains the thread-local staging checks, dispatches an
original compute shader through the staged buffer view, and checks the
expected word at byte offset 64. It then replaces the same view with a
null descriptor and checks a zero readback. D3DMetal 4.0b3 returned the
expected word and zero. All seven focused tests passed on this candidate.
DXC was loaded from the existing runtime DLL path. [Microsoft descriptor handle contract](https://learn.microsoft.com/en-us/windows/win32/direct3d12/creating-descriptor-heaps#descriptor-handles)

## Source build selection

`Setup.command --wave15` selects the verified patch chain in the existing
Wave 14.1 profile layout. It uses the existing bottle, cache and data paths.
Setup builds only when the profile has no installed `bin` directory. When
a binary is already installed, the command verifies the selected build and
returns before writing settings if its provenance differs. `Play.command
--wave15 --check` also verifies the installed executable, source pin and
ordered patch hashes before reporting the profile.

The live installation on the validation Mac remains Wave 14.1. The
Wave 14.1 integrity check passed, and the Wave 15.1 check rejected that
binary as expected. The same seven synthetic fixtures passed under
D3DMetal 4.0b3 on the Wave 14.1 reference with the test-only updates applied.

## 15.1.7 · Joined and split submissions on the GPU

The test-only patch runs three dependent D3D12 copy command lists through
`Host::execute_parts`. Explicit barriers put each destination in copy state
and return it to common before the next list reads it. For four input patterns,
the test submits the chain both as one batch of three lists and as three
batches of one list. It records the actual batch lengths, checks advancement
and completion of the flight fence, and compares all 4,096 output bytes
after each submission.

M1 Max and D3DMetal 4.0b3 matched all eight GPU readbacks and fence checks.
Apply the 15.1.7 fixture after the normal Wave 15.1 patch chain when building
the diagnostic tests. Run `host::tests::late_batches_preserve_gpu_copy_dependencies_and_fence`
with `VICTORY_REQUIRE_TEST_GPU=1`, `VICTORY_LATE_WAIT=3`, and
`VICTORY_JOIN_EXEC=0`. Production patch selection and installed binaries
remain the same. [D3D12 resource states and barriers](https://learn.microsoft.com/en-us/windows/win32/direct3d12/using-resource-barriers-to-synchronize-resource-states-in-direct3d-12#implicit-state-transitions)
