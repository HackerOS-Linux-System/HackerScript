# Android: `use <os:android>` + `use <lang:kotlin>`

```
use <os:android>      !! wymaga use <lang:kotlin> w tym samym pliku
use <lang:kotlin>
```

Kotlin ze składnią HackerScript. `hackerc` sprawdza gramatykę i tłumaczy `.hcs` na `.kt`
**z zachowaniem numerów linii**; typy, przeciążenia i API z JAR/AAR sprawdza `kotlinc`.
Nieznana składnia = błąd, bez częściowego wyniku.

## Różnice względem Kotlina

| HackerScript | Kotlin |
|---|---|
| `[ ... ]` (blok, ciało, lambda) | `{ ... }` |
| `!!` komentarz | `//` |
| `x.unwrap()` | `x!!` |
| `and` `or` `not` (logiczne) | `&&` `\|\|` `!` |
| `bit.and(m)` | bitowe `bit and m` |
| `if a > b [ ] elif c [ ] else [ ]` | `if (a > b) { } else if (c) { } else { }` |
| `for x in xs [ ]`, `while c [ ]` | z nawiasami |
| `when x [ 1 -> a ]`, `catch e: T [ ]` | `when (x) { }`, `catch (e: T) { }` |
| `end` / `end x` / `end@etykieta` | `return` / `return x` / `return@etykieta` |
| `-> Typ` albo `: Typ` | `: Typ` |
| `Str`, `Bool`, `Fn(Int) -> Int` | `String`, `Boolean`, `(Int) -> Int` |
| `async fun` | `suspend fun` |
| `struct P [ x: Int ]` | `data class P(var x: Int)` |
| `enum E [ A, B ]` | `enum class E { A, B }` |
| `let x`, `const X` | `var x`, `const val X` |
| `log(a, b)`, `elog(a)` | `println`, `System.err.println` |

`Int` to tutaj Kotlinowy `Int` (32 bity) - inaczej niż w pozostałych backendach (64 bity).

## Reguła `[`

* **Przyklejone** (`a[0]`, `map["k"]`) to indeks.
* **Po spacji** (`items.map [ it * 2 ]`, `Column(m) [ ]`) to trailing lambda.
* W warunkach `if`/`while`/`for`/`when` trailing lambdę trzeba objąć nawiasami: `if (xs.any [ it > 0 ]) [ ]`.

## Nieobsługiwane

`&&` `||` `{ }` `match` `impl` `trait` `await` `spawn` `direct` `native` `manual` `region` `get <...>`,
anonimowe `fun`, `where`, samodzielne bloki. Wnętrze `${...}` w napisach trafia do Kotlina bez zmian.

## Polecenia

* `hackerc android init <katalog>` - nowy projekt.
* `hackerc android import <plik.kt|katalog> -o <wyjście>` - Kotlin -> `.hcs`. Nie nadpisuje plików.
* `hackerc android setup [katalog]` - konfiguracja Gradle (robi to też `build`).
* `hackerc android <plik|katalog> [-o wyjście]` - samo tłumaczenie.
* `hackerc check` / `lint` / LSP - składnia i dyrektywy (bez typów).
* `hackerc build <plik.hcs> [--release]` - konfiguracja, Gradle, błędy mapowane na `.hcs`.
* `bit init <nazwa> --lang android`, `bit build [--release]`, `bit check`, `bit run` (adb) - to samo przez `bit`.

W dialekcie bitowe operacje to `a bitor b`, `a bitand b` (`and`/`or` są logiczne).

## Struktura projektu

```
projekt/
  cmd/*.hcs                (podkatalogi dozwolone)
  Bit.hk                   ([android] + [android-dependencies])
  res/ assets/             (opcjonalnie)
  AndroidManifest.xml      (opcjonalnie - bez niego powstaje domyślny z MainActivity)
  proguard-rules.pro       (opcjonalnie)
```

`hackerc build <projekt> [--release]` generuje Gradle w `cache/android/` i zapisuje APK w `build/`.
Release jest podpisany kluczem z `ANDROID_KEYSTORE`, `ANDROID_KEYSTORE_PASSWORD`,
`ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`, a bez nich kluczem debug (nie do publikacji).
Stary układ `app/src/main/hcs/` nadal działa.

## Gradle

`hackerc` działa w jednym z dwóch trybów:

* **`Bit.hk` z `[android]`** - `settings.gradle.kts`, `build.gradle.kts` i `app/build.gradle.kts` są
  generowane przy każdym buildzie (plików bez nagłówka `hackerc` nie nadpisuje).
* **Istniejący projekt** - dopisywany jest tylko blok `>>> hackerscript` w `app/build.gradle.kts`.

Gradle: `$HACKERC_GRADLE`, potem `gradlew` (z jar-em wrappera), na końcu pobranie do
`~/.cache/hackerc` z kontrolą SHA-256. Potrzebne `curl`, `unzip`, `sha256sum`, JDK 17+.
Android SDK **nie jest pobierany** (wymaga akceptacji licencji): ustaw `ANDROID_HOME`.

```
[android]
-> application-id => org.example.app
-> min-sdk => 26
-> compile-sdk => 35
-> version-code => 1
-> gradle => 8.11.1
-> agp => 8.7.3
-> kotlin => 2.0.21
-> compose => true

[android-dependencies]
-> compose-bom => platform:androidx.compose:compose-bom:2024.12.01
-> material3 => androidx.compose.material3:material3
-> tooling => debug:androidx.compose.ui:ui-tooling
```

## Przenoszenie istniejącej aplikacji

1. `hackerc android import app/src/main/java/<pakiet> -o cmd`
2. Usuń przeniesione `.kt` (inaczej będą zduplikowane klasy).
3. Przenieś `res/`, manifest i zależności do `Bit.hk`, potem `hackerc build .`

## Testy

`bash scripts/wren.sh tests/android/run.wren <hackerc>` (potrzebny `kotlinc`; `tests/android/stubs/` to zaślepki API Androida).
