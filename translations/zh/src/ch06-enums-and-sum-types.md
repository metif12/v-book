# 第 6 章：枚举与和类型

两种用于“固定集合中的某一个”的类型。枚举是固定一组
命名常量中的一个——一种颜色、一个状态、一个方向。和类型是
固定一组*类型*中的一个——一个要么是圆要么是矩形的形状，一个
要么是 int 要么是 string 的值。两者都是受检查的类型，也都自然地
与 V 的模式匹配构造 `match` 搭配。

## 枚举

枚举声明一组变体。每个变体都有一个整数值，而
编译器会检查枚举类型的值是其中之一：

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.blue
    println(c)
    println(int(c))
    match c {
        .red { println('warm') }
        .green { println('cool') }
        .blue { println('cool') }
    }
}
```
```output
blue
2
cool
```

在 `match` 分支内部，`.red` 是 `Color.red` 的简写。枚举还可以
携带显式的值（`ok = 200`）、使用更窄的整数基础类型
（`enum Code as u8`）、通过 `@[flag]` 充当位标志，以及与
`int` 相互转换。所有这些都在[枚举](ch06-01-enums.md)中。

## 和类型

和类型为已有类型的联合命名：

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn main() {
    println(area(Circle{radius: 5.0}))
    println(area(Rectangle{width: 10.0, height: 20.0}))
}
```
```output
78.5
200.0
```

在 `Circle` 分支内部，编译器知道 `s` 是 `Circle`，所以
`s.radius` 是合法的。这种收窄正是关键：match 处理每个
变体，而每个分支看到正确的类型。完整的故事，包括 `is`
检查和 `as` 转换，在[和类型](ch06-02-sum-types.md)中。

## 模式匹配

`match` 把值与分支比较，并运行第一个匹配的分支。它
也是表达式，因此可以产生一个值：

```v
fn describe(x ?int) string {
    if v := x {
        return 'value: ${v}'
    }
    return 'no value'
}

fn main() {
    println(describe(42))
    println(describe(none))
}
```
```output
value: 42
no value
```

`if v := x` 仅在可选值有值时解包它——这是
[模式匹配](ch06-03-pattern-matching.md)涵盖的多种模式形式之一。

## 深入：穷尽性并不统一

对和类型的 match 必须覆盖每个变体，否则编译器会拒绝它。对
枚举的 match *不*以同样的方式检查：漏掉一个变体也能编译，
未匹配的值会落到未定义的结果。始终列出
每个枚举变体，或者加上 `else`。这种不对称很容易被忽略，值得
记住；它在
[模式匹配](ch06-03-pattern-matching.md)中有演示。

## 本章内容

| 页面 | 涵盖内容 |
|---|---|
| [枚举](ch06-01-enums.md) | 变体、值、`from`、标志、底层类型 |
| [和类型](ch06-02-sum-types.md) | 类型联合、`is`、`as`、方法、穷尽性 |
| [模式匹配](ch06-03-pattern-matching.md) | `match` 形式、区间、可选值、通过 `match true` 实现守卫 |
| [结构体、枚举与 match](ch06-04-by-example-structs-and-enums.md) | |

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 对枚举 `match` 没有 `else` 且漏掉变体 | 能编译；未匹配的值产生未定义结果 | 覆盖每个变体或加上 `else` |
| 对和类型 `match` 没有 `else` 且漏掉变体 | `` match must be exhaustive `` | 加上分支，或 `else` |
| 在 `Circle` 分支之外写 `s.radius` | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | 先用 `match` 或 `is` 收窄 |
| 从 int 转换 `Color(2)` | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | 使用 `Color.from(2)` |
| 用可选值对值做 `match` | `` only checks against none `` | 先解包：`if v := x { ... }` |

## 练习

1. 把红绿灯建模为带有 `next()` 方法的枚举，并对它做 match。
2. 定义 `type Expr = int | string` 并写 `describe(e Expr) string`。
3. 写一个漏掉某个变体的枚举 match，然后加上 `else`，并解释差别。

## 下一步

[第 7 章：模块与包](ch07-modules-and-packages.md)
