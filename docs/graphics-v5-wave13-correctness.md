# Wave 13 — GPU correctness candidate

**Status:** source changes and static patch validation only; full Rust compilation, physical GPU execution and performance are pending. This is not a release or a claim of 30 FPS. Based on Yomariano's merged Wave 12 and #43, repository revision `46c6740204f5fc93bde6bcf309a5d9e31b46da4e`. The existing four-patch chain and default launcher are unchanged.

## Changes

- Deferred tile mapping Signal and GPU queue Wait errors stop before submission; no raw queue-pointer cache as a substitute for synchronization. CPU/eager paths require a completed fence, and device removal is not completion. Error handling deliberately aborts the process rather than unwinding GPU-owned resources. This is a conservative safety gate, not graceful recovery.
- Presentation uses one private two-slot descriptor heap per recording, retained by the existing command-list ownership path. This removes unguarded cyclic reuse; a fence-owned pool is a future optimization. Allocation overhead may increase.
- The opt-in RGBA8 upload verifies successful Signal, event wait and a completed non-removed fence before releasing upload resources. Failure after submission aborts. The new bounded CPU waits use 30 seconds; the original eager tile wait remains 5 seconds.

## Isolated profile

Use `bash Setup.command --wave13` with the same authorized local inputs as the normal setup, then `bash Play.command --wave13 --check`. The usual performance flags can be combined with `--wave13`. State, build, binaries and caches live under the separate `-macos-perf-wave13` suffix. No existing caches, binaries, or saves are deleted or copied. The selected CrossOver bottle is still shared unless you explicitly select a separate bottle at setup; do not run both profiles in that bottle concurrently. For 32 GB start with Series S, 1080p, 0.5 render scale and texture budget 55 or 70; keep skin overrides off. Avoid assuming MetalFX availability from a launcher banner.

## Required gates

1. Apply the complete five-patch chain against the pinned upstream, compile Windows Rust runtime and run targeted GPU tests on a real Apple Silicon host.
2. Exercise fence error and device removal paths in a synthetic harness; verify no premature resource release, and stress descriptor allocation/reuse with delayed GPU work and multiple lists.
3. Check BVH no-hit, mesh counts, UAV barriers and shader outputs against independent references. No ray tracing correction or full visual equivalence is claimed.
4. Compare matched gameplay scenes, cold and warm cache runs, real presentation FPS, frame-time percentiles, memory pressure/wired memory, and crashes. Require reproducible visual output and 30 sustained FPS before claiming the milestone.
5. Add a fence-owned descriptor pool only after proof of lifetime and benchmark benefit.

The public regression tests verify exact patch postimage context, profile isolation, and apply/reverse on sparse reconstructed source fixtures. They do not compile Rust, prove upstream chain applicability or run GPU code. No game inputs or binaries are included.
