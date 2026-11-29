# 3r1 Graphics macOS

Launcher sperimentale Graphics V5 per eseguire una copia Xbox Series compatibile di GTA VI su Apple Silicon con VIctory, CrossOver e D3DMetal.

**Prima installazione:** segui il [tutorial passo passo](docs/graphics-v5-tutorial.md). Esegui `Setup.command` una volta per compilare il runtime e salvare il percorso del gioco. Per le sessioni successive apri `Play.command`.

Il profilo riprende le impostazioni locali di Graphics V5 con profilo Series S, output **1920×1080**, scala di rendering **50%**, budget texture **70%**, ZeroCopy e recupero di mesh shader e acqua. Il budget **55%** è selezionabile per i confronti. La prova di riferimento usava FastWine 26.3, disponibile come opzione del launcher.

## Graphics V5 sulla barca

![Cattura locale di Graphics V5 nella scena della barca, con onde e riflessi](docs/screenshots/graphics-v5-boat.jpg)

Sul MacBook Pro M1 Max da 32 GB, il run più lungo ha registrato **29 min 44 s di telemetria del mondo a 7,2 FPS mediani**. Il prossimo obiettivo è **60 minuti consecutivi in modalità storia ad almeno 8 FPS mediani reali**. [Risultati e patch](docs/graphics-v5-checkpoint.md) · [Roadmap](ROADMAP.md)

## Sorgenti e storico

Il setup costruisce VIctory dalla [revisione upstream fissata](https://github.com/Ahmet-Dedeler/VIctory/commit/d28238f9da092b4d6a851de01ff5191cfaf295c1) con le due patch pubblicate nel checkpoint. CrossOver, le DLL DirectX Shader Compiler e i file del gioco provengono dalle rispettive installazioni locali. Il progetto è indipendente da Rockstar e CodeWeavers.

I risultati e gli esperimenti del precedente progetto Leonida restano consultabili. [Archivio del progetto](README.leonida-archive.md) · [Progressi](PROGRESS.md) · [Licenza GPL-3.0](LICENSE)
