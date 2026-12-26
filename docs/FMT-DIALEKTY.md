# `fmt` i LSP w dialektach (Kotlin, C#, Swift)

- `hackerc fmt [--check]` poprawia tylko wcięcia i spacje na końcach linii; kod się nie zmienia.
- LSP: diagnostyki składni i dyrektyw oraz formatowanie dokumentu. Typy sprawdza kompilator docelowy.
- LSP nie ma jeszcze w dialektach hover, podpowiedzi, definicji ani rename (zwraca `null`).

## Od tej wersji

LSP ma w dialektach hover (z komentarzem `!!`), przejście do definicji, podpowiedzi i symbole
dla deklaracji z własnego projektu (`cmd/` i `[shared]`). Nie zna typów bibliotek platform
i nie rozróżnia zasięgów: dla powtórzonej nazwy pokazuje wszystkie definicje.
