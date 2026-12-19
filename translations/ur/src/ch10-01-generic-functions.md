# Generic Functions

جنرک فنکشن اپنے ٹائپ پیرامیٹرز مربع بریکٹس میں اعلان کرتا ہے:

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

`T` دلیلوں سے استنتاج ہوتا ہے، اس لیے `max(3, 7)` یعنی `max[int]`۔ آپ ٹائپ کا نام
صریحاً بھی دے سکتے ہیں: `max[int](3, 7)`۔
