# Funzioni generiche

Una funzione generica dichiara i suoi parametri di tipo tra parentesi quadre:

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

`T` viene inferito dagli argomenti, quindi `max(3, 7)` è `max[int]`. Puoi anche
nominare il tipo esplicitamente: `max[int](3, 7)`.
