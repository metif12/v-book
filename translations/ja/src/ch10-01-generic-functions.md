# Generic Functions

ジェネリック関数は型パラメータを角括弧で宣言します：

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

`T`は引数から推論されるので、`max(3, 7)`は`max[int]`です。型を明示的に名指すこともできます：`max[int](3, 7)`。
