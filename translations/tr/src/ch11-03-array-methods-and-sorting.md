# Dizi metotları ve sıralama

Diziler fonksiyon kabul eder, bu da normalde bir döngü olarak yazacağınız şeylerin çoğunu kapsar:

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

## Bir karşılaştırıcıyla sıralama

`sort()` karşılaştırılabilir öğeleri sıralar; `sort_with_compare` kararı size bırakır. Karşılaştırıcı pointer'lar alır ve negatif, sıfır ya da pozitif döndürür:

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
