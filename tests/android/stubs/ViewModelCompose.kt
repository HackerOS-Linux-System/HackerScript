package androidx.lifecycle.viewmodel.compose
inline fun <reified T : androidx.lifecycle.ViewModel> viewModel(): T = T::class.java.getDeclaredConstructor().newInstance()
