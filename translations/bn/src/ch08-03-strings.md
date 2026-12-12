# স্ট্রিং

```v
fn main() {
    s := 'Hello, World!'
    println(s.len)
    println(s[0])
    println(s.contains('World'))
    println(s.to_upper())
}
```
```output
13
72
true
HELLO, WORLD!
```

## স্ট্রিং মেথড

```v
fn main() {
    s := '  hello  '
    println(s.trim_space())
    println(s.split(','))
    println(s.replace('l', 'L'))
}
```
```output
hello
['  hello  ']
  heLLo
```

## পরবর্তী

[অধ্যায় 9: এরর হ্যান্ডলিং](ch09-error-handling.md)
