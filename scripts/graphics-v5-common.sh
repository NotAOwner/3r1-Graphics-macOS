# Shared initialization for Setup.command and Play.command (macOS Bash 3.2).
fail() {
    printf 'Graphics V5: %s\n' "$*" >&2
    exit 1
}

STATE=${GRAPHICS_V5_HOME:-"$HOME/Library/Application Support/3r1/Graphics-V5"}
BOTTLES=${GRAPHICS_V5_BOTTLES:-"$HOME/Library/Application Support/CrossOver/Bottles"}
if [ -n "${GRAPHICS_V5_CROSSOVER_APP:-}" ]; then
    CX_APP=$GRAPHICS_V5_CROSSOVER_APP
elif [ -d "/Applications/CrossOver.app" ]; then
    CX_APP=/Applications/CrossOver.app
else
    CX_APP="$HOME/Applications/CrossOver.app"
fi
CX_ROOT="$CX_APP/Contents/SharedSupport/CrossOver"
WINE="$CX_ROOT/bin/wine"
BIN="$STATE/bin"
PIN=d28238f9da092b4d6a851de01ff5191cfaf295c1
UPSTREAM=https://github.com/Ahmet-Dedeler/VIctory.git

validate_inputs() {
    case "$STATE:$BOTTLES:$CX_APP:$GAME_DIR" in
        *$'\n'*|*$'\r'*) fail 'I percorsi devono stare su una sola riga.' ;;
    esac
    case "$STATE" in /*) ;; *) fail 'GRAPHICS_V5_HOME deve essere un percorso assoluto.' ;; esac
    case "$BOTTLES" in /*) ;; *) fail 'GRAPHICS_V5_BOTTLES deve essere un percorso assoluto.' ;; esac
    case "$CX_APP" in /*) ;; *) fail 'GRAPHICS_V5_CROSSOVER_APP deve essere un percorso assoluto.' ;; esac
    case "$GAME_DIR" in /*) ;; *) fail 'Indica il percorso assoluto della cartella del gioco.' ;; esac
    case "$BOTTLE" in ''|.|..|*/*|*\\*|*$'\n'*|*$'\r'*) fail 'Nome bottle non valido.' ;; esac
    [ -f "$GAME_DIR/game_scarlett_master.exe" ] || fail "Eseguibile del gioco assente in $GAME_DIR."
    [ -x "$WINE" ] || fail "CrossOver non trovato in $CX_APP."
    [ -d "$BOTTLES/$BOTTLE/drive_c" ] || fail "Crea la bottle a 64 bit '$BOTTLE' in CrossOver."
}

read_runtime() {
    [ -f "$BIN/runtime.sha256" ] || fail 'Installazione mancante. Esegui Setup.command.'
    (cd "$BIN" && /usr/bin/shasum -a 256 -c runtime.sha256 >/dev/null) ||
        fail 'Il controllo di integrità del runtime è fallito. Ripristina i file originali o prepara una nuova cartella con GRAPHICS_V5_HOME.'
}

validate_fastwine() {
    [ -n "$FAST_SERVER" ] || return 0
    case "$FAST_SERVER" in
        *$'\n'*|*$'\r'*) fail 'Il percorso FastWine deve stare su una riga.' ;;
        /*) ;;
        *) fail 'Il percorso FastWine deve essere assoluto.' ;;
    esac
    [ -x "$FAST_SERVER" ] || fail "FastWine non eseguibile: $FAST_SERVER."
    local cx_version
    cx_version=$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$CX_APP/Contents/Info.plist" 2>/dev/null) ||
        fail 'Versione CrossOver non leggibile.'
    case "$cx_version" in 26.3|26.3.*) ;; *) fail 'FastWine richiede CrossOver 26.3.' ;; esac
}
