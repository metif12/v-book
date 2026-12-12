# Перечисления

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.red
    println(c)
    match c {
        .red { println('Red!') }
        .green { println('Green!') }
        .blue { println('Blue!') }
    }
}
```
```output
red
Red!
```

## Далее

[Суммирующие типы](ch06-02-sum-types.md)
