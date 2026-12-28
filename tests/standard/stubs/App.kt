package android.app
open class Activity {
    var content: android.view.View? = null
    fun setContentView(v: android.view.View) { content = v }
    fun setTitle(t: CharSequence) {}
    open fun onCreate(state: android.os.Bundle?) {}
    open fun onBackPressed() {}
}
