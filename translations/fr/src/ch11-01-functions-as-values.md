# Fonctions comme valeurs

Un type de fonction s'écrit comme sa signature - `fn (int) int` est « une fonction prenant un `int` et renvoyant un `int` » :

```v
fn double(x int) int {
    return x * 2
}

fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn main() {
    println(apply(double, 21))
}
```
```output
42
```

## Fonctions anonymes

Un littéral de fonction n'a pas de nom :

```v
fn main() {
    add := fn (a int, b int) int {
        return a + b
    }
    println(add(2, 3))
}
```
```output
5
```
