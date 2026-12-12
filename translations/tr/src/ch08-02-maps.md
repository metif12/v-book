# Haritalar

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

## Harita işlemleri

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

## Sonraki

[String'ler](ch08-03-strings.md)
