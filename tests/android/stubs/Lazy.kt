package androidx.compose.foundation.lazy
class LazyListScope
fun LazyColumn(content: LazyListScope.() -> Unit) {}
fun <T> LazyListScope.items(items: List<T>, key: ((T) -> Any)? = null, itemContent: (T) -> Unit) {}
