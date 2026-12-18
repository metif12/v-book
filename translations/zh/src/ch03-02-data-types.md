# 数据类型

V 是静态类型的：每个值都有一个编译器在程序运行前就已知的类型。类型决定
变量能装下什么、一个运算意味着什么，
以及哪些错误会在编译期而不是在生产环境中被抓住。

## 基本类型

| 类型 | 大小（字节） | 范围或含义 |
|---|---|---|
| `i8` | 1 | -128 到 127 |
| `i16` | 2 | -32,768 到 32,767 |
| `i32` | 4 | -2^31 到 2^31-1 |
| `i64` | 8 | -2^63 到 2^63-1 |
| `int` | 平台字长 | 64 位上是 8 字节，32 位上是 4 字节 |
| `u8` | 1 | 0 到 255 |
| `u16` | 2 | 0 到 65,535 |
| `u32` | 4 | 0 到 2^32-1 |
| `u64` | 8 | 0 到 2^64-1 |
| `f32` | 4 | 32 位浮点数 |
| `f64` | 8 | 64 位浮点数 |
| `bool` | 1 | `true` 或 `false` |
| `rune` | 4 | 一个 Unicode 码点（`u32`） |
| `string` | 头部 | UTF-8 文本 |

128 位整数还有 `i128` 和 `u128`。

较早的 V 代码使用 `byte`；它已被移除。请写 `u8`。

`isize` 和 `usize` 是 `int` 和 `uint` 的旧名称；当前的 V 已弃用它们。
记住 `int` 是目标平台的指针宽度——当大小不能依赖目标平台时，
请使用 `i64`/`i32`（或 `u64`/`u32`）。

## 整数

```v
fn main() {
    small := i8(127)
    big := i64(9000000000)
    unsigned := u8(255)
    println('${small} ${big} ${unsigned}')
}
```
```output
127 9000000000 255
```

单独的字面量是 `int`。需要其他宽度时用 `T(value)`
转换：

```v
fn main() {
    n := 42
    wide := i64(n)
    narrow := u8(255)
    println('${n} ${wide} ${narrow}')
}
```
```output
42 42 255
```

## 整数运算

整数之间的 `/` 会丢弃余数；`%` 把它还回来：

```v
fn main() {
    println(7 / 2)
    println(7 % 2)
}
```
```output
3
1
```

溢出会静默回绕——不会 panic：

```v
fn main() {
    x := i64(9223372036854775807)
    println(x + 1)
}
```
```output
-9223372036854775808
```

这就是 `i64` 的最小值。对可能增长的值做算术之前，
先检查你的范围。

## 浮点数

`f64` 是默认的浮点类型；`f32` 用一半的内存换取更低的精度。

```v
fn main() {
    pi := 3.14159
    radius := 2.0
    println(pi * radius * radius)
    println(f64(1) / 3)
}
```
```output
12.56636
0.3333333333333333
```

浮点数是近似值——永远不要用 `==` 比较两个浮点数。

## 布尔值

```v
fn main() {
    ready := true
    println(!ready)
    println(ready && false)
    println(ready || false)
}
```
```output
false
false
true
```

`&&` 和 `||` 会短路：当左侧已经决定结果时，
右侧不会被求值。

## 字符串

`string` 是 UTF-8 字节序列。它不可变，并且知道自己的
长度：

```v
fn main() {
    s := 'héllo'
    println(s.len)      // bytes, not characters
    println(s[0])       // 104: indexing gives a byte (u8)
    println(s.runes())  // the code points
}
```
```output
6
104
[`h`, `é`, `l`, `l`, `o`]
```

`é` 是一个字符但占两个字节，这就是为什么 `len` 是 6，而 `runes()` 有
5 个条目。当你关心字符时，使用 `.runes()`。

用 `+` 拼接字符串，当变量是 `mut` 时用 `+=` 追加：

```v
fn main() {
    name := 'V'
    mut s := 'hello, ' + name
    s += '!'
    println(s)
    println('1 + 1 = ${1 + 1}')
}
```
```output
hello, V!
1 + 1 = 2
```

`${...}` 插值在单引号字符串中有效，并且可以运行任何
表达式。

## Rune

`rune` 是一个 Unicode 码点，用反引号书写：

```v
fn main() {
    r := `A`
    println(r)
    println(int(r))
}
```
```output
A
65
```

## 转换总是显式的

V 从不在你背后转换类型：

```v ignore
fn main() {
    a := 1
    b := 2.0
    println(a + b) // does not compile: int and f64 do not mix
}
```

写出你想要的转换：

```v
fn main() {
    println(int(3.9))   // 3: truncates
    println(f64(7) / 2) // 3.5
    println(u8(200))
}
```
```output
3
3.5
200
```

## 复合类型

基本类型是叶子；后面的章节会加入容器：
[数组、映射和字符串](ch08-collections.md)、[结构体](ch05-structs.md)、
[枚举与和类型](ch06-enums-and-sum-types.md)。

```v
fn main() {
    numbers := [1, 2, 3]
    println(numbers)
}
```
```output
[1, 2, 3]
```

## 深入：大小

`sizeof(T)` 是编译期常量。当类型的大小对内存有意义，
或需要与 C 交互时，它很有用：

```v
fn main() {
    println(sizeof(int))
    println(sizeof(i64))
    println(sizeof(bool))
    println(sizeof(rune))
}
```
```output
8
8
1
4
```

`int` 跟随平台字长，所以这里是 8，32 位构建上是 4——
永远不要假设它是 4。`bool` 是一个字节，`rune` 是 4 字节，因为它是 `u32`。

## 常见错误

| 错误 | 原因 | 修复方法 |
|---|---|---|
| 假设 `int` 是 32 位 | 它是平台字长 | 需要恰好 4 字节时使用 `i32` |
| 把 `'é'.len` 当成 1 | `len` 数的是字节 | 字符用 `.runes()` |
| `1 + 2.0` | 没有隐式转换 | `f64(1) + 2.0` |
| 用 `==` 比较浮点数 | 值是近似值 | 用容差比较 |

## 练习

1. 用 `sizeof` 打印每种整数类型的大小。
2. 把 `2.99` 转换为 `int` 并解释结果。
3. 打印 `'naïve'` 的字节长度和 rune 数量。

## 下一步

[函数](ch03-03-functions.md)
