# Graphics V5 — post-merge experimental profiles

[English README](../README.md) · [Italiano](../README.it.md)

## English

The standard Graphics V5 installation remains separate from the opt-in Rosetta/CPU/UMA candidate. The latter uses a sibling state directory ending in `-macos-perf`, including its own runtime, settings, cache and logs. Both profiles can use the same local game files without copying them. Run Setup and Play with matching flags. A clean experimental build applies all four patches in order, and records all four hashes in its build manifest. The reproducibility script currently covers the two-patch baseline only.

From a clean updated checkout, follow the [standard tutorial](graphics-v5-tutorial.md). To build and check the experimental runtime:

```bash
bash Setup.command --macos-perf
bash Play.command --macos-perf --check
bash Play.command --macos-perf
```

To return to the existing baseline, use `bash Play.command --check` and `bash Play.command` without the flag. Keep existing baseline files. Both profiles should be tested sequentially, not at the same time in the same bottle.

### Experimental `--macos-perf` runtime options (Waves 1–9)

The `--macos-perf` profile enables `VICTORY_ALIAS_HOLES=1`, `VICTORY_RELAY=1`, `VICTORY_RDNA_FLOAT=15`, and `VICTORY_EARLY_TEXTURES_MS=6` (keeping `VICTORY_THIN_THREADS=10`) alongside the multi-threaded `VICTORY_THIN=1` recording, UMA/D3D12 optimizations (zero-copy `ID3D12Device10::CreateCommittedResource3` castable aliases, selective Enhanced Barrier filtering, exact lazy `sync_heaps` gating & post-`SYNC_DONE` cleanup, and batched scene-cut texture uploads), and Wave 9 `victory-shader` optimizations (dynamic `GS_ALLOC_REQ` `setMeshOutputCounts`, static empty-BVH no-hit fold, per-barrier UAV reachability, hardware f16 wave sums, FP16 bit-pack constant folding, and Darwin float lowering) in `docs/graphics-v5-macos-perf.patch`. Because Wave 9 updates `victory-shader`, the isolated `-macos-perf` profile compiles its own smaller shader/PSO cache on first launch without touching the baseline profile's cache. By default, `--macos-perf` honors the title's own 30 FPS `SetFrameIntervalX` pacing; to test an uncapped or custom frame cap with `--macos-perf`, pass `VICTORY_FPS_LIMIT=0` (uncapped) or `VICTORY_FPS_LIMIT=60`:

```bash
VICTORY_FPS_LIMIT=0 bash Play.command --macos-perf
```

### D3DMetal backend

The launcher detects the selected D3DMetal version. Version 3 activates the compatibility profile, disabling primitive-varying mesh features and Metal 4; this may reduce visual correctness. Unknown versions retain the previous default and are not proof of compatibility.

Optional GPTK overlay, after setting up the standard runtime (the output parent directory must exist):

```bash
bash scripts/setup-gptk-overlay.sh --gptk-lib "/absolute/path/to/gptk/redist/lib"
bash Play.command --check
```

Use a legally obtained Apple toolkit. The helper creates a new symlink overlay without editing CrossOver.app; it refuses existing destinations. The launcher automatically discovers the default sibling overlay when present. To force the stock backend, unset any explicit overlay path and run:

```bash
unset GRAPHICS_V5_GPTK_CX_ROOT
GRAPHICS_V5_USE_STOCK_D3DM=1 bash Play.command --check
```

Use the same environment for an actual launch. A custom overlay is selected by setting `GRAPHICS_V5_GPTK_CX_ROOT` to its absolute path. A successful `--check` checks configuration, not GPU execution. Compare baseline and experimental profiles on the same backend, scene, cache condition and texture budget before attributing FPS changes. No new gameplay benchmark has been established.

## Italiano

La build sperimentale Rosetta/CPU/UMA è separata dalla Graphics V5 standard: usa una cartella di stato parallela con suffisso `-macos-perf`, runtime, configurazione, cache e log propri. I file di gioco non vengono copiati. Il setup sperimentale applica quattro patch in ordine e ne registra gli hash. Il controllo di riproducibilità riguarda al momento solo la baseline a due patch.

Dopo aver aggiornato il checkout e seguito il [tutorial italiano](graphics-v5-tutorial.it.md), usa:

```bash
bash Setup.command --macos-perf
bash Play.command --macos-perf --check
bash Play.command --macos-perf
```

Per tornare alla baseline, avvia senza `--macos-perf`. Non usare contemporaneamente i due profili nella stessa bottle. Il profilo `--macos-perf` (Waves 1–9) attiva anche `VICTORY_ALIAS_HOLES=1`, `VICTORY_RELAY=1`, `VICTORY_RDNA_FLOAT=15` e `VICTORY_EARLY_TEXTURES_MS=6` (con `VICTORY_THIN_THREADS=10`) insieme alle ottimizzazioni GPU/shader e `sync_heaps` di Wave 9 (la cache shader del profilo `-macos-perf` viene rigenerata in modo isolato al primo avvio, senza toccare la cache della baseline) e rispetta per impostazione predefinita il limite di 30 FPS del titolo; è possibile impostare un limite opzionale tramite `VICTORY_FPS_LIMIT=0` (sbloccato) o `VICTORY_FPS_LIMIT=60` (es. `VICTORY_FPS_LIMIT=0 bash Play.command --macos-perf`). D3DMetal 3 attiva un profilo compatibile che disabilita Metal 4 e alcune funzionalità mesh, con possibili effetti grafici. L'overlay GPTK è facoltativo e non modifica CrossOver.app: dopo il setup standard, esegui il comando indicato sopra con il percorso assoluto del toolkit ottenuto legalmente. La cartella padre deve esistere e la destinazione deve essere nuova. L'overlay predefinito viene rilevato automaticamente; per tornare al backend integrato, rimuovi la variabile esplicita e usa `GRAPHICS_V5_USE_STOCK_D3DM=1` come nell'esempio inglese. `--check` non verifica il gameplay. Confronta i profili a parità di backend, scena, cache e budget texture; nessun nuovo incremento FPS è ancora dimostrato.
