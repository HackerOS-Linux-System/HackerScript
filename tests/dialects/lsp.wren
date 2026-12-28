import "host" for Host
import "../../scripts/wren/sh" for Sh

// minimalny parser JSON (Wren nie ma wbudowanego); dziala na bajtach
class Json {
  construct new(s) {
    _s = s
    _b = s.bytes
    _i = 0
  }
  pos { _i }
  pos=(v) { _i = v }
  ws() {
    while (_i < _b.count && (_b[_i] == 32 || _b[_i] == 10 || _b[_i] == 13 || _b[_i] == 9)) _i = _i + 1
  }
  value() {
    ws()
    var c = _b[_i]
    if (c == 123) return object()
    if (c == 91) return array()
    if (c == 34) return string()
    var from = _i
    while (_i < _b.count && _b[_i] != 44 && _b[_i] != 93 && _b[_i] != 125 && _b[_i] > 32) _i = _i + 1
    var word = slice(from, _i)
    if (word == "true") return true
    if (word == "false") return false
    if (word == "null") return null
    return Num.fromString(word)
  }
  slice(a, b) {
    var out = []
    for (k in a...b) out.add(String.fromByte(_b[k]))
    return out.join("")
  }
  string() {
    var out = []
    _i = _i + 1
    while (_b[_i] != 34) {
      var c = _b[_i]
      if (c == 92) {
        _i = _i + 1
        c = _b[_i]
        if (c == 110) {
          c = 10
        } else if (c == 116) {
          c = 9
        } else if (c == 114) {
          c = 13
        } else if (c == 117) {
          _i = _i + 4
          c = 63
        }
      }
      out.add(String.fromByte(c))
      _i = _i + 1
    }
    _i = _i + 1
    return out.join("")
  }
  object() {
    var map = {}
    _i = _i + 1
    ws()
    while (_b[_i] != 125) {
      var key = string()
      ws()
      _i = _i + 1
      map[key] = value()
      ws()
      if (_b[_i] == 44) _i = _i + 1
      ws()
    }
    _i = _i + 1
    return map
  }
  array() {
    var list = []
    _i = _i + 1
    ws()
    while (_b[_i] != 93) {
      list.add(value())
      ws()
      if (_b[_i] == 44) _i = _i + 1
      ws()
    }
    _i = _i + 1
    return list
  }
}

class Lsp {
  static esc(s) { s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n") }
  static frame(body) { "Content-Length: %(body.bytes.count)\r\n\r\n%(body)" }
}

var Check = Fn.new {|cond, what|
  if (!cond) Sh.die("LSP: " + what)
}

if (Host.args.count < 1) Sh.die("uzycie: lsp.wren <hackerc>")
var Hc = Sh.abs(Host.args[0])
var Root = Sh.tmp
Sh.must("mkdir " + Sh.q(Root + "/cmd"))
Sh.write(Root + "/Bit.hk", "[package]\n-> name => t\n")
Sh.write(Root + "/cmd/util.hcs", "use <lang:c#>\n\n!! Dodaje dwie liczby.\nfun dodaj(a: Int, b: Int) -> Int [\n    end a + b\n]\n")
var Main = "use <lang:c#>\nfun main() [\n    log(dodaj(1, 2))\n]\n"
Sh.write(Root + "/cmd/main.hcs", Main)
var Uri = "file://" + Root + "/cmd/main.hcs"

var Input = Lsp.frame("{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"initialize\",\"params\":{}}")
Input = Input + Lsp.frame("{\"jsonrpc\":\"2.0\",\"method\":\"textDocument/didOpen\",\"params\":{\"textDocument\":{\"uri\":\"%(Uri)\",\"languageId\":\"hs\",\"version\":1,\"text\":\"%(Lsp.esc(Main))\"}}}")
var Id = 2
for (method in ["hover", "definition", "completion", "documentSymbol"]) {
  Input = Input + Lsp.frame("{\"jsonrpc\":\"2.0\",\"id\":%(Id),\"method\":\"textDocument/%(method)\",\"params\":{\"textDocument\":{\"uri\":\"%(Uri)\"},\"position\":{\"line\":2,\"character\":10}}}")
  Id = Id + 1
}
Sh.write(Root + "/in", Input)
Sh.run("timeout 30 %(Sh.q(Hc)) lsp < %(Sh.q(Root + "/in")) > %(Sh.q(Root + "/out"))")

var Out = Sh.read(Root + "/out")
var Res = {}
var Parser = Json.new(Out)
var Bytes = Out.bytes
var At = 0
while (At < Bytes.count) {
  if (Bytes[At] == 123) {
    Parser.pos = At
    var reply = Parser.value()
    if (reply.containsKey("id")) Res[reply["id"]] = reply["result"]
    At = Parser.pos
  } else {
    At = At + 1
  }
}

Check.call(Res.containsKey(2) && Res[2] != null && Res[2]["contents"]["value"].contains("Dodaje dwie liczby"), "hover")
Check.call(Res[3] != null && Res[3][0]["uri"].endsWith("util.hcs") && Res[3][0]["range"]["start"]["line"] == 3, "definition")
Check.call(Res[4].any {|c| c["label"] == "dodaj" }, "completion")
Check.call(Res[5].count == 1 && Res[5][0]["name"] == "main", "documentSymbol")
Sh.done(0)
