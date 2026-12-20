# متدهای array و مرتب‌سازی

آرایه‌ها توابع می‌پذیرند، که بیشتر آنچه در غیر این صورت به صورت حلقه می‌نوشتید را پوشش می‌دهد:

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    doubled := nums.map(fn (x int) int {
        return x * 2
    })
    println(doubled)
    evens := nums.filter(fn (x int) bool {
        return x % 2 == 0
    })
    println(evens)
    println(nums.any(fn (x int) bool {
        return x > 4
    }))
    println(nums.all(fn (x int) bool {
        return x > 0
    }))
}
```
```output
[2, 4, 6, 8, 10]
[2, 4]
true
true
```

## مرتب‌سازی با یک مقایسه‌گر

`sort()` عناصر قابل مقایسه را مرتب می‌کند؛ `sort_with_compare` تصمیم را به شما می‌سپارد. مقایسه‌گر اشاره‌گرها را می‌گیرد و منفی، صفر یا مثبت برمی‌گرداند:

```v
fn main() {
    mut nums := [3, 1, 2]
    nums.sort()
    println(nums)
    nums.sort_with_compare(fn (a &int, b &int) int {
        return *b - *a
    })
    println(nums)
}
```
```output
[1, 2, 3]
[3, 2, 1]
```
