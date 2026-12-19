# Generic Functions

泛型函数在方括号中声明它的类型参数：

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

`T` 从参数中推断，所以 `max(3, 7)` 就是 `max[int]`。你也可以
显式写出类型：`max[int](3, 7)`。
