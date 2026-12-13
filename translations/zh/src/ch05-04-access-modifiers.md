# 访问修饰符

V 默认隐藏一切。你只打开你确实想共享的东西，分两个
层级：整个声明，以及单个结构体字段。

## 声明对其模块私有

函数、结构体、枚举、常量或类型除非标记为 `pub`，
否则只在自己的模块内可见：

```v ignore
module math

fn helper() int {          // private: math only
    return 42
}

pub fn answer() int {      // public: importers can call it
    return helper()
}
```

公开函数可以返回私有类型：调用者可以使用该值及其
公开字段，而无需命名该类型。关于模块如何组织，见
[模块系统](ch07-01-module-system.md)。

## 结构体字段：五种选择

结构体字段默认私有且不可变。`pub` 和 `mut` 改变这一点，
可以作为区段头，或内联在单个字段之前：

```v
struct Foo {
    a int // private immutable (default)
mut:
    b int // private mutable
    c int // several fields can share one section
pub:
    d int // public immutable (readonly)
pub mut:
    e int // public and mutable
}
```

内联修饰符保持声明顺序：

```v
struct Record {
    a         int
    mut b     int
    pub c     int
    pub mut d int
}
```

内联修饰符只作用于该字段（或逗号分隔的组）；后面的字段
回到区段的规则。

## 每种组合允许什么

| 字段修饰符 | 同一模块 | 其他模块 |
|---|---|---|
| （无） | 读 | 无权访问 |
| `mut` | 读 + 写 | 无权访问 |
| `pub` | 读 | 读 |
| `pub mut` | 读 + 写 | 读 + 写 |
| `__global` | 读 + 写 | 读 + 写 |

字段只有在是 `mut` 或 `pub mut`（或 `__global`）时才可写：
把*变量*声明为 `mut` 是不够的。单独的 `pub` 在任何地方
都是只读，甚至在自己的模块内。

`__global` 故意写得很难看——它是一个全局式的逃生口，
不推荐使用。

## 一个完整示例

下面的一切都在同一个模块中，所以每个字段都可访问：

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com' // writable here: same module
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

从另一个模块看，同一个结构体的读取方式不同：

```v ignore
import app

fn main() {
    mut u := app.User{name: 'Alice', age: 30, email: 'a@example.com'}
    println(u.age)   // OK: pub
    println(u.email) // OK: pub mut is readable outside
    u.email = 'x'    // OK: pub mut is also writable outside
    // println(u.name) // error: private field
}
```

## 方法也有可见性

方法像任何函数一样可以是 `pub`：

```v
struct Account {
mut:
    balance int
}

pub fn (a Account) balance() int {
    return a.balance
}

fn (mut a Account) deposit(n int) {
    a.balance += n
}

fn main() {
    mut a := Account{}
    a.deposit(10)
    println(a.balance())
}
```
```output
10
```

## 深入

- 可见性按模块检查，而不是按文件：同一模块中的两个文件共享访问权限。
- 结构体上的 `pub` 与它字段上的 `pub` 是分开的——公开结构体仍可以有私有字段。
- 私有字段仍可在模块内部用结构体字面量初始化；在模块外，字面量不能命名它们。
- 较新的 V 也允许内联字段修饰符（`pub mut d int`），vfmt 会保留它。

## 常见错误

| 错误 | 原因 | 修复方法 |
|---|---|---|
| 从另一个模块访问 `u.name` | 私有字段仅限模块内 | 添加一个公开方法 |
| 结构体是 `pub`，字段不是 | 字段有自己的可见性 | 也标记字段 |
| 以为 `mut` 能导出字段 | `mut` 是模块私有的 | 使用 `pub mut` |
| 写入 `pub` 字段 | `pub` 在任何地方都只读 | 使用 `pub mut` |

## 练习

1. 定义一个 `BankAccount`，余额私有，并提供 `pub` 方法 `balance()` 和 `deposit()`。
2. 解释结构体上的 `pub` 暴露了什么、没有暴露什么。
3. 为什么 `__global` 要那样拼写？

## 下一步

[第 6 章：枚举与和类型](ch06-enums-and-sum-types.md)
