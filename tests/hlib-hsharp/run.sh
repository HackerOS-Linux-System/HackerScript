#!/usr/bin/env bash
# Test: biblioteki H# colors/nidus/hlib uzyte WPROST z HackerScript (get <hlib:...>), zbudowane przez `bit build`
# (bit pobiera `newest`, buduje fasady C-ABI, linkuje). Wymaga: bit (z poprawkami HackerScript/hlib), hackerc w PATH, h# w PATH.
#   BIT=... HACKERC=... HSHARP=... [PLATFORM=linux-x86_64-gnu] tests/hlib-hsharp/run.sh
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
BIT="${BIT:-bit}"; HACKERC="${HACKERC:-hackerc}"; HSHARP="${HSHARP:-h#}"
if [ -z "${PLATFORM:-}" ]; then
  if rustup target list --installed 2>/dev/null | grep -q x86_64-unknown-linux-musl; then PLATFORM=linux-x86_64; else PLATFORM=linux-x86_64-gnu; fi
fi
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT; mkdir -p "$W/path"
ln -sf "$(command -v "$HACKERC")" "$W/path/hackerc"; ln -sf "$(command -v "$HSHARP")" "$W/path/h#"
cp -r "$ROOT/docs/hlib-hsharp-demo" "$W/proj"
( cd "$W/proj" && PATH="$W/path:$PATH" "$BIT" build --release --platform "$PLATFORM" >"$W/build.log" 2>&1 ) || { sed 's/\x1b\[[0-9;]*m//g' "$W/build.log" | tail -25 >&2; exit 1; }
NO_COLOR=1 "$W/proj/cache/build/release/hlib-hsharp-demo" > "$W/out.txt"
if [ "${UPDATE_EXPECTED:-}" = 1 ]; then cp "$W/out.txt" "$ROOT/tests/hlib-hsharp/expected.txt"; echo "zapisano expected.txt"; exit 0; fi
if diff -u "$ROOT/tests/hlib-hsharp/expected.txt" "$W/out.txt"; then echo "hlib-hsharp [colors+nidus+hlib wprost, $PLATFORM]: OK"; else echo "hlib-hsharp: ROZNICA" >&2; exit 1; fi
