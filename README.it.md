<h1 align="center">3r1 MetalBridge</h1>

<p align="center"><strong>Compatibilità grafica e ottimizzazione delle prestazioni su Apple Silicon</strong><br>
Apple Silicon · CrossOver · D3DMetal</p>

<p align="center">
  <a href="#requisiti-e-avvio-rapido"><img src="https://img.shields.io/badge/Platform-Apple%20Silicon-374151?style=flat-square" alt="Platform: Apple Silicon"></a>
  <a href="https://github.com/fabriziodee/3r1-MetalBridge/pull/48"><img src="https://img.shields.io/badge/Preview-Wave%2015.1-2563eb?style=flat-square" alt="Wave 15.1 preview"></a>
  <a href="ROADMAP.md"><img src="https://img.shields.io/badge/Status-Experimental-b45309?style=flat-square" alt="Status: Experimental"></a>
</p>
<p align="center">
<a href="https://github.com/fabriziodee/3r1-MetalBridge/actions/workflows/ci.yml"><img src="https://github.com/fabriziodee/3r1-MetalBridge/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a> <a href="https://github.com/fabriziodee/3r1-MetalBridge/actions/workflows/no-game-data.yml"><img src="https://github.com/fabriziodee/3r1-MetalBridge/actions/workflows/no-game-data.yml/badge.svg?branch=main" alt="No Game Data"></a> <a href="https://github.com/fabriziodee/3r1-MetalBridge/stargazers"><img src="https://img.shields.io/github/stars/fabriziodee/3r1-MetalBridge?style=flat-square&color=64748b" alt="GitHub stars"></a>
</p>

<p align="center"><a href="README.md">English</a> · <a href="docs/graphics-v5-tutorial.it.md">Guida IT</a> · <a href="docs/graphics-v5-tutorial.md">Guide EN</a> · <a href="PROGRESS.md">Progressi</a> · <a href="ROADMAP.md">Roadmap</a> · <a href="https://github.com/fabriziodee/3r1-MetalBridge/actions">CI</a></p>
<p align="center">Progetto complementare: <a href="https://github.com/fabriziodee/3r1-Native-Metal">Native Metal</a> · <a href="SECURITY.md">Sicurezza</a></p>

> [!IMPORTANT]
> **Politica antipirateria.** Questo progetto è dedicato alla ricerca lecita sull'interoperabilità e sull'ingegneria grafica.
>
> Non sosteniamo la pirateria. Non verranno mai distribuiti file di gioco, eseguibili, asset estratti, chiavi o download non autorizzati. Ogni utente deve utilizzare una propria copia ottenuta legalmente e autorizzata.
>
> Consulta la [politica di sicurezza](SECURITY.md).

## Panoramica

3r1 MetalBridge è un progetto indipendente di ricerca sulla compatibilità e sulle prestazioni di una copia Xbox Series autorizzata e compatibile di GTA VI su Apple Silicon, tramite un runtime upstream a revisione fissata, CrossOver e D3DMetal (vedi architettura e crediti). Non è un porting nativo né una versione ufficiale del gioco. Non distribuisce dati di gioco, eseguibili proprietari o chiavi.

## Risultati in breve

| Hardware e profilo | Risultato riportato |
| --- | --- |
| M1 Max · 32 GB · Wave 15.1.7 | 8,77 FPS visibili, campione breve |
| M5 Pro · 64 GB · Wave 10 | 41,3 FPS a regime, test del contributore |
| Graphics V5 · M1 Max | 29 min 44 s di telemetria del mondo; 7,2 FPS mediani |

Questi risultati non dimostrano 30 FPS sostenuti su M1 Max o compatibilità completa. La CI non certifica la giocabilità. [MetalWatch VI](https://metalwatch-vi.github.io/) è una valutazione esterna, non un benchmark del progetto.

## Stato attuale · Wave 15.1

Graphics V5 è il profilo di riferimento. Wave 13 e Wave 14.1 sono profili opzionali su `main`. Wave 15.1 è integrata su `main` come profilo sperimentale opzionale tramite la [PR #48](https://github.com/fabriziodee/3r1-MetalBridge/pull/48). Wave 16 rimane in bozza nella [PR #54](https://github.com/fabriziodee/3r1-MetalBridge/pull/54); il suo motore di esecuzione nativo non è ancora un percorso di gameplay validato.

| Profilo | Stato |
| --- | --- |
| [Wave 13](docs/graphics-v5-wave13-correctness.md) | Sincronizzazione GPU, durata dei descriptor e completamento degli upload |
| [Wave 14.1](docs/graphics-wave14.md) | Scheduling e budget delle texture, prewarm delle pipeline |
| [Wave 15.1.9](https://github.com/fabriziodee/3r1-MetalBridge/pull/48) | Tracciamento delle modifiche ai descriptor, generazioni delle risorse, classificazione degli errori di pipeline, batching ordinato e traduzioni shader in memoria quando la cache rifiuta la scrittura |
| [Wave 15.1.10](https://github.com/fabriziodee/3r1-MetalBridge/pull/48) | Preflight e protezioni di scrittura BVH sperimentali. Il costruttore rimane disattivato nella configurazione misurata |

### Misure in gioco su M1 Max

Le prove locali usano lo stesso salvataggio e la stessa inquadratura su M1 Max con 32 GB, D3DMetal 4.0b3, output 1920×1080, scala 67%, TAA2U e RCAS 0.20. Gli FPS contano i fotogrammi visibili distinti. Le finestre sono brevi e il numero di draw varia, quindi l'attribuzione dei risultati e le prestazioni sostenute restano da verificare.

| Build | FPS visibili | Note |
| --- | ---: | --- |
| Wave 14.1 | 7,51 | Riferimento |
| Wave 15.1.7 | 8,77 | Miglior campione del confronto |
| Wave 15.1.8 | 8,17 e 7,51 | Esperimento sui descriptor sparsi |
| Wave 15.1.9 | 7,99 complessivi | Due finestre a regime dopo la correzione della cache in sola lettura |
| Wave 15.1.10 | 7,42 complessivi | Due finestre diagnostiche con il costruttore BVH disattivato |

Il preflight BVH ha compilato 52 pipeline compute distinte su D3DMetal. Quattro test di attraversamento su GPU fisica sono passati contro il riferimento CPU. Per abilitare il BVH in sicurezza resta da convalidare l'intera sequenza di lettura della dimensione, allocazione e copia compattata. Gli obiettivi di 15 e 30 FPS sostenuti restano aperti. [Test e misure anonime](https://github.com/fabriziodee/3r1-MetalBridge/pull/48).

### Salvataggi durante i benchmark

Il profilo locale delle misure protegge il salvataggio originale e le cache in sola lettura. In quel profilo gli autosalvataggi possono essere rifiutati. Per giocare, usa una directory dati locale scrivibile inizializzata dal tuo salvataggio, con originale e cache ancora protetti. VIctory legge `VICTORY_DATA_DIR` all'avvio. Il launcher standard imposta il percorso del profilo scelto, quindi un launcher personalizzato deve impostare la directory separata dopo aver inizializzato il profilo. La configurazione locale delle misure e la copia del salvataggio restano private.

## Requisiti e avvio rapido

- Mac Apple Silicon, Rosetta, Xcode Command Line Tools, Homebrew, Rustup e MinGW-w64.
- CrossOver 26.3 come riferimento, con bottle Windows 10 a 64 bit e D3DMetal.
- Installazione locale autorizzata e compatibile del gioco, DLL DXC Windows x64 dalle release ufficiali.

Segui il [tutorial italiano completo](docs/graphics-v5-tutorial.it.md) prima di eseguire i comandi:

```bash
git clone https://github.com/fabriziodee/3r1-MetalBridge.git
cd 3r1-MetalBridge
bash Setup.command
bash Play.command --check
bash Play.command
```

Il setup compila il runtime e salva i percorsi. Per le sessioni successive usa Play.command. I file di gioco rimangono nella posizione originale; cache e log rimangono locali. FastWine è facoltativo.

Usa `--require-gptk4` con Setup.command per salvare il requisito GPTK 4 per gli avvii successivi. La stessa opzione funziona con Play.command per una singola sessione. Il launcher controlla la versione di D3DMetal selezionata e la presenza delle librerie. `Play.command --wave13 --require-gptk4 --check` indica anche se FastWine è configurato.

## Architettura e profilo Graphics V5

| Componente | Configurazione |
| --- | --- |
| Runtime | VIctory, revisione upstream fissata, due patch Graphics V5 |
| Backend | CrossOver / D3DMetal / Rosetta AVX |
| Profilo console | Series S |
| Output / scala | 1920×1080 / 50% |
| Texture | 70% predefinito; 55% per confronto |
| Ottimizzazioni | ZeroCopy, raggruppamento copie, recupero mesh shader e texture acqua XOR |
| FastWine | Opzionale, patch RBTree per CrossOver 26.3 |

Il profilo usa l'upscaler VIctory; MetalFX interno è disattivato. Il setup registra gli hash locali, che il launcher verifica all'avvio. [Patch e verifica tecnica](docs/graphics-v5-checkpoint.md).

## Roadmap

- Rendere ripetibile l'ingresso in storia, con rendering corretto e comandi reattivi.
- Raggiungere 60 minuti consecutivi di storia ad almeno 8 FPS mediani reali, senza crash o perdita di controllo.
- Confrontare budget texture, memoria, swap, frame time e FastWine.
- Validare separatamente 10, 15, 20 e 30 FPS; 60 FPS resta un obiettivo aspirazionale.
- Riprodurre su un secondo Mac Apple Silicon e verificare audio, salvataggi e transizioni.
- Verificare lettura delle dimensioni, allocazione e copia compattata del BVH su GPU fisica prima di un confronto a BVH attivo.

[Roadmap completa](ROADMAP.md) · [Progressi e prove storiche](PROGRESS.md)

## Ricerca correlata · Native Metal

[3r1 Native Metal](https://github.com/fabriziodee/3r1-Native-Metal) è un progetto distinto di ricerca Metal ARM64. Graphics V5 rimane il percorso di riferimento VIctory / CrossOver / D3DMetal. I checkpoint e le prestazioni di Native Metal non sono funzionalità rilasciate in Graphics V5.

## Documentazione e storico

| Risorsa | Collegamento |
| --- | --- |
| Installazione e troubleshooting | [Italiano](docs/graphics-v5-tutorial.it.md) / [English](docs/graphics-v5-tutorial.md) |
| Checkpoint Graphics V5 | [Misure, patch e limiti](docs/graphics-v5-checkpoint.md) |
| Manifest e riproducibilità del runtime | [Controllo facoltativo, in inglese](docs/graphics-v5-reproducible-build.md) |
| Storico del progetto | [README originale archiviato](README.leonida-archive.md) |
| Smoke test e contributi | [Test del runtime](docs/victory-macos.md) / [Contribuire](CONTRIBUTING.md) |
| Upstream e crediti | [README upstream](README.upstream.md) |
| Issue e CI | [Issues](https://github.com/fabriziodee/3r1-MetalBridge/issues) / [Actions](https://github.com/fabriziodee/3r1-MetalBridge/actions) |

I risultati sintetici storici M1/M4, le prove GPU e i precedenti checkpoint sono conservati nell'archivio e in PROGRESS.md. Non equivalgono a una prova di gameplay completo; le vecchie dichiarazioni sullo stato non sostituiscono il checkpoint V5.

## Contribuire

Cerchiamo tester Apple Silicon: indica chip, RAM, versione macOS/CrossOver, backend, revisione, profilo, cache, durata, scena, FPS reali e frame time. Riporta menu e gameplay separatamente. Condividi solo log anonimizzati e fixture sintetiche originali. [Issue prestazioni #22](https://github.com/fabriziodee/3r1-MetalBridge/issues/22).

## Crediti e licenza

Grazie ai contributori di Leonida e VIctory, inclusa la [revisione VIctory fissata](https://github.com/Ahmet-Dedeler/VIctory/commit/d28238f9da092b4d6a851de01ff5191cfaf295c1), e ai progetti Wine, CrossOver e DirectX Shader Compiler. I componenti di terze parti conservano le rispettive licenze. Questo progetto non è affiliato a Rockstar Games o CodeWeavers.

[GPL-3.0](LICENSE) · [Crediti upstream](README.upstream.md#credits)

## Aggiornamenti precedenti

<details>
<summary>Aggiornamenti e risultati precedenti</summary>

## Aggiornamento pubblico — 4 dicembre 2026

La [PR #43](https://github.com/fabriziodee/3r1-MetalBridge/pull/43) di Yomariano è integrata: override facoltativi delle texture e dei materiali RAGE 9 MUV nel profilo prestazioni isolato, con esempio di skin procedurale. Il contributore riporta 16/16 test Rust, 11/11 test Python della skin e validazione live su M5 Pro; nessun nuovo benchmark FPS. Il profilo Graphics V5 standard resta invariato. Consulta la [guida ai profili sperimentali](docs/graphics-v5-experimental.md).

La [Wave 13 / PR #44](https://github.com/fabriziodee/3r1-MetalBridge/pull/44) è stata integrata in `main` il 4 dicembre. Introduce un profilo isolato facoltativo per la correttezza della sincronizzazione GPU, della durata dei descriptor e del completamento degli upload. Anche Wave 14.1 è presente in `main` come profilo sperimentale, con scheduler e guardie del budget texture, streaming adattivo e notifiche alias facoltativi, gestione degli errori delle fence e raccolta/prewarm delle pipeline. Correttezza su GPU fisica, stabilità e incrementi prestazionali restano da verificare. Consulta la [guida Wave 14.1](docs/graphics-wave14.md).

Sul [commit di merge Wave 13](https://github.com/fabriziodee/3r1-MetalBridge/commit/1880ff26042ae84484efa01c6ed3c8393f3ad510), [CI](https://github.com/fabriziodee/3r1-MetalBridge/actions/runs/47274356941) e [No Game Data](https://github.com/fabriziodee/3r1-MetalBridge/actions/runs/47274356987) sono riusciti; [Runtime](https://github.com/fabriziodee/3r1-MetalBridge/actions/runs/47274356964) è stato annullato. I test automatici sono distinti dalle misure su GPU fisica.

## Validazione locale Wave 14.1 HD — 4 dicembre 2026

Su M1 Max fisico (32 GB), il profilo Wave 14.1 consolidato ha avviato e renderizzato una scena esterna interattiva a 1920×1080, scala 67%, TAA2U e RCAS 0.20. Le schermate dell'operatore mostrano 7–8 FPS host, 121,8–153,0 ms/frame, 4.792–7.931 draw/frame e 13,0–13,4 GB di memoria riportata, con durata della sessione fino a 5:55. Restano ombre squadrate e artefatti multicolore. Non è una prova dei 30 FPS sostenuti né un confronto controllato. Vedi [evidenze e limiti Wave 14.1](docs/graphics-wave14.md).

## Ripristino V10.24.1 su M1 Max

Il profilo isolato è arrivato alla scena del molo. Il rapporto riassume le acquisizioni CPU e Metal. La verifica dei 30 FPS reali resta aperta. [Checkpoint di ripristino e profilazione](docs/graphics-v10-24-1-m1-max-2026-12-02.md).

## Ultima ricerca locale — Graphics V10.13 (2 dicembre 2026)

- **V9.5:** scena Storia visibile su M1 Max, 32 GB, con upscaler temporale originale e scala interna 50%.
- **FSR 4.1.2 ARM64 INT8-SIMD:** tre frame sintetici validati tramite IPC; media dei due frame a caldo 6,902 ms. Non ancora integrato nel gameplay.
- **V10.12:** cinque tracce GPU e 2.781 target diagnostici acquisiti; individuati shader temporale candidato e binding di colore, profondità e motion.
- **V10.13:** proposta di cattura raw mirata, da compilare e validare. L'upscaler originale rimane il fallback.
- **Prestazioni:** un campione diagnostico riporta 6,2 FPS; 30 FPS reali sostenuti su M1 Max ancora da raggiungere e verificare. I benchmark M5 Pro dei contributori sono separati.

[Checkpoint tecnico V10, evidenze e limiti](docs/graphics-v10-temporal-checkpoint-2026-12-02.md). Queste tappe locali non sono funzionalità già distribuite dallo script di installazione pubblico.

## Ultimi progressi — Waves 7–12 (2 dicembre 2026)

Il profilo sperimentale facoltativo `--macos-perf` integra le [Waves 7–8 (#36)](https://github.com/fabriziodee/3r1-MetalBridge/pull/36), [Wave 9 (#38)](https://github.com/fabriziodee/3r1-MetalBridge/pull/38), [Wave 10 (#39)](https://github.com/fabriziodee/3r1-MetalBridge/pull/39) e [Wave 11 (#41)](https://github.com/fabriziodee/3r1-MetalBridge/pull/41), insieme alle ottimizzazioni CPU open-world e nitidezza texture di Wave 12. Il profilo standard Graphics V5 rimane separato.

| Ottimizzazione | Risultato riportato |
| --- | --- |
| Wave 6 | 22,8 FPS mediani; 23,9 sostenuti nella scena |
| Waves 7–8 | 30,25 FPS mediani in 240 s; 31,8 sostenuti nella scena |
| Wave 9 | 32,95–34,1 FPS sostenuti nella scena; picco 39,2 a scala 0,4 |
| Copie AliasCopy | 78 → 0 per frame |
| Tempo GPU mediano | 30,25 → 28,30 ms |
| Cache Metal PSO | 604 → 468 MB |
| Wave 10 (eliminazione stalli) | 41,3 FPS a regime (1080p @ 0,5); minimo compilazione a freddo 1,7–2,2 → 11,2 FPS (1.142 pipeline); `let_go_idle` 55,6 → 0,0 ms; `texback` 202,7 → 2,2 ms med |
| Wave 11 (MetalFX 4 + RCAS + 16:9) | `--sharp-30` (`1286×723 → 1080p`): 35,9 a regime / 40,3 picco FPS; `--quality-4k` (`3840×2160`): 25,7 a regime / 31,4 picco FPS; aggiunto `--quality-1440p` (`1280×720 → 1440p`) |
| Wave 12 (clamp MIP + CPU prep) | Clamp MIP LOD bias unwind-safe `>= -2,0` (scala `< 0,5`), 0 avvisi UAV non specchiati; `sync_heaps` 11,8–13,9 → 3,7–6,3 ms; contesa slot dinamici 27–53 → 0,3–0,4 ms; `--quality-1440p` +47,7% FPS / -21,7% prep, `--sharp-30` +27,6% FPS / -30,4% prep (run da 80 s senza contesa) |

Benchmark riportati da Yomariano su M5 Pro, 64 GB, CrossOver 26.3 e D3DMetal 4.0b3 (Waves 6–10 a 1920×1080 / scala 0,5 salvo il picco a 0,4; Waves 11–12 con `--sharp-30`, `--quality-1440p` e `--quality-4k` con Apple MetalFX 4 Temporal e RCAS solo sul piano di gioco). Non sono risultati locali M1 Max né prova di gameplay completo. Wave 9 modifica il traduttore shader con fingerprint dedicati (non presumere compatibilità con cache pre-Wave-9); Waves 10–12 non toccano `victory-shader` né `shader_cache.rs` e preservano le cache `-macos-perf` di Wave 9. La CI e i test sintetici non sostituiscono le verifiche GPU.

### Contributori principali

- [Yomariano](https://github.com/yomariano): overlay GPTK/D3DMetal (#33), ottimizzazioni Rosetta/CPU/UMA (#34), cache descriptor e sincronizzazione GPU (#36), alias zero-copy, mesh shader dinamici, sincronizzazione heap, upload texture e profiler GPU opzionale (#38), eliminazione stalli compilazione/sweep/readback e fix budget indiretto Darwin (#39), Apple MetalFX 4 Temporal nativo, RCAS solo sul piano di gioco, presentazione 16:9 e preset (#41), e clamp MIP bias & ottimizzazioni CPU open-world di Wave 12. [Report Wave 9](https://github.com/fabriziodee/3r1-MetalBridge/issues/22#issuecomment-7322492458).
- [Pumpinator](https://github.com/Pumpinator): correzione launcher CrossOver (#29), manifest e riproducibilità (#32), benchmark M6 32 GB, diagnosi MSync, pressione memoria, fence e riavvii GPU. Ha riportato una sessione di circa 30 minuti senza freeze con MSync disattivato e recupero acqua/fisica della barca tramite texture readback su un runtime esterno. [Test MSync](https://github.com/fabriziodee/3r1-MetalBridge/issues/22#issuecomment-7301175406) · [Test acqua](https://github.com/fabriziodee/3r1-MetalBridge/issues/22#issuecomment-7312435448). Il suo benchmark Metal diretto riguarda un fork esterno, non una funzionalità integrata qui.

[Guida ai profili sperimentali](docs/graphics-v5-experimental.md) · [Discussione prestazioni #22](https://github.com/fabriziodee/3r1-MetalBridge/issues/22)

## Checkpoint gameplay — 29 novembre 2026

La prova locale su MacBook Pro M1 Max, 32 GB, è arrivata alla scena della barca; l'operatore ha riportato acqua e riflessi nuovamente visibili.

![Graphics V5: scena della barca, onde e riflessi](docs/screenshots/graphics-v5-boat.jpg)

| Misura | Risultato locale |
| --- | --- |
| Tratto più lungo di telemetria del mondo | 29 min 44 s |
| FPS mediani nel tratto | 7,2 |
| Finestra di cinque minuti | 8,0 FPS mediani |
| Miglior campione | 9,8 FPS |
| Budget texture alternativo 55% | 6,7 FPS mediani in 6 min 28 s |

I campioni escludono menu e caricamento mediante una soglia di draw call; non provano input continuo o stabilità per tutta la sessione. È stato osservato anche un calo temporaneo a 1,7 FPS. Riproduzione indipendente, correttezza grafica completa e stabilità prolungata restano da verificare. [Misure e patch](docs/graphics-v5-checkpoint.md).

## Manutenzione del launcher — 1 dicembre 2026

Il branch `main` include la [PR #29](https://github.com/fabriziodee/3r1-MetalBridge/pull/29), che corregge il percorso del runtime passato a `--cx-app` di CrossOver usando l'unità Wine `Z:`. Include anche un test di regressione con Wine simulato, senza file di gioco. È una correzione di compatibilità del launcher, non un nuovo benchmark di gameplay.

Per aggiornare un checkout esistente e privo di modifiche locali, usa `git pull --ff-only`. Integrate: [compatibilità D3DMetal 3 (#30)](https://github.com/fabriziodee/3r1-MetalBridge/pull/30), [manifest build (#32)](https://github.com/fabriziodee/3r1-MetalBridge/pull/32), [overlay GPTK (#33)](https://github.com/fabriziodee/3r1-MetalBridge/pull/33), [patch facoltative Rosetta/CPU/UMA (#34)](https://github.com/fabriziodee/3r1-MetalBridge/pull/34), [checkpoint del runtime (#26)](https://github.com/fabriziodee/3r1-MetalBridge/pull/26) e [storage ibrido facoltativo (#24)](https://github.com/fabriziodee/3r1-MetalBridge/pull/24). Le correzioni post-merge unificano la selezione del backend e isolano la build sperimentale. I benchmark successivi dei contributori sono riportati nella sezione iniziale; non costituiscono una nuova validazione locale. [Guida ai profili sperimentali](docs/graphics-v5-experimental.md).

## Wave 13 — profilo sperimentale di correttezza integrato

Un profilo opzionale isolato interviene sugli errori delle fence, sulla durata dei descriptor e sul completamento degli upload. Vedi il [piano di validazione Wave 13](docs/graphics-v5-wave13-correctness.md). Il profilo è integrato, ma la validazione completa del runtime e della GPU fisica resta aperta; Wave 12 resta disponibile.

## Wave 14.1 — profilo macOS sperimentale

Usa `Setup.command --wave14` e `Play.command --wave14` per compilare e usare il profilo isolato. La [guida Wave 14.1](docs/graphics-wave14.md) descrive il prewarm delle pipeline, le opzioni GPU sperimentali e lo stato delle verifiche.

### Ripristino runtime M1 Max — 4 dicembre 2026

- Hardware: Apple M1 Max, 32 GB di memoria unificata.
- Avvio del runtime Wave 13 esistente confermato dall'operatore.
- CrossOver, GPTK4 e FastWine riutilizzati senza ricompilare.
- Rilevamento automatico dei percorsi runtime consolidati.
- Controlli di integrità SHA-256 del runtime superati.
- Corrispondenza esatta tra binario e patch ancora da verificare.
- Obiettivo di 30 FPS reali sostenuti ancora da validare.

</details>
