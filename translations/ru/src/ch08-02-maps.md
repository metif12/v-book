# Словари

```v
fn main() {
    mut ages := {
        'Alice': 30
        'Bob':   25
    }
    ages['Charlie'] = 35
    println(ages)
    println(ages['Alice'])
}
```
```output
{'Alice': 30, 'Bob': 25, 'Charlie': 35}
30
```

## Операции со словарями

```v
fn main() {
    mut m := {'a': 1, 'b': 2}
    m.delete('a')
    println(m)
    println('a' in m)
}
```
```output
{'b': 2}
false
```

## Далее

[Строки](ch08-03-strings.md)
