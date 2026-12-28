import android.view.View
import org.example.ui.MainActivity
import android.widget.*
fun all(v: View): List<View> = listOf(v) + if (v is ViewGroup) (0 until v.getChildCount()).flatMap { all(v.getChildAt(it)) } else emptyList()
fun main() {
    val p = MainActivity(); p.onCreate(null)
    fun find(t: String) = all(p.content!!).filterIsInstance<TextView>().firstOrNull { it.getText().toString() == t }
    all(p.content!!).filterIsInstance<EditText>().first().setText("mleko")
    find("Dodaj")!!.click!!.invoke()
    all(p.content!!).filterIsInstance<TextView>().last { it.getText().toString() == "mleko" }.click!!.invoke()
    find("O programie")!!.click!!.invoke()
    println(if (find("HackerScript") != null) "ekran about" else "BRAK")
    find("Wroc")!!.click!!.invoke()
    println(if (find("Dodaj") != null) "powrot" else "BRAK")
}
