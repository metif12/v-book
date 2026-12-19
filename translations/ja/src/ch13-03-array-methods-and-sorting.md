# Array Methods and Sorting

配列は関数を受け取れ、そうでなければループで書くことのほとんどをカバーできます：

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

## 比較関数でソートする

`sort()`は比較可能な要素を並べますが、`sort_with_compare`はあなたに決めさせます。比較関数はポインタを受け取り、負、ゼロ、正を返します：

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
