#!/bin/bash
set -euo pipefail

ROOT=$(cd "$(dirname "$0")" && pwd -P)
source "$ROOT/scripts/graphics-v5-common.sh"

usage() {
    cat <<'USAGE'
Uso: ./Setup.command --game-dir "/percorso/gioco" --dxc-dir "/percorso/DXC/bin/x64" [--bottle GraphicsV5] [--fast-server /percorso/wineserver]
     ./Setup.command [--source-repo "/checkout/VIctory"] [--offline] [--macos-perf]
Senza i percorsi, il setup li chiede nel Terminale. --offline richiede sorgente locale e dipendenze Cargo già in cache.
--macos-perf applica anche le patch opzionali Rosetta wide-stores e ottimizzazioni CPU/UMA Apple Silicon.
USAGE
}

GAME_DIR=
DXC_DIR=
BOTTLE=GraphicsV5
FAST_SERVER=${GRAPHICS_V5_FAST_SERVER:-}
SOURCE_REPO=$UPSTREAM
OFFLINE=()
MACOS_PERF=0
while [ "$#" -gt 0 ]; do
    case "$1" in
        --game-dir|--dxc-dir|--bottle|--source-repo|--fast-server)
            [ "$#" -ge 2 ] && [ -n "$2" ] || fail "Valore mancante per $1."
            case "$1" in
                --game-dir) GAME_DIR=$2 ;;
                --dxc-dir) DXC_DIR=$2 ;;
                --bottle) BOTTLE=$2 ;;
                --source-repo) SOURCE_REPO=$2 ;;
                --fast-server) FAST_SERVER=$2 ;;
            esac
            shift 2 ;;
        --offline) OFFLINE=(--offline); shift ;;
        --macos-perf) MACOS_PERF=1; shift ;;
        --help|-h) usage; exit 0 ;;
        *) fail "Opzione sconosciuta: $1. Usa --help." ;;
    esac
done
if [ -z "$GAME_DIR" ]; then
    [ -t 0 ] || fail 'Indica --game-dir.'
    read -r -p 'Percorso assoluto della cartella del gioco: ' GAME_DIR
fi
validate_inputs
validate_fastwine

umask 077
mkdir -p "$STATE"
if [ -e "$BIN" ]; then
    read_runtime
else
    if [ -z "$DXC_DIR" ]; then
        [ -t 0 ] || fail 'Indica --dxc-dir.'
        read -r -p 'Cartella bin/x64 di DirectX Shader Compiler: ' DXC_DIR
    fi
    for dll in dxcompiler.dll dxil.dll; do
        [ -f "$DXC_DIR/$dll" ] || fail "$dll assente in $DXC_DIR."
        /usr/bin/file -b "$DXC_DIR/$dll" | /usr/bin/grep -Eq 'PE32\+.*x86-64' ||
            fail "$dll deve essere la versione Windows x64."
    done
    command -v rustup >/dev/null || fail 'Installa Rust con rustup e aggiungilo al PATH.'
    export PATH="/opt/homebrew/bin:$PATH"
    command -v x86_64-w64-mingw32-gcc >/dev/null || fail 'Installa mingw-w64 con Homebrew.'
    export CARGO_TARGET_X86_64_PC_WINDOWS_GNU_LINKER=$(command -v x86_64-w64-mingw32-gcc)
    if [ "${OFFLINE[0]:-}" = --offline ]; then
        [ -d "$SOURCE_REPO" ] || fail 'Usa --source-repo con un checkout locale per --offline.'
    fi

    build=$(mktemp -d "$STATE/build.XXXXXXXX")
    printf 'Build e log: %s\n' "$build"
    git -C "$build" init --quiet
    git -C "$build" fetch --quiet --depth=1 -- "$SOURCE_REPO" "$PIN"
    git -C "$build" checkout --quiet --detach "$PIN"
    patches=("$ROOT/docs/graphics-v5-v4-base.patch" "$ROOT/docs/graphics-v5-xor-water-recovery.patch")
    if [ "$MACOS_PERF" -eq 1 ]; then
        patches+=(
            "$ROOT/docs/graphics-v5-rosetta-wide-stores.patch"
            "$ROOT/docs/graphics-v5-macos-perf.patch"
        )
    fi
    patches=()
    for patch in $PATCHES; do patches+=("$ROOT/$patch"); done
    git -C "$build" apply --check "${patches[@]}"
    git -C "$build" apply "${patches[@]}"
    if [ "${OFFLINE[0]:-}" = --offline ]; then
        rustup target list --installed --toolchain 1.98.1 | grep -qx x86_64-pc-windows-gnu ||
            fail 'Installa prima il target x86_64-pc-windows-gnu per Rust 1.98.1.'
    else
        rustup toolchain install 1.98.1 --profile minimal --target x86_64-pc-windows-gnu
    fi
    (
        cd "$build"
        rustup run 1.98.1 cargo build --release --locked "${OFFLINE[@]:+${OFFLINE[@]}}" \
            --target-dir "$build/target" --target x86_64-pc-windows-gnu -p victory
    ) 2>&1 | tee "$build/build.log"

    mkdir "$build/bin"
    cp "$build/target/x86_64-pc-windows-gnu/release/victory.exe" "$DXC_DIR/dxcompiler.dll" "$DXC_DIR/dxil.dll" "$build/bin/"
    (cd "$build/bin" && /usr/bin/shasum -a 256 victory.exe dxcompiler.dll dxil.dll > runtime.sha256)
    # Metadata beside the runtime, not part of runtime.sha256: the integrity check is unchanged.
    write_build_manifest "$build/bin/build-manifest.txt" "$ROOT" "$build/bin/victory.exe" \
        "$(rustflags_record "${RUSTFLAGS:-}")"
    [ ! -e "$BIN" ] || fail "Una seconda installazione ha già creato $BIN."
    /bin/mv -n "$build/bin" "$STATE"
    [ ! -e "$build/bin" ] || fail "Installazione concorrente rilevata."
    read_runtime
fi

settings=$(mktemp "$STATE/settings.XXXXXXXX")
printf '%s\n%s\n%s\n' "$GAME_DIR" "$BOTTLE" "$FAST_SERVER" > "$settings"
/bin/mv -f "$settings" "$STATE/settings"
printf 'Graphics V5 pronto. Apri Play.command oppure esegui ./Play.command --check.\n'
