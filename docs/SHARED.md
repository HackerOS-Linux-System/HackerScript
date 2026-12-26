# Wspólny kod: `use <lang:shared>`

Modele i parsery pisane raz, tłumaczone na Kotlin, Swift i C#.

```
repo/
  shared/releases.hcs        use <lang:shared>
  hackerscript/              Bit.hk:  [shared]
  hackerscript-ios/                   -> path => ../shared
```

`hackerc build` dołącza katalog sam. Android: pakiet `<application-id>.shared`
(`[shared] -> package`), w aplikacji `import com.example.shared.parseReleases`.
Ręcznie: `hackerc shared <katalog> --target kotlin|swift|csharp -o <wyj>`.

## Podzbiór

- Deklaracje: `struct` (pola tylko do odczytu), `enum`, `fun` najwyższego poziomu.
- Typy: `Str Int Bool Float List<T> T?` i własne struktury/enumy.
- `let const if elif else while for x in xs break continue end and or not ??`.
- Konstruktor z nazwami pól w kolejności deklaracji: `P(name: n, age: 1)`.
- Listy: `[]`, `[1, 2]`, `xs[i]`, `list_push(xs, x)` (tylko lista `let` z tej funkcji), `list_len`, `range(a, b)`.
- Napisy: `+`, `str_len str_trim str_contains str_starts_with str_ends_with str_replace
  str_split str_join str_index_of str_slice str_lower str_of int_of`. Bez interpolacji.
- Brak słowników, typów z danymi w wariantach i API platform.

Indeksy napisów to jednostki UTF-16 na każdej platformie.
Nazwy zastrzeżone w którymkolwiek z trzech języków (`out`, `object`, `val`...) są odrzucane.
