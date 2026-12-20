# Closures

Una closure es una función que usa variables de fuera. V exige listarlas entre corchetes después de `fn`:

```v
fn main() {
    mut count := 0
    inc := fn [mut count] () int {
        count++
        return count
    }
    println(inc())
    println(inc())
    println(count)
}
```
```output
1
2
0
```

La captura es una **copia**. `inc` posee su propio `count` y lo incrementa, por eso imprime 1 y 2 - mientras `count` en `main` sigue en 0. Capturar no comparte estado de vuelta.

Una closure que se devuelve mantiene viva su copia capturada:

```v
fn make(start int) fn () int {
    mut n := start
    return fn [mut n] () int {
        n++
        return n
    }
}

fn main() {
    c := make(10)
    println(c())
    println(c())
}
```
```output
11
12
```
