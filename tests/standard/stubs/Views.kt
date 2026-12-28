package android.view
open class View(val context: android.app.Activity) {
    private var tag: Any? = null
    var click: (() -> Unit)? = null
    fun setTag(t: Any?) { tag = t }
    fun getTag(): Any? = tag
    fun setPadding(a: Int, b: Int, c: Int, d: Int) {}
    fun setOnClickListener(f: (View) -> Unit) { click = { f(this) } }
}
