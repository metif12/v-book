# Closure'lar

Bir closure, dışarıdaki değişkenleri kullanan bir fonksiyondur. V bunların `fn`'den sonra köşeli parantez içinde listelenmesini ister:

```v
fn main() {
    mut count := 0
    inc := fn [mut count] () int {
        count++
        return count
    }
    println(inc())
    println(inc())
    println(count)
}
```
```output
1
2
0
```

Yakalama bir **kopyadır**. `inc` kendi `count`'una sahiptir ve onu artırır, 1 ve 2 yazdırmasının nedeni budur - `main` içindeki `count` ise hâlâ 0'dır. Yakalamak durumu geri paylaşmaz.

Döndürülen bir closure yakaladığı kopyayı canlı tutar:

```v
fn make(start int) fn () int {
    mut n := start
    return fn [mut n] () int {
        n++
        return n
    }
}

fn main() {
    c := make(10)
    println(c())
    println(c())
}
```
```output
11
12
```
