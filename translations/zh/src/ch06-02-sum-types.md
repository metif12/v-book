# 和类型

和类型是一种恰好持有固定一组其他类型中某一个的类型。它是
V 对“这个值要么是圆要么是矩形”的回答，不必借助
接口或无类型的 blob：编译器知道每个
可能的变体，而 `match` 可以用正确的字段处理每一个。

## 基础

用 `type Name = A | B | C` 声明和类型：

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
    c := Circle{radius: 5.0}
    r := Rectangle{width: 10.0, height: 20.0}
    println(area(c))
    println(area(r))
}
```
```output
78.5
200.0
```

在需要 `Shape` 的地方传入 `Circle` 会隐式转换。在
`Circle` 分支内部，编译器把 `s` 收窄为 `Circle`，所以 `s.radius` 合法。
转换也可以是显式的：`Shape(c)`。

## `is` 与 `as`

`is` 测试变体，并且在 `if` 内部会收窄类型：

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn describe(s Shape) string {
    if s is Circle {
        return 'circle with radius ${s.radius}'
    }
    return 'rectangle'
}

fn main() {
    println(describe(Circle{radius: 2.0}))
    println(describe(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
circle with radius 2.0
rectangle
```

`as` 在你已经知道是哪个变体时，把和值转换为该变体：

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    s := Shape(Circle{radius: 2.0})
    if s is Circle {
        c := s as Circle
        println(c.radius)
    }
}
```
```output
2.0
```

对错误变体做 `as` 转换是运行时 panic，而不是编译错误。
panic 信息是 `as cast: cannot cast main.Rectangle to main.Circle`。优先使用
`match` 或 `is` 检查。

## 一个分支中的多个变体

当多个类型以相同方式处理时，一个分支可以列出它们：

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn kind(s Shape) string {
    return match s {
        Circle, Rectangle { 'shape' }
    }
}

fn main() {
    println(kind(Circle{radius: 1.0}))
    println(kind(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
shape
shape
```

该分支不会收窄为单个变体，所以你不能在内部读取
变体特有的字段。

## 和类型上的方法

方法像附加到其他类型一样附加到和类型，每个方法都对
`self` 做匹配：

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn (s Shape) area() f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn (s Shape) str() string {
    return match s {
        Circle { 'circle(${s.radius})' }
        Rectangle { 'rect(${s.width}x${s.height})' }
    }
}

fn main() {
    shapes := [Shape(Circle{radius: 1.0}), Shape(Rectangle{width: 2.0, height: 3.0})]
    for s in shapes {
        println('${s} area=${s.area()}')
    }
}
```
```output
circle(1.0) area=3.14
rect(2.0x3.0) area=6.0
```

## 基本类型和数组作为变体

变体不必是结构体——任何类型都可以，包括基本类型、
数组和引用：

```v
type Value = int | string | []int

fn show(v Value) string {
    return match v {
        int { 'int ${v}' }
        string { 'string ${v}' }
        []int { 'ints ${v}' }
    }
}

fn main() {
    println(show(1))
    println(show('hi'))
    println(show([1, 2]))
}
```
```output
int 1
string hi
ints [1, 2]
```

## 深入

### Match 必须穷尽

每个和类型变体都必须出现在 `match` 中，否则编译器会拒绝它：

```v ignore
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { s.radius } // error: match must be exhaustive (add `Rectangle` or `else`)
    }
}
```

一旦覆盖了每个变体，再添加 `else` 本身就是错误：编译器
会说 match 已穷尽，`else` 是多余的。只在确实有变体
未处理时才使用 `else`。

### 相等与打印

当其载荷支持时，和值可以用 `==` 和 `!=` 比较，打印结果为
包裹变体的和类型：

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    a := Shape(Circle{radius: 1.0})
    b := Shape(Circle{radius: 1.0})
    c := Shape(Rectangle{width: 1.0, height: 2.0})
    println(a == b)
    println(a == c)
    println(a)
}
```
```output
true
false
Shape(Circle{
    radius: 1.0
})
```

### 单类型的 `type` 声明是独立类型

`type One = Circle` 不是别名：它是一个新的命名类型，唯一的变体
是 `Circle`，打印为 `One(Circle{...})`。

### 和类型可以持有引用

变体可以是引用，这能避免递归结构复制
它的子节点：

```v
type Node = &Leaf | &Branch

struct Leaf {
    value int
}

struct Branch {
    left  int
    right int
}

fn main() {
    l := &Leaf{value: 1}
    n := Node(l)
    println(n is &Leaf)
    println(match n {
        &Leaf { n.value }
        &Branch { n.left + n.right }
    })
}
```
```output
true
1
```

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| `match` 中缺少某个变体 | `` match must be exhaustive `` | 加上分支或 `else` |
| 所有变体都覆盖了还写 `else` | `` match expression is exhaustive, `else` is unnecessary `` | 去掉 `else` |
| 未收窄就写 `s.radius` | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | 使用 `Circle` 分支或 `if s is Circle` |
| 对 `Rectangle` 写 `s as Circle` | 运行时 panic：`as cast: cannot cast ...` | 先用 `is` 检查，或使用 `match` |
| 把 `none` 加为变体 | `` named sum type cannot have none as its variant `` | 用 `?Shape` 表示可选的和类型 |
| 期望接口的动态派发 | 和类型是具体类型的封闭集合 | 需要开放多态时使用接口 |

## 参考

| 形式 | 含义 |
|---|---|
| `type S = A ...` | 声明和类型；变体用 `|` 分隔 |
| `S(a)` | 把变体转换为和类型 |
| `match s { A { ... } B { ... } }` | 处理每个变体，并收窄 |
| `s is A` | 测试变体；在 `if` 内收窄 |
| `s as A` | 转换为变体；错误时 panic |

## 练习

1. 定义 `type Expr = int | string`，然后用 `match` 写 `describe(e Expr) string`。
2. 给 `Shape` 添加 `Square` 变体，以及一个处理每个变体的 `perimeter()` 方法。
3. 对错误变体调用一次 `as`，阅读 panic，然后用 `is` 重写它。

## 下一步

[模式匹配](ch06-03-pattern-matching.md)
