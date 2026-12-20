# Generic fonksiyonlar

Bir generic fonksiyon tip parametrelerini köşeli parantez içinde bildirir:

```v
fn max[T](a T, b T) T {
    return if a > b { a } else { b }
}

fn main() {
    println(max(3, 7))
    println(max(3.14, 2.71))
    println(max('apple', 'pear'))
    println(max[int](3, 7))
}
```
```output
7
3.14
pear
7
```

`T` argümanlardan çıkarılır, yani `max(3, 7)` bir `max[int]`'tir. Tipi açıkça da adlandırabilirsiniz: `max[int](3, 7)`.
