# Değer olarak fonksiyonlar

Bir fonksiyon tipi imzası gibi yazılır - `fn (int) int`, "bir `int` alıp bir `int` döndüren fonksiyon" demektir:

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

## Anonim fonksiyonlar

Bir fonksiyon sabitinin adı yoktur:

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
