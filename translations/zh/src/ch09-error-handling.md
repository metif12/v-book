# 第 9 章：错误处理

在大多数语言中，失败就是异常：它展开调用栈，可能落在
任何地方。在 V 中，失败是一个值，调用者必须处理它。有
两种形状：

- **Option** `?T` - 要么是 `T`，要么是 `none`。当唯一有用的答案
  是“什么都没有”时使用它。
- **Result** `!T` - 要么是 `T`，要么是一个错误。当出了问题、
  调用者可能想知道原因时使用它。

编译器跟踪两者，所以你无法在不处理或传播的情况下使用
可能失败的调用的值。本章讲这两种类型、处理它们的 `or` 块，
以及如何定义你自己的错误类型。它的三个小节会详细展开每一部分。

## 基础

option 函数返回一个值或 `none`：

```v
struct User {
    id   int
    name string
}

fn find_user(id int) ?User {
    if id == 0 {
        return none
    }
    return User{id: id, name: 'Alice'}
}

fn main() {
    user := find_user(0) or {
        println('User not found')
        return
    }
    println(user.name)
}
```
```output
User not found
```

result 函数返回一个值或一个错误：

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

## 两种形状，一个想法

| | Option `?T` | Result `!T` |
|---|---|---|
| 成功值 | `T` | `T` |
| 失败值 | `none` | 一个 `IError` |
| 用……传播 | `?` | `!` |
| 用……处理 | `or { }`、`if` 守卫 | `or { }`、`if` 守卫 |

两者的处理语法相同。不同的是失败值：
`none` 不携带信息，而错误携带一条消息和一个代码。

## 处理失败

`or { }` 是主力。该块只在失败时运行，它的最后一个
表达式是回退值：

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

该块也可以离开函数，而不是产生一个值：

- `or { return }` - 放弃，用于没有返回值的函数。
- `or { return none }` - 在 `?T` 函数中把失败变成 `none`。
- `or { return err }` - 在 `!T` 函数中原样转发失败。
- `or { panic(err) }` - 当失败不可恢复时中止。

`if` 守卫在成功时解包，并给失败一个自己的分支：

```v
import strconv

fn main() {
    if n := strconv.atoi('42') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
    if n := strconv.atoi('4x') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 42
bad: strconv.atoi: parsing "4x": invalid radix 10 character
```

## 传播

在 option 函数内部，调用后的 `?` 会向上返回 `none`。在
result 函数内部，`!` 会向上返回错误：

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

```v
import strconv

fn double(s string) !int {
    n := strconv.atoi(s)!
    return n * 2
}

fn main() {
    println(double('21') or { -1 })
    println(double('x') or { -1 })
}
```
```output
42
-1
```

`?` 只传播 option，`!` 只传播 result。编译器
会检查调用者返回匹配的类型。

## 深入

- **`err` 有作用域。** 它只存在于 `or` 块或 `if` 守卫的 `else`
  分支内部。它是 `IError`，带有 `msg()` 和 `code()`。
- **`main` 不能失败。** `fn main() !` 是编译错误（“function `main`
  cannot return values”），所以要在 `main` 中处理结果。
- **Option 不是布尔值。** 当 `x` 是 `?int` 时，`if x` 是编译错误；
  请使用 `if x != none`、`if` 守卫或 `or`。
- **`match` 不解包。** 在 `match opt { none { } else { } }` 中，
  `else` 分支仍然持有 option，而不是值。
- **Channel 可以携带失败。** `ch.close(error('producer stopped'))`
  让 `<-ch or { }` 在缓冲区排空后把该错误暴露为 `err`。

无法处理的失败是程序员的错误，`panic` 是处理它的正确
工具：不可能的状态、被破坏的不变量。对于调用者可以合理恢复的
一切，请返回错误：缺失的文件、坏输入、
失败的请求。标准库 I/O 返回错误；把 `panic` 留给
永远不该发生的状态。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 当 `f` 返回 `!T` 或 `?T` 时写 `x := f()` | 编译错误：调用必须有 `or` 块或 `!`/`?` | 加上 `or { ... }` 或传播 |
| 把结果作为语句丢弃 | 警告：它应该有 `or` 块或 `!` | 处理它 |
| `x` 是 `?int` 时写 `if x` | 编译错误：非布尔类型 `?int` 被用作 if 条件 | `if x != none`，或 `if` 守卫 |
| `or { none }` | 编译错误：`or` 块必须提供 `T` 类型的值 | `or { return none }` |
| 对 Result 写 `r()?` | 弃用错误：像 Option 一样传播 Result | 使用 `r()!` |
| 对 Option 写 `o()!` | 编译错误：要传播 Result，调用必须返回 Result | 使用 `o()?` 或 `or` |
| `fn main() !` | 编译错误：`main` 不能返回值 | 在 `main` 内部处理错误 |
| 在 `or`/`else` 之外使用 `err` | 未定义的名字 | 把代码移进块内 |

## 参考

| 形式 | 含义 |
|---|---|
| `?T` | Option：一个 `T` 或 `none` |
| `!T` | Result：一个 `T` 或一个 `IError` |
| `!` | 没有成功值的 Result |
| `none` | 值的缺失 |
| `error('message')` | 带消息的错误值 |
| `error_with_code('message', code)` | 带消息和代码的错误值 |
| `x or { fallback }` | 解包，或运行该块 |
| `x?` | 传播 `none`（调用者返回 `?T`） |
| `x!` | 传播错误（调用者返回 `!T`） |
| `if x := f() { } else { }` | 在成功分支中解包 |
| `if x != none { }` | 检查 option，在分支内解包 |
| `err` | `or`/`else` 中的失败 |
| `err.msg()`、`err.code()` | 错误的消息和代码 |

## 练习

1. 写 `half(n int) ?int`，对奇数 `n` 返回 `none`。分别用
   `or { 0 }` 和 `or { return }` 调用一次。
2. 围绕 `os.read_file` 写 `read_text(path string) !string`。分别用
   `or { panic(err) }` 和一个回退字符串调用它。
3. 在 `?int` 函数内部调用一个 `!int` 函数。阅读编译器的
   错误，然后用 `or { return none }` 修复它。

本章余下部分依次讲解每一块：
[Option 类型](ch09-01-option-type.md)、[Result 类型](ch09-02-result-type.md)
以及[自定义错误](ch09-03-custom-errors.md)。
