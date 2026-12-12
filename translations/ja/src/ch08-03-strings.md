# 文字列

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

## 文字列メソッド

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

## 次へ

[第9章：エラー処理](ch09-error-handling.md)
