#!/usr/bin/env bash
# Zgodnosc stdlib: ten sam program na kazdym dostepnym celu -> conformance.out
#   tests/stdlib/run.sh <hackerc>
set -u
HC="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$DIR/../.." && pwd)"
T="$(mktemp -d)"
# zrodlo lezy wewnatrz repo, zeby `get <std:...>` znalazlo libs/
W="$(mktemp -d "$ROOT/.conf.XXXXXX")"
trap 'rm -rf "$T" "$W"' EXIT
export CARGO_TARGET_DIR="${CARGO_TARGET_DIR:-$T/target}"
rc=0
report() {
    if diff "$T/out" "$DIR/conformance.out" >>"$T/log" 2>&1; then echo "PASS stdlib/$1"
    else echo "FAIL stdlib/$1"; tail -15 "$T/log"; rc=1; fi
    : >"$T/out"; : >"$T/log"
}
cd "$T"
if command -v cargo >/dev/null; then
    { for m in io path string math env os json; do echo "get <std:$m>"; done; cat "$DIR/conformance.body"; } >"$W/main.hcs"
    "$HC" build "$W/main.hcs" -o "$T/rs" >"$T/log" 2>&1 && (cd "$T/rs" && cargo run -q >"$T/out" 2>>"$T/log")
    report rust
fi
if command -v node >/dev/null; then
    { echo "use <lang:javascript>"; cat "$DIR/conformance.body"; } >"$W/main.hcs"
    "$HC" js "$W/main.hcs" -o "$T/c.js" >"$T/log" 2>&1 && node "$T/c.js" >"$T/out" 2>>"$T/log"
    report javascript
fi
if command -v kotlinc >/dev/null && command -v java >/dev/null; then
    { echo "use <lang:kotlin>"; cat "$DIR/conformance.body"; } >"$W/main.hcs"
    "$HC" kotlin "$W/main.hcs" -o "$T/c.kt" >"$T/log" 2>&1 &&
        kotlinc -nowarn "$T/c.kt" -include-runtime -d "$T/c.jar" >>"$T/log" 2>&1 &&
        java -jar "$T/c.jar" >"$T/out" 2>>"$T/log"
    report kotlin
fi
exit $rc
