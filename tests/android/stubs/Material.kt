package androidx.compose.material3
import androidx.compose.ui.Modifier
class TextStyle
class Typography { val headlineSmall = TextStyle() }
object MaterialTheme {
    val typography = Typography()
    operator fun invoke(content: () -> Unit) {}
}
fun Surface(modifier: Modifier = Modifier, content: () -> Unit) {}
fun Text(text: String, modifier: Modifier = Modifier, style: TextStyle? = null) {}
fun Button(onClick: () -> Unit, content: () -> Unit) {}
fun TextButton(onClick: () -> Unit, content: () -> Unit) {}
fun Checkbox(checked: Boolean, onCheckedChange: (Boolean) -> Unit) {}
fun OutlinedTextField(value: String, onValueChange: (String) -> Unit, modifier: Modifier = Modifier, singleLine: Boolean = false) {}
