# 函数

函数是一段有名字的工作：给它一个名字、它需要的值
（参数）以及它交回的东西（返回类型）。V 有普通函数
和类型上的方法——本页讲普通函数；方法在
[结构体](ch05-structs.md)中。

## 声明与调用

```v
fn add(a int, b int) int {
    return a + b
}

fn main() {
    result := add(2, 3)
    println(result)
}
```
```output
5
```

从左到右读签名：`fn`、名字、以
`name type` 对形式出现的参数，然后是返回类型。`main` 很特殊：它不接受
参数，也不返回任何东西。

## 参数是不可变的

和每个变量一样，参数除非另行声明，否则是只读的：

```v ignore
fn inc(x int) {
    x++ // error: `x` is immutable
}
```

`mut` 只允许用于数组、接口、映射、指针和结构体。
对于数字，改为返回新值：

```v
fn inc(x int) int {
    return x + 1
}

fn main() {
    n := 41
    println(inc(n))
}
```
```output
42
```

当参数是结构体或数组时，`mut` 允许函数修改
调用者的值——这在
[所有权与内存](ch04-ownership-and-memory.md)中讲解。

## 返回值

函数可以不返回、返回一个值或返回多个值：

```v
fn greet(name string) {
    println('Hello, ${name}!')
}

fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    greet('World')
    q, r := divmod(17, 5)
    println('quotient: ${q}, remainder: ${r}')
}
```
```output
Hello, World!
quotient: 3, remainder: 2
```

`(int, int)` 是返回类型的元组。在调用处你可以全部解包，
或用 `_` 丢弃一个：

```v
fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    q, _ := divmod(17, 5)
    println(q)
}
```
```output
3
```

`return` 也会提前结束函数，这通常比嵌套更清晰：

```v
fn sign(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n > 0 {
        return 'positive'
    }
    return 'zero'
}

fn main() {
    println(sign(-5))
    println(sign(0))
    println(sign(3))
}
```
```output
negative
zero
positive
```

## 可变参数函数

写成 `...T` 的参数接受任意数量的 `T` 类型实参，并以
数组形式绑定：

```v
fn sum(nums ...int) int {
    mut total := 0
    for n in nums {
        total += n
    }
    return total
}

fn main() {
    println(sum(1, 2, 3))
    println(sum(10, 20))
}
```
```output
6
30
```

## 函数会被提升

函数可以在声明它的那一行之前被调用：

```v
fn main() {
    println(add(2, 3))
}

fn add(a int, b int) int {
    return a + b
}
```
```output
5
```

## 函数作为值

函数的类型写作 `fn (int) int`——括号中的参数，然后是
返回类型。这让函数可以像其他值一样传递：

```v
fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn double(x int) int {
    return x * 2
}

fn main() {
    println(apply(double, 21))
    square := fn (x int) int {
        return x * x
    }
    println(apply(square, 7))
}
```
```output
42
49
```

用 `fn (...) { ... }` 书写的匿名函数在
[函数式特性](ch13-functional-features.md)中有更深入的讲解。

## 递归

函数可以调用自身；基准情况让它停下：

```v
fn fact(n int) int {
    if n <= 1 {
        return 1
    }
    return n * fact(n - 1)
}

fn main() {
    println(fact(5))
}
```
```output
120
```

## 可能失败的函数

返回类型 `?T` 表示“一个值或什么都没有”，`!T` 表示“一个值或一个
错误”。调用者在用这个值之前必须处理失败：

```v ignore
fn parse_port(s string) !int {
    n := s.int()
    if n < 1 || n > 65535 {
        return error('not a port: ${s}')
    }
    return n
}
```

这是[错误处理](ch09-error-handling.md)的主题。

## 深入

- 函数没有默认参数值，V 也没有重载：每个
  名字只声明一次。
- 函数内部声明的一切都是它的局部内容；除了通过返回值（或
  `mut` 参数），没有任何东西会泄漏出去。
- `@[inline]` 请求编译器内联一个小函数——用于
  热路径的提示，在[性能](ch22-performance-and-benchmarking.md)中讲解。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 在 `int` 参数上使用 `mut` | 编译错误：可变参数只允许用于数组、接口、映射、指针、结构体或其别名 | 返回新值 |
| 修改参数 | 编译错误：它是不可变的 | 把它声明为 `mut`（结构体/数组）或返回值 |
| 忘记返回类型 | 函数无法返回值 | 在参数后加上 `int`、`string` 等 |
| 两个同名函数 | 编译错误 | 重命名其中一个 |

## 练习

1. 不使用内置函数，写一个 `max(a int, b int) int`。
2. 写 `count_vowels(s string) int`，然后对 `'naïve'` 打印它。
3. 写一个递归的 `fib(n int) int`，并把 `fib(10)` 与迭代版本比较。

## 下一步

[注释](ch03-04-comments.md)
