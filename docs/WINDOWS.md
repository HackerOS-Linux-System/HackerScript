# Windows i C#: `use <os:windows>`, `use <lang:c#>`

C# pisany składnią HackerScript. `hackerc` tłumaczy `.hcs` na `.cs` (numery linii przez `#line`),
typy i API sprawdza `dotnet`.

```
projekt/
  cmd/main.hcs
  Bit.hk
  res/icon.ico      (opcjonalnie)
```

- `use <os:windows>` - program dla Windows (C#): `build` daje `.exe` (win-x64, self-contained).
- `use <lang:c#>` bez `os:windows` - zwykły program .NET dla bieżącego systemu.

```
[windows]
-> ui             => winforms     ;; console | winforms | wpf
-> installer      => true         ;; build/<nazwa>-<wersja>-setup.exe (NSIS)
-> framework      => net8.0
-> runtime        => win-x64
-> self-contained => true

[nuget-dependencies]
-> Newtonsoft.Json => 13.0.3
```

Polecenia: `hackerc build <projekt> [--release]`, `hackerc csharp <plik|katalog> [-o wyj]`,
`hackerc check <plik>`. Wymagane: .NET SDK 8 (`HACKERC_DOTNET`), do instalatora `makensis` (`HACKERC_MAKENSIS`).

## Składnia

| HackerScript | C# |
|---|---|
| `[ ]` jako blok | `{ }` |
| `[` przyklejone / po `=`, `(`, `,` | indeks / kolekcja |
| `and` `or` `not` | `&&` `\|\|` `!` |
| `let x = 1`, `let x: Int = 1`, `const N: Int = 1` | `var x`, `int x`, `const int N` |
| `fun f(a: Int) -> Str` | `string f(int a)` |
| `async fun f() -> Int` | `async Task<int> f()` |
| `init(...)`, `prop Name: Str` | konstruktor, `{ get; set; }` |
| `for x in xs`, `elif`, `end x` | `foreach`, `else if`, `return x` |
| `match x [ A -> ... _ -> ... ]` | `switch` |
| `@STAThread` | `[STAThread]` |
| `log(a)`, `elog(a)` | `Console.WriteLine`, `Console.Error.WriteLine` |
| `Str Int Bool Float` | `string int bool double` |

Ograniczenia: `{ }` tylko w inicjalizatorach obiektów; koniec linii kończy instrukcję
(kontynuacja: operator lub `,` na końcu linii albo `.` na początku następnej).
