package android.widget
import android.app.Activity
import android.view.View
open class ViewGroup(a: Activity) : View(a) {
    private val kids = ArrayList<View>()
    fun addView(v: View) { kids.add(v) }
    fun removeAllViews() { kids.clear() }
    fun getChildCount() = kids.size
    fun getChildAt(i: Int) = kids[i]
}
class LinearLayout(a: Activity) : ViewGroup(a) { fun setOrientation(o: Int) {} }
class ScrollView(a: Activity) : ViewGroup(a)
open class TextView(a: Activity) : View(a) {
    private var s: CharSequence = ""
    fun setText(t: CharSequence) { s = t }
    fun getText(): CharSequence = s
}
class EditText(a: Activity) : TextView(a) { fun setHint(h: CharSequence) {}; fun setMinEms(n: Int) {} }
class Button(a: Activity) : TextView(a)
class CheckBox(a: Activity) : TextView(a) { private var on = false; fun setChecked(b: Boolean) { on = b }; fun isChecked() = on }
class ImageView(a: Activity) : View(a) { fun setImageBitmap(b: android.graphics.Bitmap?) {} }
