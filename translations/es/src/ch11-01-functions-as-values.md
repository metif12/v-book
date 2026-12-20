# Funciones como valores

Un tipo función se escribe como su firma - `fn (int) int` es "una función que toma un `int` y devuelve un `int`":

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

## Funciones anónimas

Un literal de función no tiene nombre:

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
