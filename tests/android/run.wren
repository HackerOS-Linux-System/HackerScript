import "host" for Host
import "../../scripts/wren/sh" for Sh

if (Host.args.count < 1) Sh.die("uzycie: run.wren <hackerc>")
if (!Sh.has("kotlinc")) Sh.die("brak kotlinc w PATH")
var HC = Sh.q(Sh.abs(Host.args[0]))
var Root = Sh.abs(Host.scriptDir + "/../..")
var KH = Sh.out("dirname \"$(dirname \"$(readlink -f \"$(command -v kotlinc)\")\")\"")
var CP = KH + "/lib/kotlinx-coroutines-core-jvm.jar"
var T = Sh.tmp

// kazdy krok w katalogu glownym repozytorium
var Step = Fn.new {|cmd| Sh.must("cd %(Sh.q(Root)) && " + cmd, cmd) }

Sh.say("== jezyk: tlumaczenie, kotlinc, uruchomienie")
Step.call("%(HC) android tests/android/lang.hcs -o %(T)/Lang.kt")
Step.call("[ \"$(wc -l < tests/android/lang.hcs)\" = \"$(wc -l < %(T)/Lang.kt)\" ]")
Step.call("kotlinc -nowarn -cp %(CP) %(T)/Lang.kt -d %(T)/lang.jar")
Step.call("java -cp %(T)/lang.jar:%(CP):%(KH)/lib/kotlin-stdlib.jar test.lang.LangKt | diff - tests/android/lang.out")

Sh.say("== znaki spoza ASCII")
Step.call("%(HC) android tests/android/utf8.hcs -o %(T)/Utf8.kt")
Step.call("kotlinc -nowarn %(T)/Utf8.kt -d %(T)/utf8.jar")

Sh.say("== import z Kotlina")
Step.call("%(HC) android import tests/android/sample.kt -o %(T)/imp/sample.hcs")
Step.call("%(HC) android %(T)/imp -o %(T)/impkt")
Step.call("kotlinc -nowarn %(T)/impkt/sample.kt -d %(T)/sample.jar")

Sh.say("== projekt: init, Bit.hk -> Gradle, idempotentny setup")
Step.call("%(HC) android init %(T)/np")
Step.call("grep -q application-id %(T)/np/Bit.hk && test -f %(T)/np/cmd/main.hcs")
Step.call("%(HC) android %(T)/np/cmd -o %(T)/npk")
Step.call("mkdir -p %(T)/old/app && echo 'rootProject.name=\"old\"' > %(T)/old/settings.gradle.kts")
Step.call("echo 'plugins { }' > %(T)/old/app/build.gradle.kts")
Step.call("%(HC) android setup %(T)/old && cp %(T)/old/app/build.gradle.kts %(T)/first")
Step.call("%(HC) android setup %(T)/old && cmp %(T)/first %(T)/old/app/build.gradle.kts")

Sh.say("== przykladowa aplikacja Compose (zaslepki API)")
if (Sh.exists(Root + "/docs/android-app/cmd") && Sh.exists(Root + "/tests/android/stubs")) {
  Step.call("%(HC) android docs/android-app/cmd -o %(T)/app")
  Step.call("kotlinc -nowarn -cp %(CP) tests/android/stubs/*.kt $(find %(T)/app -name '*.kt') -d %(T)/app.jar")
} else {
  Sh.say("  SKIP  brak docs/android-app/cmd lub tests/android/stubs")
}

Sh.say("== bledy musza byc odrzucone")
Step.call("for f in tests/android/errors/*.hcs; do if %(HC) check \"$f\" >/dev/null 2>&1; then echo \"BRAK BLEDU: $f\"; exit 1; fi; done")
Sh.say("OK")
Sh.done(0)
