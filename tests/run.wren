#!/usr/bin/env bash
# Testy hackerc:  tests/run.sh [sciezka/do/hackerc]   (albo zmienna HACKERC)
# Brak narzedzia (cargo, node, kotlinc, python3) = SKIP tej sekcji.
set -u
cd "$(dirname "$0")/.."
HC="${1:-${HACKERC:-build/hackerc}}"
[ -x "$HC" ] || { echo "brak hackerc: $HC" >&2; exit 2; }
HC="$(cd "$(dirname "$HC")" && pwd)/$(basename "$HC")"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
export CARGO_TARGET_DIR="${CARGO_TARGET_DIR:-$T/target}"
pass=0 fail=0
ok()   { pass=$((pass + 1)); echo "PASS $1"; }
bad()  { fail=$((fail + 1)); echo "FAIL $1"; [ -f "$T/log" ] && tail -15 "$T/log"; }
have() { command -v "$1" >/dev/null 2>&1 || { echo "SKIP $2 (brak $1)"; return 1; }; }

echo "== diagnostyki"
for f in tests/errors/*.hcs; do
    n="$(basename "$f" .hcs)"
    "$HC" check "$f" >"$T/log" 2>&1
    if [ $? -ne 0 ] || [ "${n%%_*}" != "E0100" ]; then
        grep -q "${n%%_*}" "$T/log" && ok "$n" || bad "$n"
    else
        bad "$n"
    fi
done

echo "== tabela typow"
"$HC" types tests/types/sample.hcs >"$T/types.out" 2>&1
diff "$T/types.out" tests/types/sample.out >"$T/log" && ok "types/sample" || bad "types/sample"

echo "== przyklady z docs"
for f in docs/*/cmd/main.hcs; do
    "$HC" check "$f" >"$T/log" 2>&1 && ok "$f" || bad "$f"
done

echo "== programy (Rust)"
if have cargo "tests/lang"; then
    for f in tests/lang/*.hcs; do
        n="$(basename "$f" .hcs)"
        if "$HC" build "$f" -o "$T/$n" >"$T/log" 2>&1 &&
           (cd "$T/$n" && cargo run -q >"$T/$n.out" 2>"$T/log") &&
           diff "$T/$n.out" "tests/lang/$n.out" >"$T/log"; then ok "lang/$n"; else bad "lang/$n"; fi
    done
fi

echo "== JavaScript"
if have node "tests/js"; then
    for f in tests/js/*.hcs; do
        n="$(basename "$f" .hcs)"
        if "$HC" js "$f" -o "$T/$n.js" >"$T/log" 2>&1 &&
           node "$T/$n.js" >"$T/$n.out" 2>"$T/log" &&
           diff "$T/$n.out" "tests/js/$n.out" >"$T/log"; then ok "js/$n"; else bad "js/$n"; fi
    done
fi

echo "== Kotlin"
if have kotlinc "tests/kotlin" && have java "tests/kotlin"; then
    for f in tests/kotlin/*.hcs; do
        n="$(basename "$f" .hcs)"
        if "$HC" kotlin "$f" -o "$T/$n.kt" >"$T/log" 2>&1 &&
           kotlinc -nowarn "$T/$n.kt" -include-runtime -d "$T/$n.jar" >"$T/log" 2>&1 &&
           java -jar "$T/$n.jar" >"$T/$n.out" 2>"$T/log" &&
           diff "$T/$n.out" "tests/kotlin/$n.out" >"$T/log"; then ok "kotlin/$n"; else bad "kotlin/$n"; fi
    done
    if "$HC" android docs/android-app/cmd -o "$T/app" >"$T/log" 2>&1 &&
       kotlinc -nowarn tests/android/stubs/*.kt $(find "$T/app" -name '*.kt') -d "$T/app.jar" >"$T/log" 2>&1
    then ok "docs/android-app (kotlinc + zaslepki)"; else bad "docs/android-app"; fi
fi

echo "== stdlib (zgodnosc celow)"
if tests/stdlib/run.sh "$HC" >"$T/conf" 2>&1; then
    while read -r _ n; do ok "$n"; done < <(grep '^PASS' "$T/conf")
else
    cat "$T/conf"; bad "stdlib"
fi

echo "== run / test / podpowiedzi"
"$HC" check tests/devtools/typo.hcs >"$T/log" 2>&1
grep -q "czy chodzilo o 'total'" "$T/log" && ok "podpowiedz nazwy" || bad "podpowiedz nazwy"
if have cargo "hackerc run"; then
    [ "$(HOME="$T/home" CARGO_HOME="${CARGO_HOME:-$HOME/.cargo}" "$HC" run tests/devtools/args.hcs -- ala 2>"$T/log")" = "arg ala" ] && ok "hackerc run" || bad "hackerc run"
fi
if have node "hackerc test --js"; then
    "$HC" test tests/devtools/unit.hcs --js >"$T/log" 2>&1
    [ $? -eq 1 ] && grep -q "testy: 1 PASS, 1 FAIL" "$T/log" && ok "hackerc test --js" || bad "hackerc test --js"
    "$HC" test tests/devtools/unit.hcs --js --filter doda >"$T/log" 2>&1 && ok "hackerc test --filter" || bad "hackerc test --filter"
fi

echo "== LSP"
if have python3 "tests/lsp"; then
    if python3 tests/lsp/run.py "$HC" >"$T/log" 2>&1; then ok "lsp"; else bad "lsp"; fi
fi

echo
echo "wynik: $pass PASS, $fail FAIL"
[ "$fail" -eq 0 ]
