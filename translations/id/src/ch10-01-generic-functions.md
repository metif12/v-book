# Generic Functions

Fungsi generik mendeklarasikan parameter tipenya di kurung siku:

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

`T` disimpulkan dari argumen, jadi `max(3, 7)` adalah `max[int]`. Anda juga bisa
menyebut tipenya secara eksplisit: `max[int](3, 7)`.
