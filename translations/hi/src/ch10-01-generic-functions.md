# Generic Functions

जेनरिक फ़ंक्शन अपने टाइप पैरामीटर्स वर्ग कोष्ठकों में घोषित करता है:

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

`T` आर्ग्युमेंट्स से अनुमानित होता है, इसलिए `max(3, 7)` `max[int]` है। आप टाइप
स्पष्ट रूप से भी लिख सकते हैं: `max[int](3, 7)`।
