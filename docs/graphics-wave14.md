# Graphics Wave 14.1

Il profilo sperimentale `--wave14` applica la catena Wave 13 allo snapshot VIctory
`d28238f9da092b4d6a851de01ff5191cfaf295c1`. Aggiunge lo scheduler 14.1, le guardie
budget 13.9.2, il budget adattivo, l'attesa rapida delle fence, le notifiche alle
texture alias e il riepilogo del prewarm. Compila in una cartella separata con
binari, cache, dati e log dedicati. Usa una bottle dedicata per isolare anche Wine.

```bash
bash Setup.command --wave14 --require-gptk4
bash Play.command --wave14 --check
```

Per una sessione di raccolta usa `bash Play.command --wave14 --pipeline-book`.
Al termine, usa `bash Play.command --wave14 --warm-used` per preparare con tre
processi le pipeline presenti anche nella lista d'uso della stessa cache.
L'avvio normale lascia spento il catalogo. Il riepilogo mostra separatamente le
risposte dei processi, le pipeline host prodotte, i casi senza pipeline e le
interruzioni dei processi.

## Opzioni sperimentali

Imposta a `1` una variabile prima di `bash Play.command --wave14` per attivarla.

| Variabile | Effetto |
| --- | --- |
| `VICTORY_3R1_TEXTURE_SKIP_EXHAUSTED` | Salta la selezione ordinaria delle texture quando il budget del frame è esaurito. |
| `VICTORY_3R1_ADAPTIVE_TEXTURE` | Abilita il budget texture adattivo. |
| `VICTORY_3R1_FAST_FENCE` | Usa intervalli di polling di 8 ms per le attese macOS. Una fence che segnala la rimozione del dispositivo termina il runtime. |
| `VICTORY_3R1_ALIAS_TEXTURES` | Inoltra le notifiche delle scritture shader alle viste note della stessa pagina. |

I test locali precedenti sulla build diagnostica 13.9.5 hanno riscontrato meno
draw saltate dopo il prewarm e un recupero più rapido nel test sintetico per
l'evento fence mancante. La raccolta del catalogo e la prova alias hanno ciascuna
registrato un crash, da investigare. Il gameplay, la resa delle texture e la
stabilità della catena Wave 14.1 richiedono una verifica con D3DMetal su GPU
fisica. Le prove sintetiche Metal UINT64 della Wave 13 restano in
`tools/metal_uint64_compat.swift`.
