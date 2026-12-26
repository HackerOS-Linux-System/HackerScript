package p

/* komentarz
   blokowy */
fun f(a: Int, b: Boolean): Int {
    // zażółć
    val end = a or 2
    if (b && end > 0) return end
    val m = mapOf("x{" to '}').let { it }
    val s: String? = "${m.size}"
    for (i in 0 until s!!.length) if (!b) return i else println(i)
    return (end) and 3
}
