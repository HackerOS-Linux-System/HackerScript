#!/usr/bin/env bash
# Czy hackerc buduje sam siebie: STAGE0 -> stage1 -> stage2, plus nazwy modulow.
# Uzycie: tests/selfbuild.sh <sciezka-do-hackerc-stage0>
# STUB_DEPS=1: atrapa ui_backend (bez bibliotek H# colors/nidus/hlib i bez H#).
set -euo pipefail
STAGE0="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
cp -r "$ROOT/hackerc" "$T/src"; cp -r "$ROOT/libs" "$T/libs"
if [ "${STUB_DEPS:-0}" = 1 ]; then cp "$ROOT/tests/selfbuild/ui_stub.hcs" "$T/src/cmd/ui_backend.hcs"; fi

stage() { # <kompilator> <nazwa>
  echo "== $2"
  (cd "$T/src" && "$1" build cmd/main.hcs -o "$T/$2" > "$T/$2.log" 2>&1) || { tail -30 "$T/$2.log"; exit 1; }
  if grep -E 'kolizja|include <.*nie znaleziono' "$T/$2.log"; then exit 1; fi
  (cd "$T/$2" && cargo build --release > "$T/$2.cargo" 2>&1) || { grep -A10 '^error' "$T/$2.cargo" | head -40; exit 1; }
}
stage "$STAGE0" stage1
stage "$T/stage1/target/release/hackerscript_app" stage2
if [ -n "${KEEP:-}" ]; then cp "$T/stage2/target/release/hackerscript_app" "$KEEP"; fi
S2="$T/stage2/target/release/hackerscript_app"
"$S2" --version

echo "== include z podkatalogow: te same nazwy plikow nie koliduja"
P="$T/p/cmd"; mkdir -p "$P/a" "$P/b"
printf 'include <a>\ninclude <b>\nfun main() [\n    log(one() + two())\n]\n' > "$P/main.hcs"
printf 'include <util>\n' > "$P/a/mod.hcs"
printf 'include <util>\n' > "$P/b/mod.hcs"
printf 'fun one() -> Int [\n    end 1\n]\n' > "$P/a/util.hcs"
printf 'fun two() -> Int [\n    end 2\n]\n' > "$P/b/util.hcs"
(cd "$T/p" && "$S2" build cmd/main.hcs -o "$T/pout" >/dev/null)
(cd "$T/pout" && cargo run -q 2>/dev/null) | grep -qx 3

echo "== kolizja nazwy modulu jest bledem"
C="$T/c/cmd"; mkdir -p "$C/a"
printf 'include <a_b>\ninclude <a/b>\nfun main() [\n]\n' > "$C/main.hcs"
echo 'fun x() [ ]' > "$C/a_b.hcs"; echo 'fun y() [ ]' > "$C/a/b.hcs"
if (cd "$T/c" && "$S2" build cmd/main.hcs -o "$T/cout" >/dev/null 2>&1); then echo "BRAK BLEDU kolizji"; exit 1; fi
echo OK
