# Array Methods and Sorting

ऐरे फ़ंक्शन लेते हैं, जो वह ज़्यादातर कवर कर देता है जो आप वरना लूप में लिखते:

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

## कंपैरेटर के साथ सॉर्टिंग

`sort()` तुलना योग्य एलिमेंट्स को क्रम में लगाता है; `sort_with_compare` आपको फ़ैसला करने देता है। कंपैरेटर पॉइंटर्स लेता है और नेगेटिव, ज़ीरो या पॉज़िटिव लौटाता है:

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
