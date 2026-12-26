import json, os, subprocess, sys, tempfile
root = tempfile.mkdtemp()
os.makedirs(root + "/cmd")
open(root + "/Bit.hk", "w").write("[package]\n-> name => t\n")
open(root + "/cmd/util.hcs", "w").write("use <lang:c#>\n\n!! Dodaje dwie liczby.\nfun dodaj(a: Int, b: Int) -> Int [\n    end a + b\n]\n")
main = "use <lang:c#>\nfun main() [\n    log(dodaj(1, 2))\n]\n"
open(root + "/cmd/main.hcs", "w").write(main)
uri = "file://" + root + "/cmd/main.hcs"
def msg(o):
    b = json.dumps(o)
    return f"Content-Length: {len(b.encode())}\r\n\r\n{b}"
def req(i, m, line=2, ch=10):
    return msg({"jsonrpc": "2.0", "id": i, "method": m, "params": {"textDocument": {"uri": uri}, "position": {"line": line, "character": ch}}})
inp = msg({"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {}})
inp += msg({"jsonrpc": "2.0", "method": "textDocument/didOpen", "params": {"textDocument": {"uri": uri, "languageId": "hs", "version": 1, "text": main}}})
for i, m in enumerate(["hover", "definition", "completion", "documentSymbol"], 2):
    inp += req(i, "textDocument/" + m)
out = subprocess.run([sys.argv[1], "lsp"], input=inp.encode(), capture_output=True, timeout=30).stdout.decode()
res = {}
dec = json.JSONDecoder()
i = out.find("{")
while i >= 0:
    o, end = dec.raw_decode(out, i)
    if "id" in o:
        res[o["id"]] = o.get("result")
    i = out.find("{", end)
assert "Dodaje dwie liczby" in res[2]["contents"]["value"], res[2]
assert res[3][0]["uri"].endswith("util.hcs") and res[3][0]["range"]["start"]["line"] == 3, res[3]
assert any(c["label"] == "dodaj" for c in res[4])
assert [s["name"] for s in res[5]] == ["main"], res[5]
