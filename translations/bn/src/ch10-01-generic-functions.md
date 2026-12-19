# Generic Functions

জেনেরিক ফাংশন তার টাইপ প্যারামিটার বর্গাকার বন্ধনীতে ঘোষণা করে:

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

`T` আর্গুমেন্ট থেকে অনুমিত, তাই `max(3, 7)` হল `max[int]`। টাইপ স্পষ্টভাবেও
লিখতে পারেন: `max[int](3, 7)`।
