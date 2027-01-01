#!/usr/bin/env python3
"""Test LSP przez prawdziwy protokol po stdio: python3 tests/lsp/run.py <hackerc>"""
import json, subprocess, sys

SOURCE = '''fun find(n: Int) -> Result<Str, Str> [
    if n > 0 [
        end Ok("abc")
    ]
    end Err("brak")
]

fun other() [
    let total = 100
    log(total)
    end
]

fun main() [
    let total = 1
    total = total + 2
    log("total", total)
    match find(total) [
        Ok(h) -> [
            log(h)
        ]
        Err(e) -> [
            log(e)
        ]
    ]
    let xs: List<Int> = []
    xs.push(1)
    log(f"ile {xs.len()}")
    end
]
'''
URI = "file:///tmp/hks_lsp_test/main.hcs"
failed = []


def pos(line_sub, word, nth=0, skip=0):
    """Pozycja (0-based) `word` w `nth` linii zawierajacej `line_sub`."""
    hits = [i for i, l in enumerate(SOURCE.split("\n")) if line_sub in l]
    line = hits[nth]
    col = SOURCE.split("\n")[line].index(word, skip)
    return {"line": line, "character": col}


def frame(msg):
    body = json.dumps(msg).encode()
    return b"Content-Length: %d\r\n\r\n%s" % (len(body), body)


def run(hackerc, requests):
    msgs = [
        {"jsonrpc": "2.0", "id": 0, "method": "initialize", "params": {}},
        {"jsonrpc": "2.0", "method": "initialized", "params": {}},
        {"jsonrpc": "2.0", "method": "textDocument/didOpen", "params": {"textDocument": {
            "uri": URI, "languageId": "hcs", "version": 1, "text": SOURCE}}},
    ]
    for i, (method, extra) in enumerate(requests, 1):
        params = {"textDocument": {"uri": URI}}
        params.update(extra)
        msgs.append({"jsonrpc": "2.0", "id": i, "method": method, "params": params})
    msgs.append({"jsonrpc": "2.0", "id": 99, "method": "shutdown"})
    msgs.append({"jsonrpc": "2.0", "method": "exit"})
    out = subprocess.run([hackerc, "lsp"], input=b"".join(map(frame, msgs)),
                         capture_output=True, timeout=60).stdout
    replies = {}
    while b"Content-Length:" in out:
        head, _, out = out[out.index(b"Content-Length:"):].partition(b"\r\n\r\n")
        size = int(head.split(b":")[1].split()[0])
        msg = json.loads(out[:size])
        out = out[size:]
        if "id" in msg:
            replies[msg["id"]] = msg.get("result")
    return [replies.get(i) for i in range(1, len(requests) + 1)]


def check(name, ok, got):
    print(("PASS " if ok else "FAIL ") + name)
    if not ok:
        print("     otrzymano:", json.dumps(got, ensure_ascii=False)[:400])
        failed.append(name)


use = {"position": pos("total = total + 2", "total")}
refs, rename, definition, hover, members = run(sys.argv[1], [
    ("textDocument/references", dict(use, context={"includeDeclaration": True})),
    ("textDocument/rename", dict(use, newName="suma")),
    ("textDocument/definition", use),
    ("textDocument/hover", {"position": pos("log(h)", "h)")}),
    ("textDocument/hover", {"position": pos("xs.push", "xs")}),
])

lines = sorted({r["range"]["start"]["line"] for r in refs or []})
main_let = pos("fun main", "fun")["line"] + 1
want = sorted({main_let} | {pos(s, "total")["line"] for s in ("total = total", 'log("total"', "find(total)")})
check("references: tylko zmienna z tej funkcji, bez napisow", lines == want and len(refs) == 5, refs)
edits = ((rename or {}).get("changes") or {}).get(URI, [])
check("rename: 5 zmian, funkcja `other` bez zmian",
      len(edits) == 5 and all(e["newText"] == "suma" and e["range"]["start"]["line"] >= want[0] for e in edits), rename)
d = definition[0] if isinstance(definition, list) and definition else definition
check("definition: `let` w tej samej funkcji", bool(d) and d["range"]["start"]["line"] == want[0], definition)
check("hover: typ zmiennej z galezi match", "h: Str" in json.dumps(hover), hover)
check("hover: typ z parametrem", "xs: List<Int>" in json.dumps(members), members)

# symbole globalne, pola i wnetrza f"..."
SOURCE = '''struct Box [ width: Int ]

fun area(b: Box) -> Int [
    end b.width * b.width
]

fun main() [
    let side = 3
    let b = Box(side)
    log(f"bok {side} szer {b.width} pole {area(b)}")
    log(area(b))
    end
]
'''
fren, field_ren, field_def, fun_ren = run(sys.argv[1], [
    ("textDocument/rename", {"position": pos("let side", "side"), "newName": "s"}),
    ("textDocument/rename", {"position": pos("struct Box", "width"), "newName": "w"}),
    ("textDocument/definition", {"position": pos("end b.width", "width")}),
    ("textDocument/rename", {"position": pos("fun area", "area"), "newName": "pole"}),
])


def spots(reply):
    changes = (reply or {}).get("changes") or {}
    return sorted((e["range"]["start"]["line"], e["range"]["start"]["character"])
                  for edits in changes.values() for e in edits)


def at(*wanted):
    return sorted((p["line"], p["character"]) for p in (pos(*w) for w in wanted))


fline = SOURCE.split("\n")[pos("log(f", "log")["line"]]
check("rename: zmienna uzyta w f-stringu",
      spots(fren) == at(("let side", "side"), ("Box(side)", "side"), ("log(f", "side")), fren)
check("rename: pole (deklaracja, uzycia, f-string)",
      spots(field_ren) == at(("struct Box", "width"), ("end b.width", "width"),
                             ("end b.width", "width", 0, fline and 14), ("log(f", "width")), field_ren)
d = field_def[0] if isinstance(field_def, list) and field_def else field_def
check("definition: pole", bool(d) and d["range"]["start"]["line"] == 0, field_def)
check("rename: funkcja globalna takze w f-stringu",
      spots(fun_ren) == at(("fun area", "area"), ("log(f", "area"), ("log(area", "area")), fun_ren)


# to samo pole w dwoch strukturach: decyduje typ odbiorcy
SOURCE = '''struct Box [ size: Int ]
struct Bag [ size: Int ]

fun main() [
    let box = Box(1)
    let bag = Bag(2)
    log(box.size)
    log(bag.size)
    end
]
'''
(typed,) = run(sys.argv[1], [
    ("textDocument/rename", {"position": pos("log(box", "size"), "newName": "width"}),
])
check("rename: pole rozroznione po typie odbiorcy",
      spots(typed) == at(("struct Box", "size"), ("log(box", "size")), typed)


# szybka poprawka z podpowiedzi
SOURCE = '''fun main() [
    let total = 1
    log(totla)
    end
]
'''
rng = {"start": {"line": 2, "character": 8}, "end": {"line": 2, "character": 13}}
(acts,) = run(sys.argv[1], [("textDocument/codeAction", {"range": rng, "context": {"diagnostics": [
    {"range": rng, "message": "niezdefiniowana zmienna 'totla' - czy chodzilo o 'total'?"}]}})])
check("codeAction: zamiana na podpowiedziana nazwe",
      bool(acts) and acts[0]["edit"]["changes"][URI][0]["newText"] == "total", acts)


# szybka poprawka z podpowiedzi "czy chodzilo o ..."
rng = {"start": {"line": 6, "character": 8}, "end": {"line": 6, "character": 11}}
(actions,) = run(sys.argv[1], [("textDocument/codeAction", {"range": rng, "context": {"diagnostics": [
    {"range": rng, "message": "niezdefiniowana zmienna 'bxo' - czy chodzilo o 'box'?"}]}})])
check("codeAction: zamiana na podpowiedziana nazwe",
      bool(actions) and list(actions[0]["edit"]["changes"].values())[0][0]["newText"] == "box", actions)

sys.exit(1 if failed else 0)
