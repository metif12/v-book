# Funciones genéricas

Una función genérica declara sus parámetros de tipo entre corchetes:

```v
fn max[T](a T, b T) T {
    return if a > b { a } else { b }
}

fn main() {
    println(max(3, 7))
    println(max(3.14, 2.71))
    println(max('apple', 'pear'))
    println(max[int](3, 7))
}
```
```output
7
3.14
pear
7
```

`T` se infiere de los argumentos, así que `max(3, 7)` es `max[int]`. También puedes nombrar el tipo explícitamente: `max[int](3, 7)`.
