# Generic Functions

A generic function declares its type parameters in square brackets:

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

`T` is inferred from the arguments, so `max(3, 7)` is `max[int]`. You can also
name the type explicitly: `max[int](3, 7)`.
