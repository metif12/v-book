# 内嵌结构体

内嵌把一个结构体放进另一个结构体，而不给字段名。内部
结构体的字段和方法会被提升到外层，这就是 V 表达
“has a”关系而不使用继承的方式：`Circle` 拥有一个 `Point`
和一个半径，并可以直接使用该点的字段。

## 内嵌一个值

在外层结构体中单独一行写出类型名：

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        Name: Name{
            first: 'Ada'
            last:  'Lovelace'
        }
        age:   36
    }
    // Promoted fields: they are read as if they were declared on Person.
    println('${p.first} ${p.last}, ${p.age}')
    println(p.Name.first)
}
```
```output
Ada Lovelace, 36
Ada
```

被内嵌的字段保留它的类型名，所以 `p.Name.first` 始终可用，
作为显式形式。提升让你可以写 `p.first`。

## 初始化被提升的字段

字面量可以直接设置被提升的名字，而不必手工构建内部
结构体：

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        first: 'Ada'
        last:  'Lovelace'
        age:   36
    }
    println(p)
}
```
```output
Person{
    Name: Name{
        first: 'Ada'
        last: 'Lovelace'
    }
    age: 36
}
```

两种风格都有效；当多个内嵌结构体共享字段名时，显式的
`Name: Name{...}` 形式更清晰。

## 为方法而内嵌

内嵌最常见的理由是方法提升。一个小型可复用的类型会带来
它的行为：

```v
struct Timestamp {
    created_at i64
}

fn (t Timestamp) age_seconds(now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(note.age_seconds(160))
    println(note.text)
}
```
```output
60
buy milk
```

`Note` 拥有自己的 `text` 以及来自 `Timestamp` 的 `age_seconds`，
而没有声明任何东西。

## 解决名称冲突

当两个内嵌类型暴露同一个名字时，引用是有歧义的，
编译器会拒绝它：

```v ignore
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.value) // error: ambiguous field `value`
}
```

解决办法是在使用处显式限定：

```v
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.Alpha.value)
    println(o.Beta.value)
}
```
```output
from Alpha
from Beta
```

声明在外层结构体自身的字段，会胜过同名的单个内嵌字段：

```v
struct Base {
    value string = 'base'
}

struct Outer {
    Base
    value string = 'outer'
}

fn main() {
    o := Outer{}
    println(o.value)
    println(o.Base.value)
}
```
```output
outer
base
```

## 深入

### 外层方法覆盖被提升的方法

如果外层类型声明了一个与内嵌类型方法同名的方法，
直接调用时外层方法胜出。内嵌方法仍然可以通过
字段名访问：

```v
struct Base {
mut:
    n int
}

fn (mut b Base) bump() {
    b.n++
}

fn (b Base) describe() string {
    return 'Base(${b.n})'
}

struct Child {
    Base
    name string
}

fn (c Child) describe() string {
    return 'Child ${c.name} / ${c.Base.describe()}'
}

fn main() {
    mut c := Child{
        Base: Base{n: 1}
        name: 'x'
    }
    c.bump()
    println(c.n)
    println(c.describe())
    println(c.Base.describe())
}
```
```output
2
Child x / Base(2)
Base(2)
```

`c.bump()` 是被提升的方法，`c.describe()` 是 `Child` 的，
而 `c.Base.describe()` 是内嵌的。

### 跨模块时，导出的成员会被提升

内嵌另一个模块的 `pub` 结构体会提升它的 `pub` 字段和
`pub` 方法，因此外层类型可以像使用自己的成员一样使用它们：

```v ignore
// in module geo
pub struct Name {
pub:
    first string
}

pub fn (n Name) full() string {
    return n.first
}

// in main
import geo

struct Person {
    geo.Name
    age int
}

fn main() {
    p := Person{
        Name: geo.Name{first: 'Ada'}
        age:  36
    }
    println(p.first)    // promoted pub field
    println(p.full())   // promoted pub method
}
```

### 内嵌不是继承

被内嵌的结构体是结构体内部的一个值，而不是基类。没有
虚派发：对内嵌值的方法调用运行的是该值自己的
方法。而且 `Note` 不能传给需要 `Timestamp` 的地方——请传
`note.Timestamp`：

```v
struct Timestamp {
    created_at i64
}

fn age(t Timestamp, now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(age(note.Timestamp, 160))
}
```
```output
60
```

如果你需要多态——一个函数接受多种类型——请改用
接口或和类型；见
[第 6 章](ch06-enums-and-sum-types.md)。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 两个内嵌 `value` 字段时写 `o.value` | `` ambiguous field `value` `` | 限定：`o.Alpha.value` |
| 以为被提升的字段构成子类型 | `Note` 不是 `Timestamp` | 传 `note.Timestamp` |
| 忘记初始化内嵌结构体 | 它得到零值 | 设置 `Name: Name{...}` 或提升字段 |
| 以为外层方法是虚覆盖 | 外层方法只是按名字胜出 | 调用内层的用 `c.Base.describe()` |

## 参考

| 形式 | 含义 |
|---|---|
| `struct Outer { Inner }` | 把 `Inner` 作为值内嵌 |
| `Outer{Inner: Inner{...}}` | 显式初始化内嵌值 |
| `Outer{field: ...}` | 直接初始化提升字段 |
| `o.field` | 提升字段访问 |
| `o.Inner.field` | 显式字段访问 |
| `o.method()` | 调用被提升或覆盖的方法 |
| `o.Inner.method()` | 显式调用内嵌类型的方法 |

## 练习

1. 把 `Rect` 内嵌进 `Frame`，并在 `Frame` 上展示一个被提升的方法。
2. 写两个都内嵌 `Timestamp` 的结构体，并分别调用 `age_seconds`。
3. 制造一个故意的名称冲突，并通过在调用处显式限定来修复它。

## 下一步

[访问修饰符](ch05-04-access-modifiers.md)
