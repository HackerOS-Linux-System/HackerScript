package demo

data class User(val name: String, val age: Int)

fun adults(all: List<User>): List<User> {
    return all.filter { it.age >= 18 && it.name.isNotBlank() }
}
