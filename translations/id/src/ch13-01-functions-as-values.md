# Fungsi sebagai nilai

Tipe fungsi ditulis seperti signature-nya - `fn (int) int` adalah "fungsi yang menerima `int` dan mengembalikan `int`":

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

## Fungsi anonim

Literal fungsi tidak punya nama:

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
