# 方法

方法是带接收者的函数：接收者就是它被调用的那个值。
接收者写在名字之前的括号中：

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.str())
    println(p)
    println('p = ${p}')
}
```
```output
(10, 20)
(10, 20)
p = (10, 20)
```

`str()` 很特殊：当类型定义了它时，`println` 和字符串插值会调用它，
这就是为什么该结构体打印为 `(10, 20)` 而不是它的原始
字段。

## 值接收者在副本上工作

没有 `mut` 的接收者是值的副本。方法可以读取它，而
修改它只会修改副本：

```v
struct Counter {
mut:
    n int
}

fn (c Counter) peek() int {
    return c.n
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{n: 1}
    c.inc()
    println(c.peek())
    println(c.n)
}
```
```output
2
2
```

`inc` 有一个 `mut` 接收者：它修改原值，而变量必须在
调用处声明为 `mut`。`peek` 不能改变任何东西。

## 指针接收者

`&T` 作为接收者传递地址而不是值——对只想读取的大
结构体很有用：

```v
struct Point {
    x int
    y int
}

fn (p &Point) shifted(dx int) Point {
    return Point{x: p.x + dx, y: p.y}
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.shifted(5))
}
```
```output
Point{
    x: 15
    y: 20
}
```

## 别名上的方法

类型别名也可以有方法，这就是给基本类型
添加行为的方式：

```v
type Celsius = f64

fn (c Celsius) fahrenheit() f64 {
    return f64(c) * 9.0 / 5.0 + 32.0
}

fn main() {
    println(Celsius(100).fahrenheit())
}
```
```output
212.0
```

需要转换 `f64(c)`：别名是一个独立的类型，V 会
显式转换。

## 链式调用

返回值的方法可以被链式调用：

```v
struct Vec {
    x int
    y int
}

fn (v Vec) add(o Vec) Vec {
    return Vec{x: v.x + o.x, y: v.y + o.y}
}

fn main() {
    a := Vec{x: 1, y: 2}
    b := Vec{x: 3, y: 4}
    println(a.add(b).add(a))
}
```
```output
Vec{
    x: 5
    y: 8
}
```

## 深入

- 方法生活在类型的命名空间中：`Point.str` 和 `Vec.str` 不会
  冲突，但你不能在同一类型上用不同的参数类型重载同一个名字。
- `mut` 接收者按引用传递——与 `mut` 函数参数
  相同的规则（[函数](ch03-03-functions.md)）。
- 接口的方法集由方法组成，所以一个类型通过拥有正确的方法来“实现”
  接口（见
  [高级特性](ch12-advanced-features.md)）。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 在非 `mut` 值上调用 `mut` 方法 | 编译错误 | 把变量声明为 `mut` |
| 期望值接收者能修改原值 | 它修改的是副本 | 使用 `mut` 接收者 |
| `fn str() string` 没有接收者 | 它是普通函数，不是方法 | 加上 `(p Point)` |
| 忘记接收者类型 | 编译错误 | 显式写出接收者 |

## 练习

1. 给 `Rectangle` 结构体 `area()` 和 `scale(factor int)` 方法。
2. 在 `Money` 结构体上定义 `str()`，让它打印为 `12.50 USD`。
3. 添加 `Celsius` 别名以及 `fahrenheit()` 和 `kelvin()` 两个方法。

## 下一步

[内嵌结构体](ch05-03-embedded-structs.md)
