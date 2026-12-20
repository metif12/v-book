# توابع به‌عنوان مقدار

نوع تابع مثل امضایش نوشته می‌شود - `fn (int) int` یعنی «تابعی که یک `int` می‌گیرد و یک `int` برمی‌گرداند»:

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

## توابع ناشناس

یک literal تابع نام ندارد:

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
