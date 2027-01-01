package androidx.compose.foundation.layout
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.Dp
class RowScope { fun Modifier.weight(w: Float): Modifier = this }
fun Row(modifier: Modifier = Modifier, verticalAlignment: Alignment.Vertical? = null, content: RowScope.() -> Unit) {}
fun Column(modifier: Modifier = Modifier, content: () -> Unit) {}
fun Spacer(modifier: Modifier) {}
fun Modifier.fillMaxWidth(): Modifier = this
fun Modifier.fillMaxSize(): Modifier = this
fun Modifier.padding(all: Dp): Modifier = this
fun Modifier.padding(horizontal: Dp = Dp(0f), vertical: Dp = Dp(0f)): Modifier = this
fun Modifier.height(h: Dp): Modifier = this
fun Modifier.width(w: Dp): Modifier = this
