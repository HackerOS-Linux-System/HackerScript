#!/usr/bin/env bash
# Testy dialektow: C#, Swift, wspolny kod, fmt, importery, LSP, bledy.
# Uzycie: tests/dialects/run.sh <hackerc> [--update]   (--update: nowe pliki wzorcowe)
# kotlinc / dotnet / swiftc: uzywane, gdy sa w PATH; bez nich testy sa pomijane.
set -euo pipefail
HC="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
D="$(cd "$(dirname "$0")" && pwd)"; R="$D/../.."
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
ok() { echo "  ok    $*"; }
skip() { echo "  SKIP  $*"; }
fail() { echo "  FAIL  $*"; exit 1; }
golden() { # <wynik> <wzorzec>; sciezki bezwzgledne w wyniku zamieniane na <R>
  sed "s#$(cd "$R" && pwd)#<R>#g" "$1" > "$T/g"
  if [ "${UPDATE:-0}" = 1 ]; then cp "$T/g" "$2"; fi
  diff -u "$2" "$T/g" || fail "$(basename "$2")"
  ok "$(basename "$2")"
}
[ "${2:-}" = "--update" ] && UPDATE=1

echo "== tlumaczenie na C# i Swift (pliki wzorcowe)"
"$HC" csharp "$R/docs/csharp-app/cmd/main.hcs" -o "$T/main.cs" >/dev/null; golden "$T/main.cs" "$D/golden-csharp.cs"
"$HC" swift "$R/docs/swift-app/cmd/main.hcs" -o "$T/main.swift" >/dev/null; golden "$T/main.swift" "$D/golden-swift.swift"

echo "== wspolny kod -> Kotlin, C#, Swift"
S="$R/docs/shared-example/shared"
for t in kotlin csharp swift; do "$HC" shared "$S" --target $t -o "$T/sh-$t" >/dev/null || fail "shared $t"; ok "shared $t"; done
if command -v kotlinc >/dev/null; then
  kotlinc "$T"/sh-kotlin/*.kt "$D/Main.kt" -include-runtime -d "$T/k.jar" 2>"$T/k.log" || { cat "$T/k.log"; fail kotlinc; }
  java -Dfile.encoding=UTF-8 -Dsun.stdout.encoding=UTF-8 -jar "$T/k.jar" "$D/sample.js" > "$T/k.out"; diff "$D/expected.txt" "$T/k.out" || fail "Kotlin: zly wynik"; ok "Kotlin: kompilacja i wynik"
else skip kotlinc; fi
if command -v dotnet >/dev/null; then
  mkdir "$T/cs"; cp "$T"/sh-csharp/*.cs "$D/Main.cs" "$D/t.csproj" "$T/cs/"
  dotnet build "$T/cs" -o "$T/cs/out" > "$T/cs.log" 2>&1 || { grep error "$T/cs.log"; fail dotnet; }
  dotnet "$T/cs/out/t.dll" "$D/sample.js" > "$T/cs.out"; diff "$D/expected.txt" "$T/cs.out" || fail "C#: zly wynik"; ok "C#: kompilacja i wynik"
else skip dotnet; fi
if command -v swiftc >/dev/null; then
  printf 'import Foundation\nlet a = parseReleases(try! String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8), "en")\nprint(a.count)\nfor r in a { print(describe(r)) }\n' > "$T/sh-swift/main.swift"
  swiftc "$T"/sh-swift/*.swift -o "$T/sw" || fail swiftc
  "$T/sw" "$D/sample.js" > "$T/sw.out"; diff "$D/expected.txt" "$T/sw.out" || fail "Swift: zly wynik"; ok "Swift: kompilacja i wynik"
else skip swiftc; fi

echo "== bledy wspolnego podzbioru"
printf 'use <lang:shared>\nfun f(a: List<Int>) [\n    list_push(a, 1)\n]\n' > "$T/bad.hcs"
if "$HC" shared "$T/bad.hcs" --target swift -o "$T/x" > "$T/bad.log" 2>&1; then fail "list_push na parametrze przeszlo"; fi
grep -q 'bad.hcs:3' "$T/bad.log" || fail "zla linia bledu"; ok "list_push tylko na liscie lokalnej"

echo "== fmt: idempotentny i nie zmienia tlumaczenia"
for f in "$R"/docs/csharp-app/cmd/main.hcs "$R"/docs/swift-app/cmd/main.hcs "$S"/releases.hcs; do
  cp "$f" "$T/f.hcs"; sed -i 's/^[ \t]*//' "$T/f.hcs"
  "$HC" fmt "$T/f.hcs" >/dev/null; "$HC" fmt "$T/f.hcs" --check >/dev/null 2>&1 || fail "fmt nieidempotentny: $f"
  diff -q <(tr -d ' \t' < "$f") <(tr -d ' \t' < "$T/f.hcs") >/dev/null || fail "fmt zmienil kod: $f"
done; ok fmt

echo "== importery: tam i z powrotem te same tokeny"
tok() { sed -E 's#//.*##' "$1" | grep -v '^#sourceLocation' | tr -d ' \t\n;()'; }
mkdir -p "$T/imp/sw" "$T/imp/kt"; cp "$D/import/View.swift" "$T/imp/sw/"; cp "$D/import/Model.kt" "$T/imp/kt/"
"$HC" swift import "$T/imp/sw" -o "$T/imp/swh" >/dev/null; "$HC" swift "$T/imp/swh/View.hcs" -o "$T/imp/View.swift" >/dev/null
[ "$(tok "$D/import/View.swift")" = "$(tok "$T/imp/View.swift")" ] || fail "import Swift"; ok "Swift"
"$HC" android import "$T/imp/kt" -o "$T/imp/kth" >/dev/null; "$HC" android "$T/imp/kth" -o "$T/imp/ktb" >/dev/null
[ "$(tok "$D/import/Model.kt")" = "$(tok "$T/imp/ktb/Model.kt")" ] || fail "import Kotlin"; ok "Kotlin"

echo "== LSP"
python3 "$D/lsp.py" "$HC" || fail LSP; ok "hover, definicja, podpowiedzi, symbole"

echo "== bledy kompilatora w jezyku dialektu"
if command -v dotnet >/dev/null; then
  mkdir -p "$T/e/cmd"; printf '[package]\n-> name => e\n-> version => 1.0.0\n' > "$T/e/Bit.hk"
  printf 'use <lang:c#>\nfun main() [\n    let x: Int = "a"\n]\n' > "$T/e/cmd/main.hcs"
  if "$HC" build "$T/e" > "$T/e.log" 2>&1; then fail "blad typu przeszedl"; fi
  grep -q 'main.hcs(3,' "$T/e.log" || { cat "$T/e.log"; fail "brak linii .hcs"; }
  grep -q "'Str' to 'Int'" "$T/e.log" || { grep error "$T/e.log"; fail "terminy C# nie przetlumaczone"; }
  ok "dotnet: plik, linia i nazwy typow"
else skip dotnet; fi
echo OK
