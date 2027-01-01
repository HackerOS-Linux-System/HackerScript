# Roadmap HackerScript - otwarte punkty

Jedna, aktualna lista tego, co jeszcze nie jest zrobione albo nie jest zweryfikowane. To NIE jest
dziennik zmian. Numer wydania w `Bit.hk` pozostaje **0.6**; funkcje tej rundy są w komentarzach
źródeł oznaczone „0.7”.

Oznaczenia: **[brak]** nie zaimplementowane · **[niezweryfikowane]** zaimplementowane, ale nie
sprawdzone realnym uruchomieniem · **[częściowe]** działa w ograniczonym zakresie.

## Jak weryfikować

Kompilator buduje się ze źródeł łańcuchem stage0 (wydanie `hackerc` z GitHub Releases, najnowsze
dostępne to v0.6) → `hackerc` → `hackerc` (samohostowanie; wynik stage N i N+1 to identyczny Rust).

* `scripts/build.sh` buduje kompilator, `tests/run.sh` sprawdza wszystkie źródła, diagnostyki
  (`tests/errors/`), programy z `tests/lang/` i `docs/examples/` oraz `hackerc fmt`.
* Wektory testowe z RFC: HKDF (5869), scrypt (7914), Ed25519 (8032).

## Zrobione i zweryfikowane w tej rundzie (skrót)

Samohostowanie (naprawa 3 brakujących adnotacji typów w źródłach), krotki + destrukturyzacja,
interpolacja `f"..."`, jawne argumenty typu `f<T>(..)`, ograniczenia generyków, `trait` +
`impl Trait for`, domknięcia i typ `Fn`, `defer`, `Drop`, konstruktor `hks_new` (koniec konfliktu z
`new`), aliasy nazw bibliotek crate'ów (`md-5`→`md5`), `$ ... $ allow_unsandboxed`, sandbox:
PID/IPC/UTS, osobny `/proc`, RO dla wszystkich montowań, seccomp także dla `bwrap`, `HKS_SANDBOX_SKIP`,
`hackerc website --ssr`, `std:cybersecurity::kdf` (HKDF, scrypt, Argon2id), `::sign` (Ed25519),
`std:process` (`run_capture_timeout`, `run_capture_bytes`, `proc_spawn_group`, `proc_kill_group`),
`std:term` (`term_parse_key`, `term_read_key` - sprawdzone przez pseudo-terminal), `std:http`
(strumieniowanie `http_stream_*`), LSP `rename`/`references` w workspace.

## Pozycje wyrażeń, typy w `match`, LSP, testy

* Pozycje wyrażeń są w tabeli `Program.exprs` (obok AST); diagnostyki semantyczne podają dokładną kolumnę. Wnętrza `{..}` w `f"..."` nie mają pozycji.
* Zmienne z gałęzi `match` dostają typ (`Option`, `Result`, własne `enum` bez pól generycznych).
* LSP: `hover`/`definition`/`references`/`rename` zmiennych lokalnych korzystają z AST. `references`/`rename` symboli globalnych i pól też korzystają z AST (także w `f"..."`); `rename` pola lub metody o niejednoznacznej nazwie (kilka deklaracji, np. `trait` + `impl`) jest odmawiany. Pliki z błędem parsowania są przeszukiwane tekstowo.
* `tests/run.sh` uruchamia testy Rust, JavaScript, Kotlin i LSP.
* `scripts/build.sh` buduje łańcuch od starszego `hackerc` 0.7 (`HACKERC_STAGE0`) do punktu stałego. [brak] opublikowana binarka stage0.

## Narzędzia i wydajność

* `hackerc run` (cache), `hackerc test --js --filter`, podpowiedzi „czy chodziło o…” z szybką poprawką w LSP.
* `editors/vscode/` (rozszerzenie), `scripts/build_playground.sh` (kompilator w WASM).
* Transpilacja: usunięte pętle o koszcie kwadratowym, mniej kopii, `mimalloc` (wymaga kompilatora C); ok. 17 tys. linii w ok. 1,2 s (było ok. 20 s).
* `cargo build --profile fast` dla szybkiej przebudowy. [brak] przyrostowa transpilacja i równoległe parsowanie.

## Stdlib i warstwa typów

* `tests/stdlib/run.sh` sprawdza ten sam program na Rust, JavaScript i Kotlinie (C# i Swift poza testem; bez HTTP i `ui_*`).
* `rename` pól i metod o tej samej nazwie rozróżnia je po typie odbiorcy, gdy to zmienna lub `self`.
* `type_table` (typeinfer.hcs) daje typ wyrażeniom z pozycją; `hackerc types <plik>` pokazuje pokrycie (na źródłach kompilatora 44-82%). Korzysta z niej hover pól.
* [brak] `semcheck`, `typecheck` i codegen nadal mają własne otoczenia typów.
* Codegen Rust: porównania `Str` z literałem i `&pole` bez kopii, `for` po referencjach, gdy czyta tylko pola liczbowe i `.len()`. Transpilacja kompilatora ok. 1,9x szybsza.
* [brak] Wspólna reprezentacja pośrednia backendów.

## Parser i stdlib w JavaScript

* Argumenty wywołań mogą stać w kolejnych liniach.
* Limity: 200 poziomów zagnieżdżenia, 1000 operatorów tego samego rodzaju pod rząd.
* `hackerc js`: stdlib `path_*`, `str_*`, `math_*`, `env_*`, pliki, JSON i HTTP (Node). [brak] `ui_*`.

## Język i `hackerc`

* [częściowe] Backendy JS (tablice, `t.0`→`t[0]`, domknięcia jednowyrażeniowe) i Kotlin (`Pair`/`Triple`,
  jednowyrażeniowe lambdy) kompilują się, ale nie mają testów uruchomieniowych; domknięcia blokowe i
  `trait`/`Drop`/`defer` w JS/Kotlin nie są obsługiwane.
* [częściowe] Pole typu `Fn` w strukturze to wskaźnik na funkcję: bez domknięć z przechwytywaniem;
  `List<Fn(..)>`, `Option<Fn(..)>` i warianty `enum` z `Fn` nadal nie działają.
* [częściowe] `Drop`: od 0.7 destruktor wykonuje się raz (kopie z `.clone()` są nieme); wartość zwrócona z funkcji i zwolniona w jej zasięgu nadal może zostać zniszczona wcześniej niż u użytkownika oczekiwanego właściciela. Tylko `struct` bez parametrów typu.
* [częściowe] Pozycje (linia/kolumna) mają w AST tylko instrukcje; diagnostyki wyrażeń szukają miejsca
  w tekście instrukcji. Błędy `rustc` wskazują `.rs`; `hackerc rsmap <log> [katalog]` i `hackerc test` dopisują `.hcs:linia` początku elementu najwyższego poziomu (nie dokładnej linii).
* [częściowe] `codegen.hcs` ~2000 linii (+ `codegen_stmt`, `codegen_types`, `codegen_analysis`), `project.hcs` ~1900 linii
  (`build_project` to nadal ~620 linii w jednej funkcji). Wymaga stage0 z poprawką propagacji `&mut self` między plikami (0.7).
* [brak] Warunkowa kompilacja `use <os:...>` na poziomie pliku (jest na poziomie projektu).
* [niezweryfikowane] Czas samohostowania po dodaniu cache (wcześniej ~20 s → ~133 s); nie mierzono w tej rundzie.
* [częściowe] Wnioskowanie typów zmiennych z `match` działa tylko, gdy znany jest typ dopasowywanej wartości (np. `Ok(h)` z funkcji o typie `Result`).
  `let hs: Str = h.clone()`); to samo ograniczenie dotyka `hackerc`.

## Backendy i FFI

* [niezweryfikowane] Android (`docs/ANDROID.md`): zbudowanie prawdziwego APK przez AGP i kompilatorem Compose.
  Sprawdzono tłumaczenie + `kotlinc` z zaślepkami API.
* [brak] Android: `hackerc fmt`, hover/definition w LSP dla dialektu, pozycje błędów wewnątrz `${...}`,
  typy z JAR/AAR (sprawdza je dopiero `kotlinc`), anonimowe `fun`, `where`, lambdy w adnotacjach.

* [częściowe] Kotlin: od 0.7 `enum` i `impl` (zweryfikowane `kotlinc`); brak: `trait`, funkcji asocjowanych, `?`/`Result`, `native`.
* [częściowe] JavaScript: `native` tylko jako instrukcja, `Int` = liczba zmiennoprzecinkowa.
* [niezweryfikowane] Go: moduły zewnętrzne nigdy nie uruchomione; bloki bez parametrów i wyników.
* [brak] `fast direct`: statyczne linkowanie CPythona/PyPy; nieprzetestowane `pypy`, `cupy`, `vaex`;
  `direct` jako instrukcja nie zwraca wartości.
* [brak] Java/JVM: możliwa druga instancja JVM przy `native {java}` w wielu plikach.
* [częściowe] Tryb `website`: **są** trasy zagnieżdżone (`route_layout`), tryb `history` i sygnały, a od
  0.7 prerendering `--ssr`. Brak: pełnej hydratacji (klient renderuje od nowa), kluczy w `bind_list`,
  prerenderingu tras z parametrami, testów w prawdziwej przeglądarce.
* [niezweryfikowane] Playground wasm32 w przeglądarce.
* [brak] Wiele wersji: cross-file typecheck; `--version-map` nie jest przekazywany przy bibliotekach workspace.

## Sandbox `$ ... $`

* [częściowe] Dziś: PID/IPC/UTS, osobny `/proc`, RO dla montowań, seccomp (denylista) na każdej
  metodzie. Brak: allowlisty syscalli, Windows/macOS; `/dev` zostaje zapisywalny.
* [niezweryfikowane] Maszyna bez user namespaces na poziomie jądra (zasymulowana tylko przez
  `HKS_SANDBOX_SKIP`).

## LSP

* [częściowe] AST tylko w `documentSymbol` (hierarchia: metody, warianty, pola) i diagnostykach; hover/definition/rename/references nadal skanują tekst; brak wnioskowania typu odbiorcy z wyniku funkcji/pola.
* [częściowe] `rename`/`references`: od 0.7 w całym workspace dla symboli najwyższego poziomu
  (sprawdzone przez protokół LSP, nie w edytorze); w innych plikach dopasowanie jest tekstowe, a
  zmienne lokalne i metody nadal tylko w pliku.
* [częściowe] Formatowanie tylko dla kodu bez błędów składni; brak testów w prawdziwym edytorze.

## Biblioteka standardowa

* [brak] `std:term`: Windows (nowe funkcje klawiszy używają `poll(2)`, jak reszta modułu `libc`).
* [częściowe] `std:http`: jest strumieniowanie odpowiedzi (`http_stream_*`); brak strumieniowania
  *żądania* i własnych nagłówków w `http_stream_open`.
* [częściowe] `std:process`: grupy procesów i limit czasu tylko na Uniksie.
* [brak] `std:cybersecurity`: algorytmy poza podanymi (np. ECDSA, X25519, AEAD ze strumieniowaniem).
* [brak] `std:hk`: `bit` nadal edytuje `Bit.hk` własnym kodem (nie przez `std:hk`).

## Testy

* [częściowe] `tests/run.sh` (patrz wyżej). Brak: testów trybu website; testy JS/Kotlin/LSP obejmują tylko podstawy.
