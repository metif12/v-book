# 自定义错误

V 的错误类型是接口 `IError`：任何拥有 `msg() string` 和
`code() int` 的东西都是错误。库可以返回携带数据而非一句话的结构化
错误，调用者无需匹配消息就能知道某个具体失败意味着什么。

## 基础

任何同时实现这两个方法的类型都是错误：

```v
struct ValidationError {
    field   string
    message string
}

fn (e ValidationError) msg() string {
    return 'invalid ${e.field}: ${e.message}'
}

fn (e ValidationError) code() int {
    return 100
}

fn validate_age(age int) ! {
    if age < 0 {
        return ValidationError{
            field:   'age'
            message: 'must not be negative'
        }
    }
}

fn main() {
    validate_age(-1) or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
100: invalid age: must not be negative
```

可能失败的函数返回 result：没有成功值时是 `!`，
携带成功值时是 `!T`。

## 读取错误的数据

自定义错误是从 `!` 函数返回的普通结构体值。因为它
是结构体，调用者可以在类型检查之后读取它的字段：

```v
struct RangeError {
    value int
    max   int
}

fn (e RangeError) msg() string {
    return '${e.value} is above ${e.max}'
}

fn (e RangeError) code() int {
    return 422
}

fn check(n int) !int {
    if n > 10 {
        return RangeError{
            value: n
            max:   10
        }
    }
    return n
}

fn main() {
    check(12) or {
        if err is RangeError {
            println('bad value: ${err.value}, max ${err.max}')
        }
    }
}
```
```output
bad value: 12, max 10
```

`err is RangeError` 检查动态类型，并在分支内部把 `err` 解包为该
类型。

## 对错误类型做匹配

`match` 是 `is` 的多路版本：

```v
struct NotFoundError {
    key string
}

fn (e NotFoundError) msg() string {
    return 'missing ${e.key}'
}

fn (e NotFoundError) code() int {
    return 300
}

struct LockedError {
    until i64
}

fn (e LockedError) msg() string {
    return 'locked until ${e.until}'
}

fn (e LockedError) code() int {
    return 301
}

fn lookup(k string) !string {
    if k == 'locked' {
        return LockedError{until: 5}
    }
    return NotFoundError{
        key: k
    }
}

fn main() {
    lookup('cache') or {
        match err {
            NotFoundError {
                println('missing ${err.key}')
            }
            LockedError {
                println('locked until ${err.until}')
            }
            else {
                println(err.msg())
            }
        }
    }
}
```
```output
missing cache
```

与和类型的 `match` 不同，编译器不知道一个函数可能返回的每个错误类型
——`err` 是 `IError` 接口。没有 `else` 的 `match` 对未匹配的错误
会静默地什么都不做，所以始终写 `else`：

```v
struct AError {
    x int
}

fn (e AError) msg() string {
    return 'A'
}

fn (e AError) code() int {
    return 1
}

struct BError {
    y string
}

fn (e BError) msg() string {
    return 'B'
}

fn (e BError) code() int {
    return 2
}

fn make(n int) !int {
    if n == 0 {
        return AError{x: 1}
    }
    return BError{y: 'b'}
}

fn main() {
    make(1) or {
        match err {
            AError {
                println('A ${err.x}')
            }
        }
        println('after match')
    }
}
```
```output
after match
```

只打印了 `after match`：`BError` 没有匹配任何分支，也没有报告
错误。

## 传播自定义错误

`or { return err }` 原样转发错误，包括类型：

```v
struct MenuError {
    missing string
}

fn (e MenuError) msg() string {
    return 'no such dish: ${e.missing}'
}

fn (e MenuError) code() int {
    return 200
}

fn order(dish string) !string {
    if dish == 'pizza' {
        return 'one pizza'
    }
    return MenuError{
        missing: dish
    }
}

fn order_for_table(table string, dish string) !string {
    ordered := order(dish) or { return err }
    return 'table ${table}: ${ordered}'
}

fn main() {
    ok := order_for_table('4', 'pizza') or { 'failed' }
    bad := order_for_table('4', 'soup') or { err.msg() }
    println('${ok} / ${bad}')
}
```
```output
table 4: one pizza / no such dish: soup
```

## 深入

**`code()` 是必需的。** 只有 `msg()` 的结构体不是错误。把它
转换为 `IError` 会得到精确的消息——“`M` doesn't implement method `code` of
interface `IError`”——而从 `!T` 函数返回它只会说它
不能用作结果类型。内嵌空的 `Error` 结构体可以提供
代码为 0 的 `code()`：

```v
struct ParseError {
    Error
    text string
}

fn (e ParseError) msg() string {
    return 'cannot parse "${e.text}"'
}

fn parse(s string) !int {
    if s == '' {
        return ParseError{text: s}
    }
    return s.int()
}

fn main() {
    parse('') or {
        println('${err.msg()} code=${err.code()}')
    }
}
```
```output
cannot parse "" code=0
```

**`str()` 不是 `msg()`。** `IError.str()` 返回消息，并在代码为正时
追加代码：

```v
struct QuotaError {
    used int
}

fn (e QuotaError) msg() string {
    return 'quota exceeded'
}

fn (e QuotaError) code() int {
    return 429
}

fn upload() !int {
    return QuotaError{
        used: 10
    }
}

fn main() {
    upload() or {
        println('msg: ${err.msg()}')
        println('str: ${err.str()}')
    }
}
```
```output
msg: quota exceeded
str: quota exceeded; code: 429
```

**`error()` 返回的是 `MessageError`，而不是空的 `Error`。**
`error('plain')` 的代码是 0，而 `err is Error` 对它为 false：

```v
fn main() {
    e := error('plain')
    println(e.msg())
    println(e.code())
    println(e is Error)
}
```
```output
plain
0
false
```

**错误可以携带一个枚举。** 代码可以由字段推导，从而
让数字代码与结构化数据保持同步：

```v
enum Stage {
    parse
    validate
}

struct PipelineError {
    stage Stage
    text  string
}

fn (e PipelineError) msg() string {
    return '${e.stage}: ${e.text}'
}

fn (e PipelineError) code() int {
    return int(e.stage) + 1
}

fn run(s string) !int {
    if s == '' {
        return PipelineError{
            stage: .parse
            text:  'empty input'
        }
    }
    return 1
}

fn main() {
    run('') or {
        println('${err.code()}: ${err.msg()}')
        if err is PipelineError {
            println('stage=${err.stage}')
        }
    }
}
```
```output
1: parse: empty input
stage=parse
```

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 只有 `msg()` 的结构体 | 编译错误：它没有实现 `code()` | 加上 `code()`，或内嵌 `Error` |
| 没有 `else` 的 `match err` | 未匹配的错误被静默忽略 | 始终加上 `else` |
| 把 `err` 当作具体类型 | 它是 `IError` | 使用 `err is T` 或 `match` |
| 把数据压平成 `error('...')` | 结构丢失了 | 返回该结构体 |
| 期望 `str()` 等于 `msg()` | `str()` 会追加代码 | 使用 `msg()` |

## 参考

| 形式 | 含义 |
|---|---|
| `IError` | 错误接口：`msg() string`、`code() int` |
| `error('message')` | 代码为 0 的 `MessageError` |
| `error_with_code('message', code)` | 带代码的 `MessageError` |
| `err.msg()`、`err.code()`、`err.str()` | 错误的消息、代码和显示形式 |
| `err is T` | 类型测试；分支内 `err` 是 `T` |
| `match err { T { } else { } }` | 按错误类型分派 |
| `struct E { Error }` | 继承默认的 `code()` |

## 练习

1. 写一个携带缺失配置文件路径的 `ConfigError`，并从
   `load_config(path string) !` 函数返回它。
2. 写 `fn safe_div(a int, b int) ?int` 和两个调用点：一个
   传播，一个用默认值替代。
3. 把一个 `!string` 函数改写成 `?string`，并记下每个
   调用点发生了什么变化。
