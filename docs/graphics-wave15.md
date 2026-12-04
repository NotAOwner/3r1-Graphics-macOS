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
The candidate has no GPU readback or gameplay measurement.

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
