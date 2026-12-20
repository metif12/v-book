# Функции как значения

Тип функции записывается как её сигнатура - `fn (int) int` означает «функция,
принимающая `int` и возвращающая `int`»:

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

## Анонимные функции

Литерал функции не имеет имени:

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
