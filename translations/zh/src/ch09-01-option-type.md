# Option 类型

option 是一个可能缺失的值：`?T` 要么是 `T`，要么是 `none`。V 没有
`null`，所以“这里什么都没有”是一个编译器强迫你处理的类型。
未命中的映射查找或一无所获的搜索都会返回 option。

## 基础

返回 `?T` 的函数要么返回一个值，要么返回 `none`：

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { -1 })
    println(half(7) or { -1 })
    println(half(10))
}
```
```output
5
-1
Option(5)
```

`or` 块只在结果是 `none` 时运行，它的最后一个表达式是
回退值。直接打印 option 会显示它的包装：`Option(5)`。

## 创建 option

任何表达式都可以通过转换变成 option，而且一些标准
操作本身就返回 option——例如映射查找：

```v
fn main() {
    a := ?int(42)
    b := ?int(none)
    println(a or { 0 })
    println(b or { 8080 })
    m := {
        'v': 1
    }
    println(m['v'] or { 0 })
    println(m['missing'] or { 0 })
}
```
```output
42
8080
1
0
```

结构体字段也可以是可选的，配置就是这样表达“未设置”的：

```v
struct Config {
mut:
    port ?int
}

fn main() {
    mut c := Config{}
    println(c.port or { 80 })
    c.port = 8080
    println(c.port or { 80 })
    c.port = none
    println(c.port or { 80 })
}
```
```output
80
8080
80
```

## 解包

四种形式覆盖了大部分代码。第一种是默认值：

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { 0 })
    println(half(8) or { panic('no half') })
}
```
```output
5
4
```

第二种会离开函数——`main` 中用 `or { return }`，其他 option
函数中用 `or { return none }`：

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn quarter(n int) ?int {
    h := half(n) or { return none }
    return h / 2
}

fn main() {
    println(quarter(8) or { -1 })
    println(quarter(7) or { -1 })
}
```
```output
2
-1
```

第三种是 `if` 守卫，它只在其成功分支中解包：

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    if x := half(10) {
        println('half is ${x}')
    } else {
        println('no half')
    }
    if x := half(7) {
        println('half is ${x}')
    } else {
        println('no half')
    }
}
```
```output
half is 5
no half
```

第四种用 `?` 把 `none` 传播给调用者：

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

`?` 只允许用在本身返回 option 的函数中。

## 深入

**`or` 必须产生该值类型，或者离开。** `x or { none }` 是编译
错误：该块必须提供一个 `int`，而不是 `none`。想传播时请写
`or { return none }`。

**option 不是布尔值。** 当 `x` 是 `?int` 时，`if x` 会失败，错误为“non-bool
type `?int` used as if condition”。请使用 `if x != none`、`if` 守卫或 `or`。

**`if x != none` 只在分支内部解包。** 在分支外，`x` 又是
option：

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    if x != none {
        println(x + 1)
    }
    println(x)
}
```
```output
6
Option(5)
```

第一行打印 `6`；第二行打印 `Option(5)`，因为检查
并没有改变变量。

**`match` 也不解包。** `none` 分支可以工作，但 `else` 分支
仍然收到 option：

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    match x {
        none { println('none') }
        else { println('some ${x}') }
    }
}
```
```output
some Option(5)
```

它打印 `some Option(5)`。当你想要解包后的值时，优先使用 `or` 或 `if` 守卫。

**Option 按值比较。** `==` 和 `!=` 可用于同类型的两个 option，
也可与 `none` 比较：

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    a := half(10)
    b := half(10)
    c := half(8)
    println(a == b)
    println(a == c)
    println(a == none)
}
```
```output
true
false
false
```

**`?` 和 `!` 不可互换。** `?` 只传播 option；用在
result 调用上已被弃用（“propagating a Result like an Option is
deprecated, use `r(n)!`”）。对 option 调用使用 `!` 是编译错误。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| `f` 返回 `?T` 时写 `x := f()` | 编译错误：调用必须有 `or` 块或 `?` | 加上 `or { ... }` 或传播 |
| `x` 是 `?int` 时写 `if x` | 编译错误：非布尔类型 | `if x != none` 或 `if` 守卫 |
| `or { none }` | 编译错误：该块必须提供 `T` | `or { return none }` |
| 对 option 函数写 `f()!` | 编译错误：`!` 传播 Result | `f()?` 或 `or` |
| 对 result 函数写 `r()?` | 弃用错误 | `r()!` |
| `if x != none` 之后把 `x` 当作 `int` | 它仍然是 option | 把使用留在分支内部 |
| 以为 `match` 的 `else` 会解包 | 它仍然持有 option | 使用 `or` 或守卫 |

## 参考

| 形式 | 含义 |
|---|---|
| `?T` | 一个 `T` 或 `none` |
| `none` | 缺失的值 |
| `?int(x)` | 显式的 option 值 |
| `x or { fallback }` | 解包，或使用回退值 |
| `x or { return none }` | 解包，或传播 |
| `x or { panic('message') }` | 解包，或中止 |
| `x?` | 传播 `none`（调用者返回 `?T`） |
| `if x := f() { } else { }` | 在成功分支中解包 |
| `if x != none { }` | 检查，在分支内解包 |
| `m[key]` | 映射查找，本身就是 option |
| `x == y`、`x == none` | Option 相等比较 |

## 练习

1. 写 `first_even(items []int) ?int`，返回第一个偶数，否则
   `none`。分别用默认值和 `?` 传播调用它。
2. 给一个结构体一个可选字段。用 `or` 读取它，赋值为 `none`，再读
   一次，并解释两次输出。
3. 在 `!int` 函数内部调用一个 `?int` 函数。阅读错误，然后
   用一个返回错误的 `or` 块修复它。

## 下一步

[Result 类型](ch09-02-result-type.md)
