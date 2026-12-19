# Array Methods and Sorting

অ্যারে ফাংশন গ্রহণ করে, যা অন্যথায় লুপে লিখতেন তার বেশিরভাগ ঢেকে দেয়:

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

## Comparator দিয়ে সাজানো

`sort()` তুলনাযোগ্য এলিমেন্ট সাজায়; `sort_with_compare` আপনি ঠিক করুন। Comparator pointer পায় আর ঋণাত্মক, শূন্য বা ধনাত্মক ফেরত দেয়:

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
