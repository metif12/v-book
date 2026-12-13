# 枚举

枚举是一种拥有固定命名值集合的类型。它把一组
常量变成一个编译器可以检查的类型，因此接受
`Color` 的函数不会被传入一个工作日。每个变体在底层都有一个整数值，
这让枚举廉价、可哈希且易于转换。

## 声明枚举

```v
enum Direction {
    up
    down
    left
    right
}

fn turn(d Direction) Direction {
    return match d {
        .up { .right }
        .right { .down }
        .down { .left }
        .left { .up }
    }
}

fn main() {
    mut steps := Direction.up
    println(steps)
    steps = turn(steps)
    println(steps)
    println(int(steps))
}
```
```output
up
right
3
```

在 `match` 分支内部，`.up` 表示 `Direction.up`——类型已经
从被匹配的值中得知。当目标类型已知时，这种简写也适用于
赋值（`steps = .left`）。

## 值与转换

默认情况下第一个变体是 `0`，之后每个加一，所以
枚举可以转换为 `int`：

```v
enum HttpStatus {
    ok        = 200
    not_found = 404
    failure   = 500
}

fn main() {
    println(int(HttpStatus.ok))
    println(HttpStatus.not_found)
    println(int(HttpStatus.not_found))
}
```
```output
200
not_found
404
```

在显式值之后，编号从它继续：

```v
enum Code {
    a = -1
    b
    c = 10
    d
}

fn main() {
    println('${int(Code.a)} ${int(Code.b)} ${int(Code.c)} ${int(Code.d)}')
}
```
```output
-1 0 10 11
```

`b` 是 `0`（`-1` 之后的一个），`d` 是 `11`（`10` 之后的一个）。

`E.from(n)` 走另一个方向并返回结果，因为并非每个整数
都是变体：

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.from(1) or {
        println('bad value')
        return
    }
    println(c)
    fallback := Color.from(9) or { Color.red }
    println(fallback)
}
```
```output
green
red
```

对于越界的数字，`from` 会以 `invalid value` 失败。

## `str()` 与自定义名称

`str()` 把变体的标识符作为字符串返回，`println` 会使用它：

```v
enum Theme {
    light
    dark
}

fn main() {
    println(Theme.light)
    println(Theme.dark.str())
}
```
```output
light
dark
```

定义你自己的 `str()` 方法会替换该默认值：

```v
enum Color {
    red
    green
    blue
}

fn (c Color) str() string {
    return match c {
        .red { 'RED' }
        .green { 'GREEN' }
        .blue { 'BLUE' }
    }
}

fn main() {
    println(Color.red)
    println('${Color.green}')
}
```
```output
RED
GREEN
```

## 底层整数类型

默认底层类型是 `int`。`as` 选择更窄的类型，从而
缩小值的尺寸：

```v
enum Small as u8 {
    a
    b
    c
}

fn main() {
    println(sizeof(Small))
    println(int(Small.c))
    println(Small.b)
}
```
```output
1
2
b
```

## 标志枚举

`@[flag]` 让变体成为位标志——值为 `1`、`2`、`4`……——从而可以
用 `|` 组合，用 `&` 或 `.has()` 测试：

```v
@[flag]
enum Permission {
    read
    write
    exec
}

fn main() {
    p := Permission.read | Permission.exec
    println(p)
    println(p.has(.read))
    println(p.has(.write))
    println(int(p))
}
```
```output
Permission{.read | .exec}
true
false
5
```

标志非常适合以单个整数传递的选项集。

## 枚举作为映射键

枚举可哈希，所以很适合做映射键——一张状态表，或
每个选项的标签：

```v
enum Theme {
    light
    dark
}

fn main() {
    labels := {
        Theme.light: 'Light'
        Theme.dark:  'Dark'
    }
    println(labels[Theme.dark])
    println(labels[Theme.light])
}
```
```output
Dark
Light
```

## 深入

### 值必须唯一

两个变体拥有相同的值是编译错误：

```v ignore
enum Dup {
    x = 1
    y = 1 // error: enum value `1` already exists
}
```

当重复是刻意的时候，编译器会建议 `@[_allow_multiple_values]`——
例如同一状态的别名——但要少用，因为
`str()` 和 `from()` 只能命名重复项中的一个。

### 只定义了相等比较

`==` 和 `!=` 可用于枚举；比较大小不行：

```v ignore
enum Color {
    red
    green
}

fn main() {
    println(Color.red < Color.green) // error: only `==` and `!=` are defined on `enum`
}
```

需要比较或做算术时，用 `int()` 转换。

### 把整数转换为枚举是不安全的

`E.from(n)` 是受检查的；裸转换不是，V 要求你明确说明：

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := unsafe { Color(2) }
    println(c)
}
```
```output
blue
```

### 枚举的 match 不检查穷尽性

与和类型的 match 不同，枚举的 match 不必覆盖每个
变体。如果值没有命中任何分支，结果是未定义的——通常是零
值，有时更糟。始终覆盖每个变体，或加上 `else`。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 两个变体值相同 | `` enum value `1` already exists `` | 给每个唯一值，或用 `@[_allow_multiple_values]` 选择允许 |
| `Color.red < Color.green` | `` only `==` and `!=` are defined on `enum` `` | 比较 `int(a) < int(b)` |
| 不用 `unsafe` 写 `Color(2)` | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | 使用 `Color.from(2)` |
| 对枚举做非穷尽的 `match` | 能编译；未匹配的值产生未定义结果 | 列出每个变体或加上 `else` |
| 期望 `str()` 返回自定义标签 | 除非你覆盖它，否则它返回标识符 | 定义 `fn (e E) str() string` |

## 参考

| 形式 | 含义 |
|---|---|
| `enum E { a b c }` | 值为 `0`、`1`、`2` 的变体 |
| `enum E { a = 10 b }` | 显式值与延续值 |
| `enum E as u8` | 更窄的底层整数类型 |
| `@[flag] enum E` | 位标志：`1`、`2`、`4`…… |
| `E.a` / `.a` | 限定 / 简写变体 |
| `int(e)` | 底层整数 |
| `e.str()` | 变体名，或你的覆盖 |
| `E.from(n)` | 从整数得到 `!E` |
| `unsafe { E(n) }` | 从整数进行的不受检查转换 |

## 练习

1. 把红绿灯建模为带 `next()` 方法的枚举，循环 red、green、yellow。
2. 为星期几写一个枚举，并带有方法 `is_weekend() bool`。
3. 写一个 `@[flag]` 的权限枚举，值为 `read`、`write`、`exec`；组合两个并用 `has()` 分别测试。

## 下一步

[和类型](ch06-02-sum-types.md)
