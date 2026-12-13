# Result 类型

result 是一个可能携带失败的值：`!T` 要么是 `T`，要么是一个错误。
与异常不同，错误是返回给调用者的普通值，所以
没有任何东西展开调用栈，也没有任何东西被抛过你的代码。编译器
强迫你正视它。

## 基础

返回 `!T` 的函数要么返回一个值，要么返回一个错误：

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('42') or {
        println('Failed to parse')
        return
    }
    println(n)
}
```
```output
42
```

`or` 块在失败时运行。这里失败分支打印并返回，所以
成功路径可以直接使用 `n`。

## 错误值

在 `or` 块内部，失败以 `err` 的形式提供，它是一个带消息和
数字代码的 `IError`：

```v
fn fail() !int {
    return error_with_code('quota exceeded', 429)
}

fn main() {
    fail() or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
429: quota exceeded
```

`error('message')` 创建一个代码为 0 的错误；`error_with_code` 设置两者。
来自标准库的错误通常也带有代码——例如缺失文件的 `os` 错误
代码是 2。

一个真实的失败路径，带有解析器产生的消息：

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('4x') or {
        println('Failed to parse: ${err.msg()}')
        -1
    }
    println(n)
}
```
```output
Failed to parse: strconv.atoi: parsing "4x": invalid radix 10 character
-1
```

## 处理失败

`or` 块可以产生回退值：

```v
import strconv

fn parse(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    println(parse('7') or { 0 })
    println(parse('x') or { -1 })
    x := parse('8') or { panic(err) }
    println(x)
}
```
```output
7
-1
8
```

它也可以离开函数：`or { return err }` 原样转发失败，
`or { panic(err) }` 则中止。

`if` 守卫在成功时解包，它的 `else` 分支拥有 `err`：

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn main() {
    if age := check_age(30) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
    if age := check_age(-1) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 30
bad: age cannot be negative
```

## 传播

调用后的 `!` 会把错误返回给你的调用者：

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age)!
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    println(enter(-1) or { 'denied' })
}
```
```output
welcome, 30
denied
```

`or { return err }` 显式地做同样的事，当你在中间需要
运行代码时，这是惯用写法：

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age) or { return err }
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    enter(-1) or { println('top: ${err.msg()}') }
}
```
```output
welcome, 30
top: age cannot be negative
```

## 深入

**result 可以不携带值。** 单独的 `!` 表示“可能失败，成功时没有
值”——校验或写入的形状：

```v
fn check(ok bool) ! {
    if !ok {
        return error('check failed')
    }
}

fn main() {
    check(true) or { println('unreachable') }
    check(false) or { println('caught ${err.msg()}') }
}
```
```output
caught check failed
```

**result 可以携带多个值。** `!(int, int)` 是一对值或一个错误，
而 `or` 提供一对值：

```v
fn pair(s string) !(int, int) {
    parts := s.split('-')
    if parts.len != 2 {
        return error('need two parts')
    }
    return parts[0].int(), parts[1].int()
}

fn main() {
    a, b := pair('3-4') or { 0, 0 }
    println('${a} ${b}')
    c, d := pair('bad') or { -1, -1 }
    println('${c} ${d}')
}
```
```output
3 4
-1 -1
```

**`main` 不能返回 result。** `fn main() !` 是编译错误：`main`
不能返回值。请在 `main` 内部处理失败。

**`?` 和 `!` 不可互换。** 对 result 调用使用 `?` 已
弃用——编译器会说“propagating a Result like an Option is
deprecated, use `r(n)!`”。对 option 调用使用 `!` 是编译错误（“to
propagate a Result, the call must also return a Result type”）。

**Channel 可以在关闭时报告失败。** `ch.close(error('...'))` 把一个
错误存进 channel；缓冲区排空后，从它读取会运行 `or`
块，该错误位于 `err`：

```v
fn main() {
    ch := chan int{cap: 1}
    ch <- 7
    ch.close(error('producer stopped'))
    println(<-ch or { -1 })
    x := <-ch or {
        println('err: ${err.msg()}')
        -2
    }
    println(x)
}
```
```output
7
err: producer stopped
-2
```

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| `f` 返回 `!T` 时写 `x := f()` | 编译错误：调用必须有 `or` 块或 `!` | 加上 `or { ... }` 或 `!` |
| 把 result 作为语句丢弃 | 警告：它应该有 `or` 块或 `!` | 处理它 |
| 对 Result 写 `r()?` | 弃用错误 | `r()!` |
| 对 Option 写 `o()!` | 编译错误：调用必须返回 Result | `o()?` 或 `or` |
| `fn main() !` | 编译错误：`main` 不能返回值 | 在 `main` 中处理错误 |
| 在 `or`/`else` 之外使用 `err` | 未定义的名字 | 把代码移进块内 |
| `!T` 调用的 `or` 块没有值 | 编译错误：该块必须提供 `T` | 返回一个值，或 `return`/`panic` |

## 参考

| 形式 | 含义 |
|---|---|
| `!T` | 一个 `T` 或一个 `IError` |
| `!` | 可能失败，没有成功值 |
| `error('message')` | 代码为 0 的错误 |
| `error_with_code('message', code)` | 带代码的错误 |
| `x or { fallback }` | 解包，或使用回退值 |
| `x or { return err }` | 解包，或传播 |
| `x or { panic(err) }` | 解包，或中止 |
| `x!` | 传播错误（调用者返回 `!T`） |
| `if x := f() { } else { }` | 解包；`else` 中可用 `err` |
| `err.msg()`、`err.code()` | 错误的消息和代码 |
| `!(A, B)` | 带多个值的 result |

## 练习

1. 写 `safe_div(a int, b int) !int`，在 `b == 0` 时返回
   `error('division by zero')`。分别用默认值和 `return err` 处理一次。
2. 写一个 `!(int, int)` 函数，并在 `or` 块中解构它。
3. 打开一个 channel，用 `error('stopped')` 关闭它，并从接收的
   `or` 块中打印消息。

## 下一步

[自定义错误](ch09-03-custom-errors.md)
