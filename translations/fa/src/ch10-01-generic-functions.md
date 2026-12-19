# توابع generic

یک تابع ژنریک پارامترهای نوعش را در براکت مربع اعلان می‌کند:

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

`T` از آرگومان‌ها استنتاج می‌شود، بنابراین `max(3, 7)` همان `max[int]` است. می‌توانید نوع را صریح هم نام ببرید: `max[int](3, 7)`.
