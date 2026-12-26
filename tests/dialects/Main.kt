import hcs.shared.*
fun main(args: Array<String>) {
    val all = parseReleases(java.io.File(args[0]).readText(), "en")
    println(all.size)
    for (r in all) println(describe(r))
}
