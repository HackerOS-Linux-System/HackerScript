import "host" for Host
import "../../scripts/wren/sh" for Sh

if (Host.args.count < 1) Sh.die("uzycie: run.wren <hackerc> [--update]")
var Hc = Sh.abs(Host.args[0])
var HC = Sh.q(Hc)
var Update = Host.args.count > 1 && Host.args[1] == "--update"
var D = Sh.abs(Host.scriptDir)
var R = Sh.abs(D + "/../..")
var T = Sh.tmp

class Test {
  static ok(s) { Sh.say("  ok    " + s) }
  static skip(s) { Sh.say("  SKIP  " + s) }
  // sciezki bezwzgledne w wyniku zamieniane na <R>
  static golden(result, expected, root, tmp, update) {
    Sh.must("sed 's#%(root)#<R>#g' %(Sh.q(result)) > %(Sh.q(tmp + "/g"))")
    if (update) Sh.must("cp %(Sh.q(tmp + "/g")) %(Sh.q(expected))")
    var name = Sh.out("basename " + Sh.q(expected))
    Sh.must("diff -u %(Sh.q(expected)) %(Sh.q(tmp + "/g"))", name)
    Test.ok(name)
  }
}

Sh.say("== standardowa skladnia -> Kotlin, C#, Swift")
var Std = R + "/tests/standard"
Sh.must("%(HC) kotlin %(Sh.q(Std + "/main.hcs")) -o %(T)/std.kt >/dev/null", "std -> Kotlin")
Sh.must("mkdir %(T)/stdcs && %(HC) csharp %(Sh.q(Std + "/main.hcs")) -o %(T)/stdcs/main.cs >/dev/null", "std -> C#")
Sh.must("%(HC) swift %(Sh.q(Std + "/main.hcs")) -o %(T)/std.swift >/dev/null", "std -> Swift")
if (Sh.has("kotlinc")) {
  Sh.must("kotlinc %(T)/std.kt -include-runtime -d %(T)/std.jar 2>%(T)/std.log || { cat %(T)/std.log; exit 1; }", "kotlinc (std)")
  Sh.must("java -jar %(T)/std.jar | diff %(Sh.q(Std + "/expected.txt")) -", "Kotlin (std): zly wynik")
  Test.ok("Kotlin: kompilacja i wynik")
} else {
  Test.skip("kotlinc")
}
if (Sh.has("dotnet")) {
  Sh.write(T + "/stdcs/t.csproj", "<Project Sdk=\"Microsoft.NET.Sdk\"><PropertyGroup><OutputType>Exe</OutputType><TargetFramework>net8.0</TargetFramework></PropertyGroup></Project>\n")
  Sh.must("dotnet build %(T)/stdcs -o %(T)/stdcs/out > %(T)/stdcs.log 2>&1 || { grep error %(T)/stdcs.log; exit 1; }", "dotnet (std)")
  Sh.must("dotnet %(T)/stdcs/out/t.dll | diff %(Sh.q(Std + "/expected.txt")) -", "C# (std): zly wynik")
  Test.ok("C#: kompilacja i wynik")
} else {
  Test.skip("dotnet")
}

// z dyrektywami, tak jak w prawdziwym projekcie
for (lang in ["c#", "swift", "kotlin"]) {
  Sh.write(T + "/use.hcs", "use <lang:%(lang)>\nfun main() [\n    let n = math_max_int(1, 2)\n    log(n)\n]\n")
  var cmd = lang == "c#" ? "csharp" : lang
  var out = T + "/use." + (lang == "c#" ? "cs" : (lang == "kotlin" ? "kt" : "swift"))
  Sh.must("%(HC) %(cmd) %(T)/use.hcs -o %(out) >/dev/null && grep -qi 'hks' %(out)", "use <lang:%(lang)> nie trafia do standardowej skladni")
}
Test.ok("use <lang:c#|swift|kotlin>")

Sh.say("== biblioteka standardowa i sprawdzanie typow")
if (Sh.has("kotlinc")) {
  Sh.must("%(HC) kotlin %(Sh.q(Std + "/stdlib.hcs")) -o %(T)/lib.kt >/dev/null && kotlinc %(T)/lib.kt -include-runtime -d %(T)/lib.jar 2>/dev/null", "stdlib: kompilacja")
  Sh.must("rm -rf /tmp/hks_std_test && java -jar %(T)/lib.jar | diff %(Sh.q(Std + "/stdlib.txt")) -", "stdlib: zly wynik")
  Test.ok("stdlib (Kotlin)")
}
Sh.must("for f in %(Sh.q(Std))/errors/*.hcs; do if %(HC) csharp \"$f\" -o %(T)/err.cs >/dev/null 2>&1; then echo \"BRAK BLEDU $f\"; exit 1; fi; done", "sprawdzanie typow")
Test.ok("bledy typow")

Sh.say("== tlumaczenie na C# i Swift (pliki wzorcowe)")
Sh.must("%(HC) csharp %(Sh.q(R + "/docs/csharp-app/cmd/main.hcs")) -o %(T)/main.cs >/dev/null")
Test.golden(T + "/main.cs", D + "/golden-csharp.cs", R, T, Update)
Sh.must("%(HC) swift %(Sh.q(R + "/docs/swift-app/cmd/main.hcs")) -o %(T)/main.swift >/dev/null")
Test.golden(T + "/main.swift", D + "/golden-swift.swift", R, T, Update)

var S = R + "/docs/shared-example/shared"
var Shared = Sh.exists(S)
Sh.say("== wspolny kod -> Kotlin, C#, Swift")
if (Shared) {
  for (target in ["kotlin", "csharp", "swift"]) {
    Sh.must("%(HC) shared %(Sh.q(S)) --target %(target) -o %(T)/sh-%(target) >/dev/null", "shared " + target)
    Test.ok("shared " + target)
  }
  var Sample = Sh.q(D + "/sample.js")
  var Expected = Sh.q(D + "/expected.txt")
  if (Sh.has("kotlinc")) {
    Sh.must("kotlinc %(T)/sh-kotlin/*.kt %(Sh.q(D + "/Main.kt")) -include-runtime -d %(T)/k.jar 2>%(T)/k.log || { cat %(T)/k.log; exit 1; }", "kotlinc")
    Sh.must("java -Dfile.encoding=UTF-8 -Dsun.stdout.encoding=UTF-8 -jar %(T)/k.jar %(Sample) | diff %(Expected) -", "Kotlin: zly wynik")
    Test.ok("Kotlin: kompilacja i wynik")
  } else {
    Test.skip("kotlinc")
  }
  if (Sh.has("dotnet")) {
    Sh.must("mkdir %(T)/cs && cp %(T)/sh-csharp/*.cs %(Sh.q(D + "/Main.cs")) %(Sh.q(D + "/t.csproj")) %(T)/cs/")
    Sh.must("dotnet build %(T)/cs -o %(T)/cs/out > %(T)/cs.log 2>&1 || { grep error %(T)/cs.log; exit 1; }", "dotnet")
    Sh.must("dotnet %(T)/cs/out/t.dll %(Sample) | diff %(Expected) -", "C#: zly wynik")
    Test.ok("C#: kompilacja i wynik")
  } else {
    Test.skip("dotnet")
  }
  if (Sh.has("swiftc")) {
    Sh.write(T + "/sh-swift/main.swift", "import Foundation\nlet a = parseReleases(try! String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8), \"en\")\nprint(a.count)\nfor r in a { print(describe(r)) }\n")
    Sh.must("swiftc %(T)/sh-swift/*.swift -o %(T)/sw", "swiftc")
    Sh.must("%(T)/sw %(Sample) | diff %(Expected) -", "Swift: zly wynik")
    Test.ok("Swift: kompilacja i wynik")
  } else {
    Test.skip("swiftc")
  }
} else {
  Test.skip("brak docs/shared-example")
}

Sh.say("== bledy wspolnego podzbioru")
Sh.write(T + "/bad.hcs", "use <lang:shared>\nfun f(a: List<Int>) [\n    list_push(a, 1)\n]\n")
if (Sh.ok("%(HC) shared %(T)/bad.hcs --target swift -o %(T)/x > %(T)/bad.log 2>&1")) Sh.die("list_push na parametrze przeszlo")
Sh.must("grep -q 'bad.hcs:3' %(T)/bad.log", "zla linia bledu")
Test.ok("list_push tylko na liscie lokalnej")

Sh.say("== fmt: idempotentny i nie zmienia tlumaczenia")
var Files = [R + "/docs/csharp-app/cmd/main.hcs", R + "/docs/swift-app/cmd/main.hcs"]
if (Shared) Files.add(S + "/releases.hcs")
for (f in Files) {
  Sh.must("cp %(Sh.q(f)) %(T)/f.hcs && sed -i 's/^[ \\t]*//' %(T)/f.hcs")
  Sh.must("%(HC) fmt %(T)/f.hcs >/dev/null && %(HC) fmt %(T)/f.hcs --check >/dev/null 2>&1", "fmt nieidempotentny: " + f)
  Sh.must("tr -d ' \\t' < %(Sh.q(f)) > %(T)/a && tr -d ' \\t' < %(T)/f.hcs | cmp -s - %(T)/a", "fmt zmienil kod: " + f)
}
Test.ok("fmt")

Sh.say("== importery: tam i z powrotem te same tokeny")
var Tok = Fn.new {|file| Sh.out("sed -E 's#//.*##' %(Sh.q(file)) | grep -v '^#sourceLocation' | tr -d ' \\t\\n;()'") }
Sh.must("mkdir -p %(T)/imp/sw %(T)/imp/kt && cp %(Sh.q(D + "/import/View.swift")) %(T)/imp/sw/ && cp %(Sh.q(D + "/import/Model.kt")) %(T)/imp/kt/")
Sh.must("%(HC) swift import %(T)/imp/sw -o %(T)/imp/swh >/dev/null && %(HC) swift %(T)/imp/swh/View.hcs -o %(T)/imp/View.swift >/dev/null")
if (Tok.call(D + "/import/View.swift") != Tok.call(T + "/imp/View.swift")) Sh.die("import Swift")
Test.ok("Swift")
Sh.must("%(HC) android import %(T)/imp/kt -o %(T)/imp/kth >/dev/null && %(HC) android %(T)/imp/kth -o %(T)/imp/ktb >/dev/null")
if (Tok.call(D + "/import/Model.kt") != Tok.call(T + "/imp/ktb/Model.kt")) Sh.die("import Kotlin")
Test.ok("Kotlin")

Sh.say("== LSP")
Sh.must("bash %(Sh.q(R + "/scripts/wren.sh")) %(Sh.q(D + "/lsp.wren")) %(HC)", "LSP")
Test.ok("hover, definicja, podpowiedzi, symbole")

Sh.say("== bledy kompilatora w jezyku dialektu")
if (Sh.has("dotnet")) {
  Sh.must("mkdir -p %(T)/e/cmd")
  Sh.write(T + "/e/Bit.hk", "[package]\n-> name => e\n-> version => 1.0.0\n")
  Sh.write(T + "/e/cmd/main.hcs", "use <lang:c#>\nfun main() [\n    let x: Int = \"a\"\n]\n")
  if (Sh.ok("%(HC) build %(T)/e > %(T)/e.log 2>&1")) Sh.die("blad typu przeszedl")
  Sh.must("grep -q 'main.hcs:3' %(T)/e.log || { cat %(T)/e.log; exit 1; }", "brak linii .hcs")
  Sh.must("grep -q 'oczekiwano `Int`, jest `Str`' %(T)/e.log", "blad nie mowi typami HackerScript")
  // projekt w standardowej skladni musi sie zbudowac przez `hackerc build`
  Sh.write(T + "/e/cmd/main.hcs", "use <os:windows>\nuse <lang:c#>\nfun main() [\n    log(\"ok\")\n]\n")
  // bez runtime'u win-x64 (test dziala tez poza Windows): kompilujemy wygenerowane zrodla
  Sh.run("%(HC) build %(T)/e > %(T)/e.log 2>&1")
  Sh.must("sed -i '/RuntimeIdentifier\\|SelfContained\\|PublishSingleFile\\|IncludeNative/d' %(T)/e/cache/csharp/e.csproj && dotnet build %(T)/e/cache/csharp -o %(T)/e/out > %(T)/e.log 2>&1 || { grep error %(T)/e.log; exit 1; }", "projekt C# w standardowej skladni")
  Sh.must("dotnet %(T)/e/out/e.dll | grep -qx ok", "projekt C#: zly wynik")
  Test.ok("dotnet: plik, linia i nazwy typow")
} else {
  Test.skip("dotnet")
}
Sh.say("OK")
Sh.done(0)
