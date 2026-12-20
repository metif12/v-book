# Funktionen als Werte

Ein Funktionstyp wird wie seine Signatur geschrieben - `fn (int) int` ist „eine Funktion, die ein `int` nimmt und ein `int` zurückgibt":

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

## Anonyme Funktionen

Ein Funktionsliteral hat keinen Namen:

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
