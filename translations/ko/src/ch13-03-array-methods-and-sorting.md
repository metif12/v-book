# Array Methods and Sorting

배열은 함수를 받아들여, 원래 루프로 썼을 대부분을 덮습니다:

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

## 비교자로 정렬하기

`sort()`는 비교 가능한 원소를 정렬하고, `sort_with_compare`는 여러분이 결정하게 합니다. 비교자는 포인터를 받아 음수, 0, 양수를 반환합니다:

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
