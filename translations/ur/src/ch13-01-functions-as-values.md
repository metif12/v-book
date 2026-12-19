# Functions as Values

فنکشن ٹائپ اس کے سگنیچر کی طرح لکھی جاتی ہے - `fn (int) int` یعنی "ایک فنکشن جو
`int` لیتا ہے اور `int` واپس کرتا ہے":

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

## گمنام فنکشنز

فنکشن لٹرل کا کوئی نام نہیں ہوتا:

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
