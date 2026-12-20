# 模式匹配

`match` 是 V 的多路分支。它把一个值与一列模式比较，
运行第一个匹配的分支，而且——与许多语言中的 `switch` 不同——
它是表达式，所以整个构造可以产生一个值。
它适用于数字、字符串、rune、枚举、可选值和和类型，这使它
成为[第 6 章](ch06-enums-and-sum-types.md)的自然搭档。

## 基础

每个分支是一个模式，后跟一个块。`else` 捕获没有模式
匹配的值：

```v
fn grade(n int) string {
    return match n {
        0, 1, 2 { 'low' }
        3...5 { 'mid' }
        6...100 { 'high' }
        else { 'other' }
    }
}

fn main() {
    for n in [0, 4, 6, 101] {
        println('${n}: ${grade(n)}')
    }
}
```
```output
0: low
4: mid
6: high
101: other
```

逗号为一个分支列出多个值，`a...b` 是包含端点的区间：
`3...5` 匹配 `3`、`4` 和 `5`。`else` 分支捕获模式
未覆盖的值——没有它，未匹配的 `int` 会静默产生零
值。

同样的形式也适用于字符串，并且匹配分支的最终表达式
就是整个 `match` 的值：

```v
fn shell(os_name string) string {
    return match os_name {
        'windows' { 'PowerShell' }
        'linux' { 'bash' }
        else { 'unknown' }
    }
}

fn main() {
    println(shell('windows'))
    println(shell('linux'))
    println(shell('plan9'))
}
```
```output
PowerShell
bash
unknown
```

## 对条件进行匹配

匹配 `true` 会把 `match` 变成 `if - else if - else` 链：

```v
fn size(n int) string {
    return match true {
        n > 10 { 'big' }
        n > 3 { 'medium' }
        else { 'small' }
    }
}

fn main() {
    println(size(20))
    println(size(5))
    println(size(1))
}
```
```output
big
medium
small
```

这是编写带守卫分支的惯用方式——每个分支一个条件，
按优先级排列。

## 枚举

对于枚举，`.variant` 是 `Enum.variant` 的简写，分支读起来
像状态机：

```v
enum Direction {
    north
    south
    east
    west
}

fn turn(d Direction) string {
    return match d {
        .north { 'turning north' }
        .south { 'turning south' }
        .east { 'turning east' }
        .west { 'turning west' }
    }
}

fn main() {
    println(turn(.north))
    println(turn(.west))
}
```
```output
turning north
turning west
```

## 和类型

匹配和类型时写出变体类型名。在分支内部，值被
收窄为该类型：

```v
type Shape = Circle | Rect

struct Circle {
    radius f64
}

struct Rect {
    w f64
    h f64
}

fn area(s Shape) f64 {
    return match s {
        Circle {
            c := s
            3.14 * c.radius * c.radius
        }
        Rect { s.w * s.h }
    }
}

fn main() {
    println(area(Circle{radius: 2.0}))
    println(area(Rect{w: 2.0, h: 3.0}))
}
```
```output
12.56
6.0
```

这里没有 `else`，而编译器强制每个变体都被
覆盖：缺少分支是错误，多余的 `else` 也是
错误。

## 可选值

可选值对 `none` 进行匹配；其他一切都进入 `else`：

```v
fn maybe(n int) ?int {
    if n > 0 {
        return n
    }
    return none
}

fn main() {
    o := maybe(3)
    match o {
        none { println('none') }
        else { println('some value') }
    }
    if v := maybe(5) {
        println('unwrapped ${v}')
    } else {
        println('none')
    }
}
```
```output
some value
unwrapped 5
```

在 `else` 分支内部，`o` 仍然是 `?int`——要使用这个值，请用
`if v := o { ... }` 或 `or` 解包它。

## 深入

### 区间是包含端点的，并使用三个点

`1...5` 匹配 `1` 到 `5`。排他形式 `1..5` 会被拒绝：

```v ignore
fn main() {
    n := 3
    println(match n {
        1..5 { 'in' } // error: match only supports inclusive (`...`) ranges
        else { 'out' }
    })
}
```

区间作用于 `int` 和 `rune`（以及这些类型的常量）：

```v
fn classify(c rune) string {
    return match c {
        `a`...`z` { 'lower' }
        `A`...`Z` { 'upper' }
        `0`...`9` { 'digit' }
        else { 'other' }
    }
}

fn main() {
    for c in [`q`, `Q`, `5`, `!`] {
        println('${c} ${classify(c)}')
    }
}
```
```output
q lower
Q upper
5 digit
! other
```

### 枚举的 match 不检查，和类型的 match 检查

即使缺少一个变体，对枚举的 `match` 也能编译。如果该变体
在运行时出现，表达式会产生未定义的结果——一次运行中是空
字符串，另一次运行中可能是崩溃。始终列出每个变体或加上
`else`。

对和类型的 `match` 在编译期检查，所以来自枚举的安全习惯
在那里不必要——而且一旦全部覆盖，`else` 是被禁止的。

### 数组按内容匹配

模式可以是数组，它会逐元素比较：

```v
fn main() {
    a := [1, 2]
    b := [1, 2]
    match a {
        b { println('same contents') }
        else { println('different') }
    }
    match [1, 2] {
        [1, 3] { println('wrong') }
        [1, 2] { println('right') }
        else { println('else') }
    }
}
```
```output
same contents
right
```

### 什么不能作为模式

- 结构体字面量：`Point{x: 1, y: 2}` 在 match 分支中是语法错误。
  改为匹配字段，或使用 `if`。
- 可选值内部的值：`match o { 5 { ... } }` 会被拒绝，错误为
  `` match expression with Option type only checks against `none` ``。请先解包。
- 结果的 `ok` / `err` 分支：V 没有这样的模式。用
  `or { ... }` 或 `!` 处理 `!T`。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 分支中写 `1..5` | `` match only supports inclusive (`...`) ranges `` | 写成 `1...5` |
| 缺少枚举变体且没有 `else` | 能编译；运行时未定义结果 | 覆盖每个变体或加上 `else` |
| 缺少和类型变体 | `` match must be exhaustive `` | 加上分支 |
| 穷尽的和类型 match 上写 `else` | `` match expression is exhaustive, `else` is unnecessary `` | 去掉 `else` |
| 用可选值对值做匹配 | `` only checks against `none` `` | 用 `if v := o` 解包 |
| match 中写 `ok` / `err` | `` undefined ident: `ok` `` | 使用 `or { ... }` 或 `!` |
| 把 `Point{x: 1}` 作为模式 | `` invalid expression: unexpected token `{` `` | 匹配 `p.x`，或使用 `if` |

## 参考

| 模式 | 匹配 |
|---|---|
| `5` | 一个确切的值 |
| `1, 2` | 多个值中的任意一个 |
| `1...5` | 包含端点的区间 |
| `'text'` | 一个字符串 |
| `.variant` | 一个枚举变体 |
| `Type { ... }` | 一个和类型变体，并收窄 |
| `none` | 一个空的可选值 |
| `else` | 上面都未匹配的内容 |
| `match true { cond { ... } }` | 布尔条件 |

## 练习

1. 用区间写 `fn season(month int) string`，并为无效月份加上 `else`。
2. 匹配 `?string`：空的情况打印 `none`，否则解包值。
3. 用 `Square` 变体扩展 `Shape`，并在 `area` 和一个没有 `else` 的新 `match` 中处理它。

## 下一步

[结构体、枚举与 match](ch06-04-by-example-structs-and-enums.md)
