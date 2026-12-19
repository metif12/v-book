# Array Methods and Sorting

ارےز فنکشنز قبول کرتے ہیں، جو زیادہ تر وہ کام ڈھانپ لیتا ہے جو آپ ورنہ لوپ میں لکھتے:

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

## موازنہ کرنے والے سے ترتیب

`sort()` موازنہ کے قابل عناصر ترتیب دیتا ہے؛ `sort_with_compare` آپ کو فیصلہ کرنے دیتا ہے۔ موازنہ کرنے والا پوائنٹرز وصول کرتا ہے اور منفی، صفر یا مثبت واپس کرتا ہے:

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
