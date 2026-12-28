package android.os
class Bundle
object StrictMode {
    class ThreadPolicy { class Builder { fun permitAll() = this; fun build() = ThreadPolicy() } }
    fun setThreadPolicy(p: ThreadPolicy) {}
}
