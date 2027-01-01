#!/usr/bin/env bash
# Buduje playground (kompilator w WASM) do build/playground/.
#   scripts/build_playground.sh [katalog]     HACKERC=/sciezka/hackerc
# Wymaga celu wasm32-unknown-unknown (`rustup target add wasm32-unknown-unknown`).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-build/playground}"
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"
HC="${HACKERC:-$(command -v hackerc || true)}"
[ -x "$HC" ] || { echo "brak hackerc: ustaw HACKERC" >&2; exit 2; }
HC="$(cd "$(dirname "$HC")" && pwd)/$(basename "$HC")"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cp -r "$ROOT/hackerc" "$ROOT/libs" "$WORK/"
cp "$ROOT/playground/web/ui_plain.hcs" "$WORK/hackerc/cmd/ui_backend.hcs"
cp "$ROOT/playground/web/entry.hcs" "$WORK/hackerc/cmd/pg_entry.hcs"
# kolory terminala ciagna termios i procesy - w WASM zastepujemy je niczym
sed -i '/^get <std:term>/d' "$WORK/hackerc/cmd/diagnostics.hcs"
for f in c_bold_red c_bold_yellow c_bold_cyan c_bold c_gray; do
    printf '\nfun %s(s: Str) -> Str [\n    end s\n]\n' "$f" >>"$WORK/hackerc/cmd/diagnostics.hcs"
done
(cd "$WORK/hackerc" && "$HC" build cmd/pg_entry.hcs -o "$WORK/crate" >/dev/null)

mv "$WORK/crate/src/main.rs" "$WORK/crate/src/lib.rs"
cat "$ROOT/playground/web/glue.rs" >>"$WORK/crate/src/lib.rs"
awk '/^\[\[bin\]\]/{skip=1;next} /^\[/{skip=0} !skip' "$WORK/crate/Cargo.toml" >"$WORK/manifest.tmp"
# w przegladarce nie ma watkow: runtime async nie jest potrzebny kompilatorowi
sed -i 's/"rt-multi-thread", /"rt", /' "$WORK/manifest.tmp"
: >"$WORK/crate/src/_hks_async_rt.rs"
printf '\n[lib]\ncrate-type = ["cdylib"]\n' >>"$WORK/manifest.tmp"
cp "$WORK/manifest.tmp" "$WORK/crate/Cargo.toml"
(cd "$WORK/crate" && CARGO_TARGET_DIR="${CARGO_TARGET_DIR:-$WORK/target}" cargo build --profile fast --target wasm32-unknown-unknown --lib)
cp "${CARGO_TARGET_DIR:-$WORK/target}/wasm32-unknown-unknown/fast/"*.wasm "$OUT/playground.wasm"
cp "$ROOT/playground/web/index.html" "$ROOT/playground/web/compiler.js" "$OUT/"
echo "gotowe: $OUT  (podglad: python3 -m http.server -d $OUT)"
