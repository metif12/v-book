# Fonctions génériques

Une fonction générique déclare ses paramètres de type entre crochets :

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

`T` est inféré à partir des arguments, donc `max(3, 7)` est `max[int]`. Vous pouvez aussi nommer le type explicitement : `max[int](3, 7)`.
