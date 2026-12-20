# 第 5 章：结构体

结构体是一组命名的字段：由已有类型构建出的一个新类型。它是
V 为点、用户、配置或树节点建模的方式，也是程序数据
最常见的形态。V 没有类——结构体持有数据，方法则是附加到类型上的
函数——所以本章涵盖了整个对象故事：定义结构体、给它们
方法、通过内嵌进行组合，以及控制其他模块能看到什么。

## 基础

结构体声明以 `name type` 列出字段，结构体字面量按名字
填充它们：

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 10, y: 20}
    println('(${p.x}, ${p.y})')
    println(p)
}
```
```output
(10, 20)
Point{
    x: 10
    y: 20
}
```

字段用点号读取。还有一种位置形式 `Point{10, 20}`，
它遵循声明顺序——对短类型有用，一旦顺序变化就很危险。

结构体字段默认不可变，持有结构体的变量也是如此。
修改字段需要在两处都使用 `mut`：

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

`mut:` 是一个区段头：它下面的每个字段在 `mut` 实例上都是可变的。
`pub:`、`pub mut:` 以及像 `pub mut d int` 这样的内联形式控制
可见性，在[访问修饰符](ch05-04-access-modifiers.md)中讲解。

## 方法

方法是第一个参数为接收者的函数：

```v
struct Point {
    x int
    y int
}

fn (p Point) distance_sq() int {
    return p.x * p.x + p.y * p.y
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 3, y: 4}
    println(p.distance_sq())
    println(p)
}
```
```output
25
(3, 4)
```

值接收者在副本上工作；`mut` 接收者可以修改原值。
`str()` 很特殊：`println` 和字符串插值会调用它，这就是为什么
`p` 打印为 `(3, 4)`，而不是默认的字段转储。细节，包括
指针接收者，在[方法](ch05-02-methods.md)中。

## 内嵌结构体

内嵌把一个结构体放进另一个结构体，而不给它字段名。内部类型的
字段和方法会被提升到外层：

```v
struct Point {
    x int
    y int
}

struct Circle {
    Point
    radius f64
}

fn main() {
    c := Circle{
        Point: Point{x: 0, y: 0}
        radius: 5.0
    }
    println('(${c.x}, ${c.y}) r=${c.radius}')
}
```
```output
(0, 0) r=5.0
```

这是组合，不是继承：没有虚派发，`Circle` 也不是 `Point`。
见[内嵌结构体](ch05-03-embedded-structs.md)。

## 访问修饰符

字段默认对其模块私有。`pub` 让字段可被其他模块读取，
`pub mut` 让它可读，但只能在父模块内部写入：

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
    u.email = 'b@example.com'
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

完整的矩阵，加上方法和声明的可见性，在
[访问修饰符](ch05-04-access-modifiers.md)中。

## 深入：结构体复制是浅复制

给结构体赋值会复制它的字段。标量字段被完整复制，但
数组、映射和字符串字段是指向共享数据的头部，所以副本
共享那部分数据：

```v
struct Inner {
mut:
    n int
}

struct Holder {
mut:
    inner Inner
    items []int
}

fn main() {
    mut h := Holder{
        inner: Inner{n: 1}
        items: [1, 2]
    }
    mut h2 := h
    h2.inner.n = 99
    h2.items[0] = 99
    println(h.inner.n)
    println(h.items)
}
```
```output
1
[99, 2]
```

`h.inner.n` 保持 `1`（内部结构体被复制了），而 `h.items` 改变了
（数组缓冲区是共享的）。这与普通变量中的值对引用之分是
同一回事，在
[变量与可变性](ch03-01-variables.md)中有描述。

结构体声明还接受一些属性，用来改变字面量的构建方式
或类型的布局。最常见的是 `@[required]`（每个字面量都必须设置该字段）、
`@[params]`（末尾的结构体参数可以省略）、`@[noinit]`（该类型不能在模块外构造）和
`@[packed]`（字段间无填充，用于 C 互操作）。每一项都在
[定义结构体](ch05-01-defining-structs.md)中演示。

## 本章内容

| 页面 | 涵盖内容 |
|---|---|
| [定义结构体](ch05-01-defining-structs.md) | 声明、字面量、默认值、更新语法、属性 |
| [方法](ch05-02-methods.md) | 接收者、`str()`、指针接收者、链式调用 |
| [内嵌结构体](ch05-03-embedded-structs.md) | 字段与方法提升、名称冲突 |
| [访问修饰符](ch05-04-access-modifiers.md) | `pub`、`mut`、`pub mut`、模块边界 |
| [Struct Internals](ch05-06-struct-internals.md) | |

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 对声明为 `x int` 的字段写 `p.x = 5` | `` field `x` of struct `Point` is immutable `` | 把字段声明在 `mut:` 下，并把变量声明为 `mut` |
| 通过非 `mut` 变量修改字段 | 变量是不可变的 | 写成 `mut p := ...` |
| 以为结构体复制会深拷贝数组 | 两个副本共享数组缓冲区 | 克隆字段：`h2.items = h.items.clone()` |
| 把内嵌当成继承 | 需要 `Point` 的地方不接受 `Circle` | 传 `c.Point`，或使用接口 |
| 字段重排后仍用位置字面量 | 值落入错误的字段，或类型错误 | 使用命名字段：`Point{x: 1, y: 2}` |

## 练习

1. 用 `title`、`author` 和一个 `tags []string` 字段建模 `Book`，然后用 `str()` 方法打印它。
2. 给 `Counter` 结构体一个带 `mut` 接收者的 `increment()` 方法，并调用三次。
3. 在 `Note` 中内嵌一个 `Timestamp` 结构体，然后通过 `Note` 调用被提升的方法。

## 下一步

[第 6 章：枚举与和类型](ch06-enums-and-sum-types.md)
