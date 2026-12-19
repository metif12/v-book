# Array Methods and Sorting

المصفوفات تقبل دوال، وهذا يغطي معظم ما كنت ستكتبه كحلقة:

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

## الترتيب بمقارن

`sort()` يرتب العناصر القابلة للمقارنة؛ و`sort_with_compare` يتيح لك القرار. المقارن يستقبل مؤشرات ويعيد سالباً أو صفراً أو موجباً:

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
