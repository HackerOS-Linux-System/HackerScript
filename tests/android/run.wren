#!/usr/bin/env bash
# tests/android/run.sh <hackerc>   (wymaga kotlinc i java w PATH)
set -euo pipefail
HC="$(realpath "$1")"
cd "$(dirname "$0")/../.."
KH="$(dirname "$(dirname "$(readlink -f "$(command -v kotlinc)")")")"
CP="$KH/lib/kotlinx-coroutines-core-jvm.jar"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT

echo "== jezyk: tlumaczenie, kotlinc, uruchomienie"
"$HC" android tests/android/lang.hcs -o "$T/Lang.kt"
[ "$(wc -l < tests/android/lang.hcs)" = "$(wc -l < "$T/Lang.kt")" ]
kotlinc -nowarn -cp "$CP" "$T/Lang.kt" -d "$T/lang.jar"
java -cp "$T/lang.jar:$CP:$KH/lib/kotlin-stdlib.jar" test.lang.LangKt | diff - tests/android/lang.out

echo "== znaki spoza ASCII"
"$HC" android tests/android/utf8.hcs -o "$T/Utf8.kt"
kotlinc -nowarn "$T/Utf8.kt" -d "$T/utf8.jar"

echo "== import z Kotlina"
"$HC" android import tests/android/sample.kt -o "$T/imp/sample.hcs"
"$HC" android "$T/imp" -o "$T/impkt"
kotlinc -nowarn "$T/impkt/sample.kt" -d "$T/sample.jar"

echo "== projekt: init, Bit.hk -> Gradle, idempotentny setup"
"$HC" android init "$T/np"
grep -q 'compose-bom' "$T/np/Bit.hk"
test -f "$T/np/cmd/main.hcs"
"$HC" android "$T/np/cmd" -o "$T/npk"
mkdir -p "$T/old/app"; echo 'rootProject.name="old"' > "$T/old/settings.gradle.kts"
echo 'plugins { }' > "$T/old/app/build.gradle.kts"
"$HC" android setup "$T/old"; cp "$T/old/app/build.gradle.kts" "$T/first"
"$HC" android setup "$T/old"
cmp "$T/first" "$T/old/app/build.gradle.kts"

echo "== przykladowa aplikacja Compose (zaslepki API)"
"$HC" android docs/android-app/cmd -o "$T/app"
kotlinc -nowarn -cp "$CP" tests/android/stubs/*.kt $(find "$T/app" -name '*.kt') -d "$T/app.jar"

echo "== bledy musza byc odrzucone"
for f in tests/android/errors/*.hcs; do
  if "$HC" check "$f" >/dev/null 2>&1; then echo "BRAK BLEDU: $f"; exit 1; fi
done
echo OK
