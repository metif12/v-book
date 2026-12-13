# 可见性

模块是一条边界，而可见性决定什么能跨越它。V 默认隐藏
一切：声明只在它自己的模块内可用，直到你把它标记为 `pub`。
这个默认是刻意的——除非作者主动打开，模块的表面保持很小——
而编译器在每个使用处强制执行它。

## 基础

先从一个小的库模块和一个导入它的程序开始：

```v ignore
// lib/lib.v
module lib

pub const version = '1.0'

pub fn answer() int {
    return helper()
}

fn helper() int {
    return 42
}
```

```v ignore
// main.v
import lib

fn main() {
    println(lib.answer())   // OK: answer is pub
    println(lib.version)    // OK: version is pub
    // println(lib.helper()) // error: function `lib.helper` is private
}
```

`helper` 仍会运行——`answer` 在模块内部调用它——但 `lib`
之外的代码无法命名它。

### 类型也有可见性

```v ignore
// lib/lib.v
module lib

pub struct User {
pub:
    name string
}

struct Session {
    token string
}

pub enum Role {
    admin
    guest
}

enum Secret {
    one
}
```

从 `main` 中，`lib.User` 和 `lib.Role` 可用；`lib.Session` 和
`lib.Secret` 不可用：

```v ignore
import lib

fn main() {
    u := lib.User{name: 'Ada'}
    println(u.name)
    println(lib.Role.admin)
    // s := lib.Session{}  // error: struct `lib.Session` was declared as private
    // println(lib.Secret.one) // error: enum `lib.Secret` is private
}
```

### 方法

方法是带接收者的函数，所以它和其他函数一样需要 `pub`：

```v ignore
module lib

pub struct Counter {
mut:
    n int
}

pub fn (mut c Counter) inc() {
    c.n++
}

fn (c Counter) reset() {
    // private: only lib can call this
}
```

从另一个模块，`inc` 可调用而 `reset` 不可
（`method 'lib.Counter.reset' is private`）。

### 字段

结构体字段有独立于结构体的可见性。修饰符是区段头或内联
前缀：

```v
struct Account {
mut:
    balance int
pub:
    owner string
pub mut:
    note string
}

fn main() {
    mut a := Account{
        balance: 10
        owner:   'Ada'
        note:    'first'
    }
    a.balance += 5
    a.note = 'second'
    println('${a.owner} ${a.balance} ${a.note}')
}
```
```output
Ada 15 second
```

在所属模块内部，每个字段都可访问。从另一个模块，
同一个结构体的读取方式非常不同：

| 字段修饰符 | 同一模块 | 其他模块 |
|---|---|---|
| （无） | 读 + 写 | 无权访问 |
| `mut` | 读 + 写 | 无权访问 |
| `pub` | 读 + 写 | 读 |
| `pub mut` | 读 + 写 | 读 + 写 |

有两行会让人意外：

- `pub` 在模块外是公开但**只读**的。给它赋值会失败，
  错误为 `field 'b' of struct 'lib.Mixed' is immutable`。
- `pub mut` 在模块外是公开**且可写**的。它不是“只在父模块中
  可变”。

结构体字面量遵循同样的规则。从另一个模块你可以设置 `pub`
和 `pub mut` 字段，但命名私有字段会失败，错误为
`cannot access private field 'a' on 'lib.Mixed'`。

## 深入

- **可见性按模块，而不是按文件。** `lib/` 中的两个文件共享
  访问权限。`lib.v` 中的私有函数可以从同一目录的 `other.v`
  调用。
- **`v doc` 是 API 视图。** `v doc lib` 只打印导出的
  声明：公开常量、函数、类型、字段和方法。如果某个东西
  没有出现在输出中，其他模块就无法使用它。
- **错误信息会指出模块路径。** 消息包含完整路径，例如
  `function 'modC.lib.priv_fn' is private`，精确但冗长。
- **类型上的 `pub` 与其字段上的 `pub` 是分开的。** 带私有字段的
  公开结构体很正常：调用者可以持有和传递它，但只有你的
  模块能读写隐藏状态。
- **类型别名是透明的。** 在 0.5.3 中，未导出的 `type Alias = string`
  仍能从另一个模块解析，因为别名会被其底层类型替换。
  无论如何都标记它为 `pub`：`v doc` 会省略私有别名，所以它
  不属于有文档的 API。
- **优先使用方法而不是 `pub mut` 字段。** 公开可变字段会让任何
  导入者破坏你的不变量。私有字段加 `pub fn` 方法把
  检查集中在一个地方。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 从另一个模块调用私有函数 | `function 'lib.priv_fn' is private` | 标记为 `pub`，或暴露一个公开包装 |
| 读取私有常量 | `constant 'lib.priv_c' is private` | 加上 `pub` |
| 使用私有结构体 | `struct 'lib.PrivStruct' was declared as private to module 'lib'` | 声明为 `pub struct` |
| 读取私有字段 | `field 'lib.Mixed.a' is not public` | 把字段标记为 `pub` |
| 写入 `pub` 字段 | `field 'b' of struct 'lib.Mixed' is immutable` | 使用 `pub mut` 或 setter 方法 |
| 以为 `mut` 能导出字段 | 其他模块仍然看不到它 | 使用 `pub mut` |
| 在字面量中命名私有字段 | `cannot access private field 'a' on 'lib.Mixed'` | 使用构造函数 |
| 调用私有方法 | `method 'lib.PubStruct.priv_method' is private` | 给方法加上 `pub` |

## 参考

| 声明 | 在模块外可见吗？ |
|---|---|
| `fn f()` | 否 |
| `pub fn f()` | 是 |
| `const c = 1` | 否 |
| `pub const c = 1` | 是 |
| `struct S {}` | 否 |
| `pub struct S {}` | 是 |
| `enum E {}` / `pub enum E {}` | 否 / 是 |
| `type A = int` / `pub type A = int` | 别名两种方式都能解析；`pub` 会记录它 |
| `fn (s S) m()` | 否 |
| `pub fn (s S) m()` | 是 |

## 练习

1. 构建一个 `bank` 模块，带有私有的 `balance` 字段和公开的
   `balance()` 与 `deposit()` 方法。尝试从 `main` 修改余额
   并阅读错误。
2. 在同一个结构体中添加一个 `pub` 字段和一个 `pub mut` 字段。从另一个
   模块，找出哪个可以赋值、哪个不可以。
3. 对你的模块运行 `v doc`，并把输出与源码比较。哪些
   声明消失了？

## 下一步

[VPM](ch07-03-vpm.md)
