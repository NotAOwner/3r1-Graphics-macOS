<h1 align="center">3r1 MetalBridge</h1>

<p align="center"><strong>Graphics compatibility and performance engineering on Apple Silicon</strong><br>
Apple Silicon · CrossOver · D3DMetal</p>

<p align="center">
  <a href="#requirements-and-availability"><img src="https://img.shields.io/badge/Platform-Apple%20Silicon-374151?style=flat-square" alt="Platform: Apple Silicon"></a>
  <a href="https://github.com/fabriziodee/3r1-MetalBridge/pull/48"><img src="https://img.shields.io/badge/Preview-Wave%2015.1-2563eb?style=flat-square" alt="Wave 15.1 preview"></a>
  <a href="ROADMAP.md"><img src="https://img.shields.io/badge/Status-Experimental-b45309?style=flat-square" alt="Status: Experimental"></a>
  <a href="https://paypal.me/fabri115i"><img src="https://img.shields.io/badge/Support%20via-PayPal-0070BA?style=flat-square&amp;logo=paypal&amp;logoColor=white" alt="Support via PayPal"/></a>
</p>
<p align="center">
<a href="https://github.com/fabriziodee/3r1-MetalBridge/actions/workflows/ci.yml"><img src="https://github.com/fabriziodee/3r1-MetalBridge/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a> <a href="https://github.com/fabriziodee/3r1-MetalBridge/actions/workflows/no-game-data.yml"><img src="https://github.com/fabriziodee/3r1-MetalBridge/actions/workflows/no-game-data.yml/badge.svg?branch=main" alt="No Game Data"></a> <a href="https://github.com/fabriziodee/3r1-MetalBridge/stargazers"><img src="https://img.shields.io/github/stars/fabriziodee/3r1-MetalBridge?style=flat-square&color=64748b" alt="GitHub stars"></a>
</p>

<p align="center"><a href="README.it.md">Italiano</a> · <a href="docs/graphics-v5-tutorial.md">English guide</a> · <a href="docs/graphics-v5-tutorial.it.md">Guida IT</a> · <a href="PROGRESS.md">Progress</a> · <a href="ROADMAP.md">Roadmap</a> · <a href="https://github.com/fabriziodee/3r1-MetalBridge/actions">CI</a></p>
<p align="center">Companion project: <a href="https://github.com/fabriziodee/3r1-Native-Metal">Native Metal</a> · <a href="SECURITY.md">Security</a></p>

> [!IMPORTANT]
> **Anti-piracy policy.** This project is dedicated to lawful interoperability and graphics engineering research.
>
> We do not support piracy. No game files, executables, extracted assets, keys or unauthorized downloads will ever be distributed here. Users must provide their own legally obtained and authorized copy.
>
> See our [Security Policy](SECURITY.md).

## Wave 15.1 — Project status · December 6, 2026

MetalBridge is experimental graphics compatibility research on Apple Silicon using CrossOver and D3DMetal, not a native port. Graphics V5 remains the reference; Waves 13, 14.1 and 15.1 are opt-in profiles on main ([PR #48](https://github.com/fabriziodee/3r1-MetalBridge/pull/48)). Wave 16 is a draft ([PR #54](https://github.com/fabriziodee/3r1-MetalBridge/pull/54)), not a validated release.

| Evidence | Result | Boundary |
| --- | ---: | --- |
| M1 Max 32 GB, Wave 14.1 | 7.51 visible FPS | Short reference |
| M1 Max, Wave 15.1.7 | 8.77 visible FPS | Short sample |
| M1 Max, Wave 15.1.9 | 7.99 pooled FPS | Two windows |
| M1 Max, Wave 15.1.10 | 7.42 pooled FPS | BVH disabled |
| M5 Pro 64 GB, Wave 10 | 41.3 settled FPS | Contributor test |
| Graphics V5, M1 Max | 7.2 median FPS | 29 min 44 s world telemetry |

M1 Max Wave 14–15 comparison: 1080p output, 67% scale, TAA2U and RCAS 0.20; short samples with different draw counts. These results do not establish sustained 30 FPS or a comparable M5 Pro workload. [Measurements and limitations](https://github.com/fabriziodee/3r1-MetalBridge/pull/48).

## Requirements and availability

**Fresh build not verified:** the pinned upstream source was reported unavailable on December 5 ([issue #51](https://github.com/fabriziodee/3r1-MetalBridge/issues/51)). Do not obtain or redistribute takedown-affected or unauthorized material. Integrity checks on installed runtimes do not establish source reproducibility.

Documented requirements: Apple Silicon, Rosetta, Xcode CLT, Homebrew, Rustup, MinGW-w64, CrossOver 26.3 and D3DMetal. For an existing authorized configured environment, the check does not launch a title:

    bash Play.command --check

[English guide](docs/graphics-v5-tutorial.md) · [Build provenance](docs/graphics-v5-reproducible-build.md) · [Experimental profiles](docs/graphics-v5-experimental.md). Full setup remains subject to authorized dependency availability.

## Roadmap

| Gate | Goal | State |
| --- | --- | --- |
| P0 | Dependency availability and reproducibility | Blocked |
| P1 | Wave 15.1 baseline and correctness | Physical validation |
| P2 | Wave 16 and native integration | Draft |
| P3 | Stability, streaming and UMA memory | Open |
| P4 | Sustained 15–30 FPS on M1 Max | Not achieved |
| P5 | Scaling toward 60 FPS | Research |

[Engineering roadmap](ROADMAP.md) · [Progress](PROGRESS.md)

## Explore the project

| Resource | Purpose |
| --- | --- |
| [runtime/](runtime/) · [patches/](patches/) | Compatibility source and deltas |
| [scripts/](scripts/) · [tests/](tests/) | Launcher, validation and fixtures |
| [docs/](docs/) | Technical documentation |
| [Wave 15](docs/graphics-wave15.md) | Profiles and limitations |
| [Wave 14.1](docs/graphics-wave14.md) | Scheduling and textures |
| [Wave 13](docs/graphics-v5-wave13-correctness.md) | Synchronization and resources |
| [Changelog](CHANGELOG.md) · [Contributing](CONTRIBUTING.md) | History and collaboration |
| [Archive](README.leonida-archive.md) · [Upstream credits](README.upstream.md) | Provenance |

Companion projects: [Native Metal](https://github.com/fabriziodee/3r1-Native-Metal) and [MetalX](https://github.com/fabriziodee/3r1-MetalX). Their separate native evidence is not a MetalBridge feature. Testers should report hardware, settings, revision, duration, real FPS and artifacts using sanitized summaries only. [Issue #22](https://github.com/fabriziodee/3r1-MetalBridge/issues/22).

## Credits and license

Thanks to the Leonida and VIctory contributors, including the [pinned VIctory upstream revision](https://github.com/Ahmet-Dedeler/VIctory/commit/d28238f9da092b4d6a851de01ff5191cfaf295c1), and to the Wine, CrossOver and DirectX Shader Compiler projects. Third-party components retain their respective licenses. This project is not affiliated with Rockstar Games or CodeWeavers.

[GPL-3.0](LICENSE) · [Original upstream credits](README.upstream.md#credits)

## Historical evidence

<details>
<summary>Earlier updates and measurements</summary>

## Public update — 4 December 2026

[PR #43](https://github.com/fabriziodee/3r1-MetalBridge/pull/43) by Yomariano is merged. It adds opt-in runtime texture and RAGE 9 MUV material overrides under the isolated performance profile, plus a procedural skin example. The contributor reports 16/16 Rust and 11/11 Python skin tests and live M5 Pro validation; no new FPS benchmark is claimed. The default Graphics V5 path is unchanged. See [experimental profiles](docs/graphics-v5-experimental.md).

[Wave 13 / PR #44](https://github.com/fabriziodee/3r1-MetalBridge/pull/44) was merged into `main` on 4 December. It adds an isolated opt-in profile for GPU synchronization, descriptor lifetime and upload completion correctness. Wave 14.1 is also present in `main` as an experimental profile, with texture scheduling and budget guards, optional adaptive streaming and alias notifications, fence error handling, and pipeline collection/prewarm. Physical GPU correctness, stability and performance gains remain unverified. See the [Wave 14.1 guide](docs/graphics-wave14.md).

On the [Wave 13 merge commit](https://github.com/fabriziodee/3r1-MetalBridge/commit/1880ff26042ae84484efa01c6ed3c8393f3ad510), [CI](https://github.com/fabriziodee/3r1-MetalBridge/actions/runs/47274356941) and [No Game Data](https://github.com/fabriziodee/3r1-MetalBridge/actions/runs/47274356987) passed; [Runtime](https://github.com/fabriziodee/3r1-MetalBridge/actions/runs/47274356964) was cancelled. Hosted checks are separate from physical GPU measurements.

## Local Wave 14.1 HD validation — 4 December 2026

On a physical M1 Max (32 GB), the consolidated Wave 14.1 profile launched and rendered an interactive outdoor scene at 1920×1080 output, 67% render scale, TAA2U and RCAS 0.20. Operator screenshots show 7–8 host FPS, 121.8–153.0 ms/frame, 4,792–7,931 draws/frame and 13.0–13.4 GB reported memory, with session uptime reaching 5:55. Blocky shadows and multicolour artifacts remain. This is not a sustained 30 FPS result or a controlled performance comparison. See [Wave 14.1 evidence and limitations](docs/graphics-wave14.md).

## V10.24.1 recovery on M1 Max

The isolated profile booted to the dock scene. Separate CPU and Metal captures are available as summarized evidence. The 30 FPS gameplay milestone remains open. [Recovery and profiling checkpoint](docs/graphics-v10-24-1-m1-max-2026-12-02.md).

## Latest local research — Graphics V10.13 (2 December 2026)

- **V9.5:** visible story scene on M1 Max, 32 GB, using the original temporal path at 50% render scale.
- **FSR 4.1.2 ARM64 INT8-SIMD:** three synthetic IPC frames validated; mean of the two warm frames 6.902 ms. Not integrated into gameplay.
- **V10.12:** five GPU operation traces and 2,781 captured diagnostic targets; candidate temporal compute shader and color/depth/motion bindings identified.
- **V10.13:** targeted raw resource capture proposed, awaiting compilation and runtime validation. The original upscaler remains the fallback.
- **Performance:** a diagnostic sample reported 6.2 FPS; sustained 30 real FPS on M1 Max remains unverified. M5 Pro contributor benchmarks below are separate.

[Detailed V10 research checkpoint, evidence and limitations](docs/graphics-v10-temporal-checkpoint-2026-12-02.md). These are local development milestones, not features shipped by the public setup script.

## Latest progress — Waves 7–12 (2 December 2026)

The opt-in experimental `--macos-perf` profile includes merged [Waves 7–8 (#36)](https://github.com/fabriziodee/3r1-MetalBridge/pull/36), [Wave 9 (#38)](https://github.com/fabriziodee/3r1-MetalBridge/pull/38), [Wave 10 (#39)](https://github.com/fabriziodee/3r1-MetalBridge/pull/39), and [Wave 11 (#41)](https://github.com/fabriziodee/3r1-MetalBridge/pull/41), plus Wave 12 open-world CPU & texture-sharpness optimizations. The standard Graphics V5 profile remains separate.

| Optimization | Reported result |
| --- | --- |
| Wave 6 | 22.8 median FPS; 23.9 sustained cell FPS |
| Waves 7–8 | 30.25 median FPS over 240 s; 31.8 sustained cell FPS |
| Wave 9 | 32.95–34.1 sustained cell FPS; 39.2 peak at scale 0.4 |
| AliasCopy operations | 78 → 0 per frame |
| Median GPU busy time | 30.25 → 28.30 ms |
| Metal PSO cache | 604 → 468 MB |
| Wave 10 (stall elimination) | 41.3 settled FPS (1080p @ 0.5); cold-compile floor 1.7–2.2 → 11.2 FPS (1,142 pipelines); `let_go_idle` 55.6 → 0.0 ms; `texback` 202.7 → 2.2 ms med |
| Wave 11 (MetalFX 4 + RCAS + 16:9) | `--sharp-30` (`1286×723 → 1080p`): 35.9 settled / 40.3 peak FPS; `--quality-4k` (`3840×2160`): 25.7 settled / 31.4 peak FPS; added `--quality-1440p` (`1280×720 → 1440p`) |
| Wave 12 (MIP clamp + CPU prep) | Unwind-safe MIP LOD bias clamp `>= -2.0` (scale `< 0.5`), 0 placed-UAV warnings; `sync_heaps` 11.8–13.9 → 3.7–6.3 ms; dynamic-slot contention 27–53 → 0.3–0.4 ms; `--quality-1440p` +47.7% FPS / -21.7% prep, `--sharp-30` +27.6% FPS / -30.4% prep (80 s uncontended runs) |

Contributor-reported benchmarks by Yomariano on M5 Pro, 64 GB, CrossOver 26.3 and D3DMetal 4.0b3 (Waves 6–10 at 1920×1080 / 0.5 scale except the 0.4 peak; Waves 11–12 across `--sharp-30`, `--quality-1440p`, and `--quality-4k` with Apple MetalFX 4 Temporal and base-only RCAS). These are not local M1 Max results or proof of complete gameplay. Wave 9 changes shader translation with dedicated fingerprints (do not assume pre-Wave-9 cache compatibility); Waves 10–12 make zero `victory-shader` or `shader_cache.rs` changes and preserve Wave 9 `-macos-perf` caches. CI and synthetic tests are not substitutes for GPU validation.

### Key contributors

- [Yomariano](https://github.com/yomariano): GPTK/D3DMetal overlay (#33), Rosetta/CPU/UMA optimizations (#34), descriptor caching and GPU synchronization (#36), zero-copy aliases, dynamic mesh shaders, heap synchronization, texture uploads and optional GPU profiler (#38), compile/sweep/readback stall elimination & Darwin indirect-budget fix (#39), native Apple MetalFX 4 Temporal, base-only RCAS, aspect-preserving present & presets (#41), and Wave 12 MIP bias clamping & open-world descriptor/prep optimizations. [Wave 9 report](https://github.com/fabriziodee/3r1-MetalBridge/issues/22#issuecomment-7322492458).
- [Pumpinator](https://github.com/Pumpinator): CrossOver launcher fix (#29), build manifests and reproducibility (#32), M6 32 GB benchmarks, MSync, memory pressure, fence and GPU restart diagnostics. Reported an approximately 30-minute freeze-free run with MSync disabled and water/boat physics recovery through texture readback on an external runtime. [MSync test](https://github.com/fabriziodee/3r1-MetalBridge/issues/22#issuecomment-7301175406) · [Water test](https://github.com/fabriziodee/3r1-MetalBridge/issues/22#issuecomment-7312435448). His direct Metal benchmark concerns an external fork, not a feature merged here.

[Experimental profiles guide](docs/graphics-v5-experimental.md) · [Performance discussion #22](https://github.com/fabriziodee/3r1-MetalBridge/issues/22)

## Gameplay checkpoint — 29 November 2026

The local MacBook Pro M1 Max (32 GB) trial reached the boat scene. The operator reported visible water and reflections again.

![Graphics V5 boat scene, waves and reflections](docs/screenshots/graphics-v5-boat.jpg)

| Metric | Local result |
| --- | --- |
| Longest world telemetry span | 29 min 44 s |
| Median FPS over that span | 7.2 |
| Five-minute window | 8.0 median FPS |
| Best sample | 9.8 FPS |
| Alternate 55% texture budget | 6.7 median FPS over 6 min 28 s |

Samples use a draw-call threshold to exclude menu and loading telemetry; they do not prove continuous input or session-wide stability. A temporary drop to 1.7 FPS was observed. Independent reproduction, complete visual correctness and sustained stability remain open. [Measurements and patches](docs/graphics-v5-checkpoint.md).

## Launcher maintenance — 1 December 2026

The current `main` branch includes [PR #29](https://github.com/fabriziodee/3r1-MetalBridge/pull/29), which corrects the CrossOver `--cx-app` runtime path by using the Wine `Z:` drive. It also adds a game-free mocked-Wine regression test. This is a launcher compatibility fix, not a new gameplay benchmark.

For an existing clean checkout, use `git pull --ff-only` to update the launcher and documentation. Merged additions: [D3DMetal 3 compatibility (#30)](https://github.com/fabriziodee/3r1-MetalBridge/pull/30), [build manifests (#32)](https://github.com/fabriziodee/3r1-MetalBridge/pull/32), [GPTK overlay (#33)](https://github.com/fabriziodee/3r1-MetalBridge/pull/33), [optional Rosetta/CPU/UMA patches (#34)](https://github.com/fabriziodee/3r1-MetalBridge/pull/34), [runtime checkpoints (#26)](https://github.com/fabriziodee/3r1-MetalBridge/pull/26) and [optional hybrid storage (#24)](https://github.com/fabriziodee/3r1-MetalBridge/pull/24). Post-merge corrections reconcile backend selection and isolate the experimental build. Subsequent contributor benchmarks are summarized above; they do not establish a new local validation. [Experimental profiles guide](docs/graphics-v5-experimental.md).

## Wave 13 — merged experimental correctness profile

An isolated opt-in profile addresses tile-fence error handling, presentation descriptor ownership and upload completion. See the [Wave 13 validation plan](docs/graphics-v5-wave13-correctness.md). The profile is merged but full runtime and physical GPU validation remain open; Wave 12 remains available.

## Wave 14.1 — experimental macOS profile

Use `Setup.command --wave14` and `Play.command --wave14` to build and use the isolated profile. See the [Wave 14.1 guide](docs/graphics-wave14.md) for pipeline prewarm, optional GPU changes and validation status.

### M1 Max runtime recovery — 4 December 2026

- Hardware: Apple M1 Max, 32 GB unified memory.
- Existing Wave 13 runtime launch confirmed by the operator.
- CrossOver, GPTK4 and FastWine reused without rebuilding.
- Consolidated runtime paths detected automatically.
- Installed runtime SHA-256 integrity checks passed.
- Exact binary-to-source patch provenance remains unverified.
- Sustained 30 real gameplay FPS remains a validation target.

</details>
