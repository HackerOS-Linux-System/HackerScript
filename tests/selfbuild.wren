import "host" for Host
import "../scripts/wren/sh" for Sh

if (Host.args.count < 1) Sh.die("uzycie: selfbuild.wren <hackerc>")
var Stage0 = Sh.abs(Host.args[0])
var Root = Sh.abs(Host.scriptDir + "/..")
var T = Sh.tmp
Sh.must("cp -r %(Sh.q(Root + "/hackerc")) %(Sh.q(T + "/src")) && cp -r %(Sh.q(Root + "/libs")) %(Sh.q(T + "/libs"))")
if (Host.env("STUB_DEPS") == "1") {
  Sh.must("cp %(Sh.q(Root + "/tests/selfbuild/ui_stub.hcs")) %(Sh.q(T + "/src/cmd/ui_backend.hcs"))")
}

var Stage = Fn.new {|compiler, name|
  Sh.say("== " + name)
  var log = T + "/" + name + ".log"
  if (!Sh.ok("cd %(Sh.q(T + "/src")) && %(Sh.q(compiler)) build cmd/main.hcs -o %(Sh.q(T + "/" + name)) > %(Sh.q(log)) 2>&1")) {
    Sh.run("tail -30 " + Sh.q(log))
    Sh.die(name + ": transpilacja")
  }
  if (Sh.ok("grep -E 'kolizja|include <.*nie znaleziono' " + Sh.q(log))) Sh.die(name + ": moduly")
  var cargo = T + "/" + name + ".cargo"
  if (!Sh.ok("cd %(Sh.q(T + "/" + name)) && cargo build --release > %(Sh.q(cargo)) 2>&1")) {
    Sh.run("grep -A10 '^error' %(Sh.q(cargo)) | head -40")
    Sh.die(name + ": cargo")
  }
  return T + "/" + name + "/target/release/hackerscript_app"
}

var S1 = Stage.call(Stage0, "stage1")
var S2 = Stage.call(S1, "stage2")
var Keep = Host.env("KEEP")
if (Keep != null && Keep != "") Sh.must("cp %(Sh.q(S2)) %(Sh.q(Keep))")
Sh.must(Sh.q(S2) + " --version")

Sh.say("== include z podkatalogow: te same nazwy plikow nie koliduja")
var P = T + "/p/cmd"
Sh.must("mkdir -p %(Sh.q(P + "/a")) %(Sh.q(P + "/b"))")
Sh.write(P + "/main.hcs", "include <a>\ninclude <b>\nfun main() [\n    log(one() + two())\n]\n")
Sh.write(P + "/a/mod.hcs", "include <util>\n")
Sh.write(P + "/b/mod.hcs", "include <util>\n")
Sh.write(P + "/a/util.hcs", "fun one() -> Int [\n    end 1\n]\n")
Sh.write(P + "/b/util.hcs", "fun two() -> Int [\n    end 2\n]\n")
Sh.must("cd %(Sh.q(T + "/p")) && %(Sh.q(S2)) build cmd/main.hcs -o %(Sh.q(T + "/pout")) >/dev/null", "build include")
Sh.must("cd %(Sh.q(T + "/pout")) && cargo run -q 2>/dev/null | grep -qx 3", "zly wynik include")

Sh.say("== kolizja nazwy modulu jest bledem")
var C = T + "/c/cmd"
Sh.must("mkdir -p " + Sh.q(C + "/a"))
Sh.write(C + "/main.hcs", "include <a_b>\ninclude <a/b>\nfun main() [\n]\n")
Sh.write(C + "/a_b.hcs", "fun x() [ ]\n")
Sh.write(C + "/a/b.hcs", "fun y() [ ]\n")
if (Sh.ok("cd %(Sh.q(T + "/c")) && %(Sh.q(S2)) build cmd/main.hcs -o %(Sh.q(T + "/cout")) >/dev/null 2>&1")) Sh.die("BRAK BLEDU kolizji")
Sh.say("OK")
Sh.done(0)
