# Funzioni come valori

Un tipo funzione si scrive come la sua firma - `fn (int) int` è "una funzione
che prende un `int` e restituisce un `int`":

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

## Funzioni anonime

Un letterale di funzione non ha nome:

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
