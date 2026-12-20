# Generische Funktionen

Eine generische Funktion deklariert ihre Typparameter in eckigen Klammern:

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

`T` wird aus den Argumenten abgeleitet, `max(3, 7)` ist also `max[int]`. Sie können den Typ auch explizit nennen: `max[int](3, 7)`.
