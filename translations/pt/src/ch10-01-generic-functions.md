# Generic Functions

Uma função genérica declara seus parâmetros de tipo entre colchetes:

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

`T` é inferido a partir dos argumentos, então `max(3, 7)` é `max[int]`. Você também pode
nomear o tipo explicitamente: `max[int](3, 7)`.
