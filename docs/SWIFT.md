# Swift: `use <lang:swift>`, `use <os:ios>`, `use <os:macos>`

Swift pisany składnią HackerScript (`[ ]` zamiast `{ }`). Projekt: `cmd/*.hcs` + `Bit.hk`.

| Dyrektywy | Wynik `hackerc build <projekt> [--release]` | Narzędzia |
|---|---|---|
| `lang:swift` | program w `build/` | `swift` |
| `os:macos` + `lang:swift` | `build/<nazwa>-<wersja>.dmg` | `swift`, `codesign`, `hdiutil` (tylko macOS) |
| `os:ios` + `lang:swift` | `build/<nazwa>-<wersja>.ipa` | `xcodegen`, `xcodebuild`, `zip` (tylko macOS) |

```
[ios]
-> bundle-id         => com.example.app
-> build-number      => 1
-> deployment-target => 16.0

[macos]
-> bundle-id         => com.example.app
```

Opcjonalnie: `Info.plist` (iOS), `res/ios/` (zasoby iOS).
Bez `IOS_TEAM_ID` plik `.ipa` jest niepodpisany i nie da się go zainstalować bez podpisania.
`MACOS_SIGN_IDENTITY` ustawia podpis macOS (domyślnie ad-hoc; brak notaryzacji).

## Import istniejącego Swifta

`hackerc swift import <katalog> -o cmd --os ios`

## Składnia

`let` → `var`, `const` → `let`, `fun` → `func`, `end` → `return`, `elif` → `else if`,
`match` → `switch`, `try [ ] catch` → `do { } catch`, `and or not`, `log` → `print`,
`Str` → `String`. `switch` można też pisać jak w Swifcie.

`closure [ ... ]` to domknięcie tam, gdzie sam `[` oznaczałby tablicę: `action: closure [ save() ]`.

**Stan:** tłumaczenie i budowanie nie były sprawdzone prawdziwym Swiftem ani Xcode.
