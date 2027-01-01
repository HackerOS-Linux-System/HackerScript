#!/usr/bin/env bash
# Bootstrap hackerc:  stage0 -> stage1 -> stage2 (= build/hackerc)
#
#   scripts/build.sh [katalog_wyjsciowy]          (domyslnie: build)
#   HACKERC_STAGE0=/sciezka/hackerc scripts/build.sh
#
# Wymaga: cargo oraz bibliotek colors, nidus, hlib (`bit install`), tak jak dotad.
# Stage0 moze byc starszym hackerc 0.7, ktory nie zna ukladu z podkatalogami:
# etap 1 buduje sie wtedy ze splaszczonej KOPII zrodel (repo nie jest zmieniane).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-build}"
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"
STAGE0="${HACKERC_STAGE0:-$(command -v hackerc || true)}"
[ -n "$STAGE0" ] && [ -x "$STAGE0" ] || { echo "brak stage0: ustaw HACKERC_STAGE0" >&2; exit 2; }
STAGE0="$(cd "$(dirname "$STAGE0")" && pwd)/$(basename "$STAGE0")"
command -v cargo >/dev/null || { echo "brak cargo" >&2; exit 2; }

WORK="$OUT/work"
rm -rf "$WORK"
mkdir -p "$WORK"
cp -r "$ROOT/hackerc" "$ROOT/libs" "$WORK/"
[ -d "$ROOT/cache" ] && cp -r "$ROOT/cache" "$WORK/"

# stage(kompilator, zrodla, nazwa)
stage() {
    local hc="$1" src="$2" name="$3"
    echo "== $name: transpilacja ($hc)"
    (cd "$src/hackerc" && "$hc" build cmd/main.hcs -o "$OUT/$name")
    local flags=""
    if [ -f "$OUT/$name/.hks-extern-links.txt" ]; then
        flags="$(awk -F'\t' '($1=="c" || $1=="cpp") && $2!="" { printf "-l%s ", $2 }' "$OUT/$name/.hks-extern-links.txt")"
    fi
    printf '%s' "$flags" > "$OUT/rustflags"
    echo "== $name: cargo"
    (cd "$OUT/$name" && RUSTFLAGS="$flags" CARGO_TARGET_DIR="$OUT/target-$name" cargo build --release)
    cp "$OUT/target-$name/release/hackerscript_app" "$OUT/$name.bin"
}

FLAT="$OUT/flat"
rm -rf "$FLAT"
cp -r "$WORK" "$FLAT"
(
    cd "$FLAT/hackerc/cmd"
    for d in */; do
        d="${d%/}"
        for f in "$d"/*.hcs; do cp "$f" "${d}_$(basename "$f")"; done
    done
    for f in backend/*.hcs; do cp "$f" "$(basename "$f" .hcs)_backend.hcs"; done
)

stage "$STAGE0" "$FLAT" stage1
stage "$OUT/stage1.bin" "$WORK" stage2
cp "$OUT/stage2.bin" "$OUT/hackerc"

# punkt staly: stage2 musi wygenerowac ten sam Rust co stage1
(cd "$WORK/hackerc" && "$OUT/hackerc" build cmd/main.hcs -o "$OUT/stage3" >/dev/null)
diff -r "$OUT/stage2/src" "$OUT/stage3/src" >/dev/null || { echo "BLAD: brak punktu stalego" >&2; exit 1; }
echo "gotowe: $OUT/hackerc (punkt staly potwierdzony)"
