# Składnia HackerScript

Ten plik jest źródłem prawdy o składni HackerScript (`.hcs`), pisanym
ręcznie na podstawie faktycznej implementacji w `hackerc/cmd/lexer.hcs`
i `hackerc/cmd/parser.hcs` — w razie rozbieżności wygrywa kod
parsera, a ten dokument traktuj jako mapę, nie specyfikację formalną
(gramatyka `hackerc` nie jest dziś opisana w BNF/EBNF — patrz
`docs/ROADMAP.md`).

Wcześniej ten plik był referencjonowany z dziesiątek komentarzy `!!!`
w całym kodzie (`lexer.hcs`, `libs/core/lib/mod.hcs`, i inne), ale
fizycznie nie istniał — to jest jego pierwsza wersja.

## Komentarze

| Składnia          | Znaczenie                                                            |
|--------------------|-----------------------------------------------------------------------|
| `!! tekst`         | Zwykły komentarz liniowy.                                             |
| `!!! tekst`        | Komentarz dokumentacyjny (`DocComment`) — jako samodzielna instrukcja staje się `ExprStmt(StringLit(..., true))`, parytet z docstringiem. |
| `!> ... <!`        | Komentarz blokowy (wieloliniowy), usuwany przed tokenizacją — nowe linie w środku są zachowywane (żeby numery linii się nie przesuwały). |

## Literały i typy podstawowe

```
123          !! Number (Int/Float - bez rozróżnienia na etapie lexera)
"tekst"      !! Str, wspiera \n \t \r \\ \" \' \0 \e (ESC/0x1B)
true / false !! Bool
null         !! NullLit
[1, 2, 3]    !! ListLit -> List<T>
```

Typy wbudowane najczęściej spotykane w adnotacjach: `Int`, `Float`,
`Str`, `Bool`, `List<T>`, `Dict<K, V>`, `Option<T>`, `Result<T, E>`.

## Zmienne

```
let x = 5
let y: Int = 10
const PI: Float = 3.14159
```

`const` na najwyższym poziomie generuje stałą Rust (wartość MUSI być
literałem — patrz `codegen.hcs::gen_const`).

## Funkcje

```
fun add(a: Int, b: Int) -> Int [
    end a + b
]

pub fun greet(name: Str) [
    log("Hej,", name)
]
```

`end wyrażenie` to instrukcja powrotu (odpowiednik `return`; `return`
też jest słowem kluczowym i działa tak samo — `end` jest formą
preferowaną w tym repozytorium). `pub` przed `fun`/wewnątrz `impl`
oznacza `pub fn` w wygenerowanym Ruście.

## Sterowanie przepływem

```
if cond [
    ...
] elif other_cond [
    ...
] else [
    ...
]

while cond [
    ...
]

for item in iterable [
    ...
]

break
continue
```

## `struct` / `enum` / `match` / `impl`

```
struct Point [
    x: Int,
    y: Int
]

enum Shape [
    Circle(Float),
    Rectangle(Float, Float),
    Empty
]

fun area(s: Shape) -> Float [
    match s [
        Circle(r) -> [
            end 3.14159 * r * r
        ]
        Rectangle(w, h) -> [
            end w * h
        ]
        _ -> [
            end 0.0
        ]
    ]
]

impl Point [
    fun length(self) -> Float [
        end (self.x * self.x + self.y * self.y)
    ]
]
```

## Dyrektywy `use <klucz:wartość>` i features crate'ów

Dyrektywy na poziomie pliku wejściowego wybierają cel kompilacji. Rozpoznawane
klucze: `lang`, `mode`, `os`, `crosscompile`, `arc`.

| Dyrektywa | Znaczenie |
|---|---|
| `use <lang:javascript>` (alias `js`) | `hackerc build` generuje JavaScript (Node.js) zamiast crate'a Rust — patrz `docs/JAVASCRIPT.md` |
| `use <mode:website>` | `hackerc build` generuje stronę (`index.html` + `app.js`) — patrz `docs/WEBSITE.md` |
| `style { ... }` (nie `use`, osobna konstrukcja) | surowy CSS dla `mode:website`, wstawiany do `index.html` — patrz sekcja „Style” w `docs/WEBSITE.md` |
| `use <lang:kotlin>` | backend Kotlina (`hackerc kotlin`, eksperymentalny); z `use <os:android>` - dialekt Android, `docs/ANDROID.md` |
| `use <os:linux\|windows\|macos\|ios\|android>` | system docelowy (0.6): guard `compile_error!`, wskazówka `target` dla `bit`, `target_os()` — patrz `docs/OS.md` |
| `use <crosscompile>`, `use <arc:architektura>` | zapisywane w pliku pomocniczym dla `bit` |

`get <crates:nazwa::wersja>` dodaje zależność Cargo. Od wersji 0.6 część po
pierwszym `+` to **features** Cargo (rozdzielone `+`):

```
get <crates:cranelift-codegen::0.116+all-arch>
```
daje w `Cargo.toml`: `cranelift-codegen = { version = "0.116", features = ["all-arch"] }`.

## System modułów

```
include <sciezka/bez/rozszerzenia>          !! `mod`/glob-import z pliku siostrzanego

get <std:io>                                !! biblioteka standardowa
get <std:string> import <str_join::str_trim> !! import wybranych nazw
get <core:memory::arena>                    !! `core`, z podmodułem po `::`
get <crates:serde::1.0>                     !! prawdziwa zależność Cargo
get <pypi:rich>                             !! dostępne tylko w direct[ ... ]
get <npm:left-pad> / get <jsr:@std/path>    !! JS/TS (w budowie, patrz ROADMAP)
get <bit:nazwa>                             !! biblioteka zainstalowana przez bit (lib/mod.hcs)
get <bit:nazwa::plik>                       !! ...jej podmodul lib/plik.hcs
get <work:parser>                           !! czlonek workspace "parser" (0.4, cale lib/mod.hcs)
get <work:parser::ast>                      !! ...jego podmodul lib/ast.hcs
```

Zrodła obsługiwane dziś przez `get <źródło:nazwa[::wersja]>`: `std`,
`core`, `selfhost` (tylko `include`, blokowane w `get`), `bit`,
`work`, `hlib`, `crates`, `pypi`, `npm`, `jsr`
— oraz, od **0.3**, `extern`, `c`, `cpp` (patrz sekcja FFI niżej).

### `get <work:członek[::plik]>` — import z workspace (nowość 0.4)

Odpowiednik Rustowego `use nazwa_membera::modul::*;` dla dowolnego
członka `[workspace] -> members` z `Bit.hk` — nie tylko `core`/`std`
(które mają własne, krótsze aliasy `get <core:...>`/`get <std:...>`,
działające identycznie i nadal zalecane dla nich dwóch).

```
!! w dowolnym pliku .hcs, gdziekolwiek w workspace:
get <work:parser>                    !! => <workspace_root>/parser/lib/mod.hcs
get <work:parser::ast>               !! => <workspace_root>/parser/lib/ast.hcs
get <work:parser> import <parse_ast> !! import wybranych nazw, jak przy std/core
```

**Kiedy członek jest importowalny w ten sposób.** Każdy członek
workspace ma jeden z dwóch kształtów (albo oba naraz), rozpoznawany
wyłącznie po zawartości jego własnego katalogu — **bez** żadnego pola
w `Bit.hk` (sekcja `[build]` z takim polem została usunięta w 0.4,
patrz niżej):

| Kształt        | Wymagany plik      | Budowany przez     | Importowalny przez        |
|-----------------|---------------------|---------------------|-----------------------------|
| "binarka"       | `cmd/main.hcs` (`fun main()`) | `bit build`       | nie (uruchamiany, nie importowany) |
| "biblioteka"    | `lib/mod.hcs`       | nie (nie ma `cmd/`) | `get <work:nazwa[::plik]>` |

`hackerc`/`bit` same są dziś "binarkami" (mają tylko `cmd/main.hcs`),
`libs/core`/`libs/std` są "bibliotekami" (mają tylko `lib/mod.hcs`).
Nic nie stoi na przeszkodzie, żeby przyszły członek miał **oba**
naraz — byłby wtedy jednocześnie samodzielnym narzędziem i biblioteką
dla reszty workspace.

Rozwiązywanie ścieżki (`hackerc/cmd/project.hcs::find_workspace_root`)
idzie w górę drzewa katalogów od pliku, w którym jest napisany `get
<work:...>`, szukając najbliższego przodka mającego
`<nazwa_membera>/lib` jako katalog — działa więc identycznie
niezależnie od tego, z którego miejsca w workspace go użyjesz.

### `include <work:członek[::plik]>` — statyczne linkowanie bez kopiowania (nowość 0.4)

Drugi kształt zwykłego `include <ścieżka>` (który wciąż działa bez
zmian, względem katalogu bieżącego pliku). Ten łączy dwie rzeczy:
semantykę `include` (plik jest scalany **bez prefiksu**, jak Rustowe
`mod` — w przeciwieństwie do `get`, który tworzy nazwany, osobny
podmoduł) z rozwiązywaniem ścieżki `get <work:...>` (względem korzenia
workspace, nie bieżącego katalogu).

```
!! playground/cmd/main.hcs:
include <work:hackerc::ast_nodes>   !! => hackerc/cmd/ast_nodes.hcs, scalony bez prefiksu
include <work:hackerc::lexer>
include <work:hackerc::parser>
include <work:hackerc::typecheck>
include <work:hackerc::diagnostics>

!! wszystkie funkcje z tych plikow (parse, check_program, ...) sa juz
!! dostepne bez prefiksu, dokladnie tak jak przy zwyklym
!! `include <lexer>` w obrebie tego samego katalogu:
fun check_source(src: Str) -> Str [
    let toks = tokenize(src)
    ...
]
```

**Po co to istnieje, skoro jest już `get <work:...>`.** Oba w
generowanym Rust kończą się identycznie: `use crate::<flat>::*;`
(`gen_include`/`gen_get_import` w `codegen.hcs`) — jedyna różnica to
brak `import <wybrane_nazwy>` przy `include` (zawsze pełny glob) i
inny prefiks generowanej nazwy modułu (`_hks_inc_` zamiast `_hks_`, by
nigdy nie kolidować z `get`). To jest właśnie **prawdziwe statyczne
linkowanie**: kod `hackerc`a (parser, typecheck, diagnostyki...) trafia
skompilowany **wprost do crate'a** `playground` (patrz sekcja
"`@wasm_export`" niżej) — zero kopiowania plików, zero duplikowania
źródła między `hackerc/cmd/` a `playground/cmd/` — dokładnie jak
wtedy, gdy `mod` w Rust wskazuje na plik spoza własnego katalogu
(`#[path = "..."]`), tylko bez potrzeby takiej adnotacji.

Rozwiązywanie ścieżki: `hackerc/cmd/project.hcs::resolve_include_path`
rozpoznaje prefiks `"work:"`, po czym używa dokładnie tej samej pary
funkcji co `get <work:...>` (`find_workspace_root` +
`work_module_file_path`) — szuka w górę drzewa katalogów, zaczynając
od pliku z `include`, aż znajdzie `<przodek>/<członek>/lib`.

### `@wasm_export` i `bit build --wasm` (nowość 0.4)

Marker tekstowy (na wzór istniejącego `@hot_reload`) przed
`fun nazwa(...) [ ... ]` na najwyższym poziomie pliku — oznacza
funkcję do wyeksportowania z crate'a do JavaScript przez
[`wasm-bindgen`](https://rustwasm.github.io/wasm-bindgen/):

```
@wasm_export
fun check_source(source: Str) -> Str [
    ...
]
```

Skutek w wygenerowanym Ruście: `#[wasm_bindgen]` tuż przed `pub fn`
(`codegen.hcs::gen_fun`) + `use wasm_bindgen::prelude::*;` w nagłówku
crate'a. Jak przy `@hot_reload`, ekstrakcja dzieje się na surowym
tekście PRZED tokenizacją (`transpiler.hcs::
extract_wasm_export_markers`) — AST (`FunDecl`) pozostaje całkowicie
nieświadome markera. **Ograniczenie** (to samo, co realny
`wasm-bindgen` ma zawsze — nie dodatkowe od nas): funkcje generyczne
nie są wspierane — kompilują się normalnie, ale bez atrybutu, z
ostrzeżeniem jako komentarz w wygenerowanym Ruście.

Gdy co najmniej jedna funkcja w projekcie jest oznaczona
`@wasm_export`, `hackerc build`/`bit build` generuje `Cargo.toml` w
kształcie `[lib]` (`crate-type = ["cdylib", "rlib"]`, `path =
"src/lib.rs"`) zamiast zwykłego `[[bin]]` (`src/main.rs`) —
automatycznie, bez żadnej flagi (patrz `project.hcs::cargo_toml_text`).

`bit build --wasm` (`TargetWasm` w `bit`) kompiluje
ten crate na `wasm32-unknown-unknown` (`cargo build --target
wasm32-unknown-unknown --release`), po czym — jeśli `wasm-bindgen`
(CLI, **osobny** program od crate'a/cargo, instalowany przez `cargo
install wasm-bindgen-cli`) jest zainstalowany — uruchamia go, żeby
wygenerować glue `.js`/`.d.ts` + finalny, przetworzony `..._bg.wasm`
gotowy pod `import` w przeglądarce. Wersja CLI **musi** zgadzać się z
wersją `wasm-bindgen` w `Cargo.toml` (`"0.2"`) — niedopasowanie kończy
się twardym błędem CLI, to ograniczenie całego ekosystemu
`wasm-bindgen`, nie coś specyficznego dla `bit`. Brak CLI nie jest
błędem krytycznym: surowy `.wasm` (bez glue) i tak trafia do
`cache/build/`, z ostrzeżeniem jak go dokończyć ręcznie.

Zobacz `playground/` (`playground/cmd/main.hcs`) -
działający przykład: `check_source` oznaczone `@wasm_export`, budowane
z `bit build --wasm` uruchomionym w `playground/`.



Do 0.3 `Bit.hk` mógł mieć sekcję `[build] -> entry => <ścieżka>`,
nadpisującą, który plik jest punktem wejścia. Od **0.4** ta sekcja
została **całkowicie usunięta** — plik wejściowy dowolnego budowalnego
członka/projektu to zawsze, bez wyjątku, `cmd/main.hcs` (dokładny
odpowiednik tego, jak Cargo samo znajduje `src/main.rs`, bez żadnego
pola w `Cargo.toml`). Jeśli w starym `Bit.hk` sekcja `[build]` nadal
występuje, jest po prostu ignorowana (nieznane sekcje nie są błędem).

`using <wersja>` na początku pliku (albo `[package] using` w
`Bit.hk`) deklaruje wymaganą wersję kompilatora `hackerc`.

## `direct[ ... ]` — surowy Python

```
direct [
    print("Wykonywane przez PyO3, wewnątrz binarki Rust.")
]
```

Interpretowany w runtime (nie kompilowany) przez wbudowany interpreter
Pythona (PyO3, `auto-initialize`). Tylko tu dostępne są `get <pypi:...>`.

## `native {Silnik} [ ... ]` — inne języki

```
native {JavaScript} [
    console.log("Wykonywane przez QuickJS (rquickjs), w runtime.")
]

native {C++} [
    // Kompilowane BUILD-TIME (crate `cc`), nie interpretowane -
    // patrz sekcja FFI niżej.
]
```

Wariant `native {JavaScript} <ścieżka/do/pliku.js>` importuje cały
plik; `native {JavaScript} <ścieżka.js> [ ... ]` importuje plik I
dokleja kod inline PO nim.

## `manual[ ... ]`

```
manual [
    ...
]
```

Blok emitowany jako `unsafe { ... }` w wygenerowanym Ruście.

## `gc:use::tryb`

```
gc:use::arena
```

Pragma sterująca strategią alokacji dla bieżącego zakresu — patrz
`libs/core/lib/memory/`.

## `$ polecenie $` — Zero-Cost Sandbox

```
$ ls -la $
```

Generuje `std::process::Command` z izolacją sieci/mount-namespace
(`unshare`) w procesie potomnym — patrz komentarz w `codegen.hcs` przy
`gen_sandbox`.

## `@hot_reload`

Znacznik nad `fun`, który wydziela ciało funkcji do osobnego,
dynamicznie przeładowywanego crate'a (`libloading`) — użyteczne przy
szybkiej iteracji bez pełnej rekompilacji binarki głównej.

---

## FFI: `extern` / `region` / `c` / `cpp` (0.3)

> **Zmiana względem `< 0.3`:** stara, jedno-funkcyjna składnia
> `extern "biblioteka" fun nazwa(params) -> Typ` **została usunięta**.
> `extern` przestał być słowem kluczowym języka. Poniższa składnia ją
> zastępuje.

### `get <extern:ścieżka> use <static|dynamic>`

Deklaruje bibliotekę natywną (plik `.a`/`.so`/`.lib` itp.) do
podlinkowania, oraz tryb linkowania:

```
get <extern:libs/native/libmymath.a> use <static>
get <extern:libmysystemlib> use <dynamic>
```

* `use <static>` → linkowanie statyczne (`kind = "static"` w
  `#[link(...)]`, `cargo:rustc-link-lib=static=...` w `build.rs`).
* `use <dynamic>` (albo pominięte `use <...>`) → linkowanie
  dynamiczne (domyślne zachowanie linkera, `dylib`).

Sama deklaracja `get <extern:...>` **niczego nie linkuje** — mówi
kompilatorowi "następny `region [ ... ]` w tym pliku należy do tej
biblioteki, w tym trybie". Samo linkowanie (znalezienie/skopiowanie
pliku, dopisanie `cargo:rustc-link-*` do `build.rs`) robi `bit
build` (patrz `bit`).

### `region [ ... ]`

Zaraz po `get <extern:...> use <...>`, blok `region` zawiera dowolnie
wiele **samych sygnatur** (bez ciała) funkcji z tej biblioteki:

```
get <extern:libs/native/libmymath.a> use <static>
region [
    fun add(a: Int, b: Int) -> Int
    fun mul(a: Int, b: Int) -> Int
    fun greet(name: Str)
]

fun main() [
    log("2 + 3 =", add(2, 3))
]
```

Po sparsowaniu `region` funkcje zadeklarowane w środku są wołane
**normalnie**, jak każda inna funkcja HackerScript — `region` tylko
je deklaruje, nie trzeba nic dodatkowo importować przy wywołaniu.
Wygenerowany Rust to jeden zbiorczy blok:

```rust
#[link(name = "mymath", kind = "static")]
extern "C" {
    pub fn add(a: i64, b: i64) -> i64;
    pub fn mul(a: i64, b: i64) -> i64;
    pub fn greet(name: &str);
}
```

`region` bez poprzedzającego `get <extern:...>` w tym samym pliku
kompiluje się (best-effort, zgodnie z resztą tego bootstrapu — patrz
"Ograniczenia" w `docs/ROADMAP.md`), ale z zaślepioną nazwą biblioteki
i ostrzeżeniem w wygenerowanym kodzie.

### `get <c:nazwa>` / `get <cpp:nazwa>`

Deklaruje zależność od biblioteki C/C++ linkowanej po nazwie (dziś:
jako systemowa biblioteka dynamiczna, wyszukiwana domyślnymi ścieżkami
linkera — patrz "Ograniczenia" niżej):

```
get <c:zlib>
get <cpp:fmt>
```

Sygnatury funkcji z takiej biblioteki wciąż deklarujesz osobno przez
`get <extern:nazwa> use <...>` + `region [ ... ]` (zwykle
`use <static>` lub `use <dynamic>`, zależnie jak biblioteka jest
dostarczona w Twoim środowisku).

### `native {C++} [ ... ]`

W odróżnieniu od `native {JavaScript}` (interpretowane w runtime przez
QuickJS), `native {C++}` jest **kompilowane build-time**: kod C++ w
środku jest zawijany jako ciało `extern "C" void
__hks_native_cpp_block_N()`, kompilowany przez `bit build` (crate
`cc`, `.cpp(true)`) i linkowany statycznie do binarki:

```
fun main() [
    native {C++} [
        #include <cstdio>
        std::printf("Cześć z C++, skompilowane build-time.\n");
    ]
]
```

Wymaga kompilatora C++ (g++/clang++) w środowisku, w którym uruchamiasz
`bit build` — dokładnie tak, jak `native {JavaScript}` wymaga
kompilatora C (bo `rquickjs-sys` kompiluje C QuickJS przez `cc`).

### Ograniczenia (uczciwie, jak reszta tego bootstrapu)

* `get <c:...>`/`get <cpp:...>` (BEZ `use <...>`) wciąż linkują
  wyłącznie **systemową** bibliotekę po nazwie. Kompilowanie WŁASNEGO
  źródła `.c`/`.cpp` z projektu jest od tej rundy możliwe — ale przez
  osobny mechanizm: sekcja `[native_sources]` w `Bit.hk`,
  nie przez `get <c:...>`/`get <cpp:...>`.
* ~~Sygnatury zadeklarowane w `region [ ... ]` nie są dziś wpuszczane
  do `typecheck.hcs`/`typeinfer.hcs`~~ **Naprawione**: od tej rundy
  `collect_signatures` (`hackerc/cmd/typeinfer.hcs`) wpisuje każdą
  `ExternSig` z `region [ ... ]` do tej samej tabeli `functions`, co
  zwykłe `fun` — literówka w nazwie/liczbie argumentów wywołania
  funkcji z `region` daje teraz błąd `hackerc` (arity check w
  `check_call`), zamiast dopiero błędu `rustc` na wygenerowanym
  kodzie.
* `region` nie sprawdza w żaden sposób, że poprzedzający go `get
  <extern:...>` rzeczywiście istnieje w tym samym pliku (best-effort
  parser, patrz wyżej).


## Rozszerzenia 0.7

### Krotki

```
fun pair(a: Int, b: Str) -> (Int, Str) [
    end (a, b)
]

let (n, s) = pair(7, "siedem")   !! destrukturyzacja
let t = pair(1, "a")
log(t.0, t.1)                    !! dostep po indeksie; t.0.1 dla krotek zagniezdzonych
```

Typ krotki `(A, B, ...)` jest w AST listą „cons” (`Tuple<A, Tuple<B, TupleEnd>>`),
w Rust daje zwykłą krotkę. `_` w `let (a, _) = ...` pomija element. JavaScript: tablica
(`t.0` → `t[0]`); Kotlin: `Pair`/`Triple` (2 i 3 elementy).

### Interpolacja napisów

```
log(f"n={n}, suma={n + 1}, klamry: {{ok}}")
```

Tylko napisy z prefiksem `f` (zwykłe napisy z `{}` zostają bez zmian). Wyrażenie w `{...}`
jest rzutowane przez `as Str`. `{{`/`}}` to literalne klamry. W wyrażeniu nie można użyć
cudzysłowu.

### Jawne argumenty typu i ograniczenia generyków

```
let y = first<Int>([10, 20, 30])
fun show<T: Shape>(x: T) -> Str [ end x.describe() ]      !! ograniczenia: <T: A + B>
```

`nazwa<Typ>(...)` jest rozpoznawane tylko gdy `<` stoi bez spacji po identyfikatorze, a po
`>` następuje `(` — inaczej to porównanie.

### `trait` i `impl Trait for Typ`

```
trait Shape [
    fun area(self) -> Int                  !! wymagana (bez ciala)
    fun describe(self) -> Str [            !! domyslna
        end "pole=" + (self.area() as Str)
    ]
]

impl Shape for Rect [
    fun area(self) -> Int [ end self.w * self.h ]
]
```

Metody traitów biorą `&self`; o `&mut self` patrz „`mut self` w traitach” niżej.

### Domknięcia i typ `Fn`

```
let dbl = fn(x: Int) -> Int = x * 2                       !! krotka forma
let acc = fn(a: Int, b: Int) -> Int [ end (a + b) * 10 ]  !! blok
fun apply(f: Fn(Int) -> Int, v: Int) -> Int [ end f(v) ]
fun make_adder(n: Int) -> Fn(Int) -> Int [ end fn(x: Int) -> Int = x + n ]
```

`Fn(A, B) -> R` to w Rust `impl Fn(A, B) -> R`: działa w parametrach, wynikach i zmiennych,
a w polach struktur jako wskaźnik na funkcję (niżej). Domknięcie zwracane z funkcji jest generowane z `move`.
Typuj parametry (`x: Int`) — bez nich `rustc` może nie wywnioskować typu.

### `defer` i `Drop`

```
defer [ log("sprzatanie") ]          !! wykonywane przy wyjsciu z bloku, w kolejnosci LIFO

impl Drop for Guard [
    fun drop(self) [ log("drop", self.name) ]
]
```

Uwaga: kompilator często klonuje wartości, a `Drop` wykonuje się dla **każdej** kopii
struktury. Zmienna będąca tylko strażnikiem RAII wywołuje `W0001` — nazwij ją z `_`.
`defer` przechwytuje zmienne przez referencję, więc nie zmieniaj ich po zadeklarowaniu
`defer`, który z nich korzysta.

### Konstruktor `new`

Automatyczny konstruktor struktury nazywa się teraz `hks_new`, więc `fun new(...)` w
`impl` nie powoduje konfliktu (`E0592`). Kod w blokach `native {Rust}`, który wołał
`Typ::new(...)` dla struktur HackerScript, trzeba zmienić na `Typ::hks_new(...)`.

### Crate'y, których biblioteka nazywa się inaczej niż paczka

`get <crates:md-5::0.10>` generuje `use md5::*` (tabela: `md-5`→`md5`, `sha-1`→`sha1`,
`rust-crypto`→`crypto`, `pbkdf2-hmac`→`pbkdf2`). Przy crate'ach, których glob psuje
nazwy z preludium (np. `argon2` ma własny `Result`), użyj `get <crates:argon2::0.5> import <Argon2>`.


## Dodatki 0.6/0.7 (ta runda)

### `@test` i `get <std:test>`

```
get <std:test>

@test
fun dodawanie() [
    assert_eq(1 + 1, 2)
]
```

`@test` stoi tuz przed `fun nazwa()` (bez parametrow); kompilator emituje `#[test]`. `hackerc test plik.hcs [-o katalog]
[-- argumenty cargo]` buduje crate i uruchamia `cargo test`. Asercje: `assert_true/false(cond, msg)`, `assert_eq/ne(a, b)`,
`assert_approx(a, b, eps)`, `assert_contains(hay, needle)`, `assert_ok/err(result)`, `assert_some/none(option)`, `fail(msg)`.

### `mut self` w traitach

```
trait Counter [
    fun inc(mut self)          !! to samo co &mut self
    fun value(self) -> Int
]
impl Counter for C [ ... ]
```

Mozna tez nie deklarowac `mut`: jesli ktorakolwiek implementacja (albo domyslne cialo) zmienia
`self`, trait i wszystkie `impl` dostaja `&mut self`. Gdy trait i `impl` leza w roznych plikach,
zadeklaruj `mut self` w traicie.

### `Fn` w polach struktur

`struct Op [ apply: Fn(Int) -> Int ]` - pole jest wskaznikiem na funkcje (`fn(i64) -> i64`).
Mozna w nim trzymac nazwana funkcje albo domkniecie, ktore niczego nie przechwytuje; domkniecie
z przechwytywaniem i parametr typu `Fn` odrzuci `rustc`. Nazwane funkcje o argumentach przekazywanych
przez referencje (np. `Str`) tez nie pasuja - uzyj wtedy domkniecia. Struktura z takim polem nie ma `Default`.

### Format w interpolacji

`f"{x:>6}"`, `f"{pi:.2}"`, `f"{x:#b}"`, `f"{name:*>8}"`, `f"{x:?}"` - specyfikacja po `:` to skladnia `format!` Rusta.
W `{...}` mozna uzywac cudzyslowu: `f"<{id("a")}>"`. `{{`/`}}` to literalne nawiasy.
Backendy JavaScript i Kotlin formatu po `:` nie obsluguja i zglaszaja blad.

### Escape'y znakow

`\u{105}` (1-6 cyfr szesnastkowych) i `\x41` (do `\x7F`) w zwyklych napisach i f-stringach.

### Biblioteki 0.7 (nowe moduly std)

`std:test`,
`std:cybersecurity::random|kdf|sign|cipher` (HKDF, scrypt, Argon2id, Ed25519, ECDSA P-256, X25519, ChaCha20-Poly1305, AES-256-GCM).
