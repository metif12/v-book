# Functions as Values

يُكتب نوع الدالة مثل توقيعها - `fn (int) int` تعني "دالة
تأخذ `int` وتعيد `int`":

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

## الدوال المجهولة

حرفي الدالة بلا اسم:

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
