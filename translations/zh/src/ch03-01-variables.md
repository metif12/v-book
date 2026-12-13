# 变量与可变性

变量是值的名字。V 默认只给你一种变量：
不可变的那种。如果某个名字稍后应指向新值，你需要用
`mut` 说明。这条唯一的规则——除非标记否则不可变——就是语言
要求的习惯，并由编译器强制执行。

## 基础

`:=` 声明一个变量并赋予它第一个值。类型由该值
推断：

```v
fn main() {
    name := 'V'
    println(name)
}
```
```output
V
```

`name` 是 `string`，因为 `'V'` 是字符串字面量。

## 默认不可变

试图修改它会导致编译错误：

```v ignore
fn main() {
    name := 'V'
    name = 'Go' // error: `name` is immutable, declare it with `mut` to make it mutable
}
```

错误信息会指出变量名和修复方法。加上 `mut`，赋值就
被允许了：

```v
fn main() {
    mut name := 'V'
    name = 'Go'
    println(name)
}
```
```output
Go
```

`mut` 不是类型——`name` 仍然是 `string`。它是一种在编译期检查的
权限，运行时没有任何开销。

## 计数器与复合赋值

```v
fn main() {
    mut count := 0
    count = count + 1
    count++        // the same as count += 1
    count += 10
    println(count)
}
```
```output
12
```

## 声明与赋值不同

`:=` 声明一个名字；`=` 给已经存在的名字赋一个新值。
重复声明同一个名字是错误，V 也不允许内层块
遮蔽外层的名字：

```v ignore
fn main() {
    x := 1
    x := 2 // error: redefinition of `x`
}
```

```v ignore
fn main() {
    x := 1
    if x > 0 {
        x := 2 // error: redefinition of `x`
    }
}
```

换一个名字，或者用 `=` 赋值：

```v
fn main() {
    x := 1
    if x > 0 {
        y := 2
        println(y)
    }
    println(x)
}
```
```output
2
1
```

## 一次声明多个变量

`:=` 和 `=` 都能作用于多个名字，这让交换成为一行代码。每个
将要改变的名字都需要自己的 `mut`：

```v
fn main() {
    mut a, mut b := 1, 2
    println('${a} ${b}')
    a, b = b, a
    println('${a} ${b}')
}
```
```output
1 2
2 1
```

## 丢弃一个值

`_` 是空白标识符：它接收你不需要的值，最常见的是
多个返回值中的一个。

```v
fn min_max(a int, b int) (int, int) {
    if a < b {
        return a, b
    }
    return b, a
}

fn main() {
    _, high := min_max(3, 7)
    println(high)
}
```
```output
7
```

## 推断与显式转换

字面量有默认类型：`42` 是 `int`，`3.14` 是 `f64`，`'hi'` 是
`string`，`true` 是 `bool`。V 从不在它们之间隐式转换——当你
需要另一种类型时，显式转换：

```v
fn main() {
    a := 42        // int
    b := f64(a)    // explicit conversion
    c := int(3.9)  // 3: conversion truncates
    println('${a} ${b} ${c}')
}
```
```output
42 42.0 3
```

`int` 是机器字：64 位构建上是 8 字节，32 位上是 4 字节。关于
每一种基本类型，请参见[数据类型](ch03-02-data-types.md)。

## 常量

`const` 为编译期固定的值命名。常量在函数外部声明，
且永远不可变：

```v
const max_players = 8
const greeting = 'hello'

fn main() {
    println('${greeting}, up to ${max_players} players')
}
```
```output
hello, up to 8 players
```

## 深入：变量里装的是什么

赋值对两类类型的行为不同：

- **值类型** - `int`、`f64`、`bool`、`rune`、结构体、定长数组：
  `b := a` 复制值。修改 `b` 不会改变 `a`。
- **类引用类型** - `string`、数组、映射、channel：变量是一个
  指向共享数据的小头部。`b := a` 复制头部而不是数据，
  所以两个名字看到同一个缓冲区。要得到独立副本，
  请使用 `.clone()`。

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a          // the same buffer
    b[0] = 99
    println(a)          // [99, 2, 3]
    mut c := a.clone()  // an independent copy
    c[1] = 7
    println(a)          // [99, 2, 3]
    println(c)          // [99, 7, 3]
}
```
```output
[99, 2, 3]
[99, 2, 3]
[99, 7, 3]
```

当数组被传给函数或存进结构体时，这一点很重要。
完整的图景，包括 V 何时复制、何时共享，见
[第 4 章：所有权与内存](ch04-ownership-and-memory.md)。

未使用的变量只会产生警告，但这个警告值得修复——它通常
意味着拼写错误：

```v
fn main() {
    unused := 1
}
```

还有一件事会让来自其他语言的人感到意外：整数
溢出会静默回绕，而不是触发 panic。`i64` 的最大值加一
就是 `i64` 的最小值。

## 常见错误

| 错误 | 编译器会说什么 | 修复方法 |
|---|---|---|
| 给非 `mut` 变量赋值 | `` `x` is immutable, declare it with `mut` to make it mutable `` | 写成 `mut x := ...` |
| 重复声明同一个名字 | `` redefinition of `x` `` | 用 `=` 赋值，或换个新名字 |
| 混用 `int` 和 `f64` | 类型不匹配错误 | 显式转换：`f64(n)` |
| 以为 `:=` 能重新赋值 | `` redefinition of `x` `` | 使用 `=` |

## 练习

1. 声明 `mut score := 10`，加 5，再翻倍，然后打印它。
2. 用一条语句交换两个数字，不借助第三个变量。
3. 预测 `println(int(2.9))` 打印什么，然后验证。

## 下一步

[数据类型](ch03-02-data-types.md)
