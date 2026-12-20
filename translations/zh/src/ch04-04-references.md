# 引用

引用——写作 `&T`——是一个指向另一个值的值。它有两个
日常用途：避免复制大数据，以及让函数修改
调用者的值。

## 地址与解引用

`&x` 是 `x` 的地址；`*p` 读取地址 `p` 处的值：

```v
struct Point {
    x int
    y int
}

fn main() {
    x := 42
    p := &x
    println(*p)      // * reads through the pointer
    pt := Point{x: 1, y: 2}
    q := &pt
    println(q.x)     // fields are dereferenced automatically
    println((*q).y)  // the explicit form
}
```
```output
42
1
2
```

`p` 是 `&int`，`q` 是 `&Point`。类型说明了另一侧是什么。

## 引用作为参数

指针参数可以避免复制大结构体。要修改它指向的值，
参数和实参都必须标记为 `mut`：

```v
struct Counter {
mut:
    n int
}

fn bump(mut c &Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut &c)
    println(c.n)
}
```
```output
1
```

更常见的形式是同一想法，只是调用处不写 `&`：`mut`
结构体参数本来就会按引用传递：

```v
struct Counter {
mut:
    n int
}

fn bump(mut c Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut c)
    println(c.n)
}
```
```output
1
```

`mut` 只允许用于数组、接口、映射、指针、结构体及其
别名。数字不能按可变方式传递——请返回新值：

```v
fn inc(x int) int {
    return x + 1
}

fn main() {
    n := 41
    println(inc(n))
}
```
```output
42
```

## 数组本身就是类引用

数组变量持有一个指向其缓冲区的头部，所以带 `mut` 数组参数
的函数会修改调用者的元素：

```v
fn modify(mut arr []int) {
    arr << 42
}

fn main() {
    mut data := [1, 2, 3]
    modify(mut data)
    println(data)
}
```
```output
[1, 2, 3, 42]
```

## 带指针接收者的方法

方法是带有接收者的函数；接收者上的 `mut` 工作方式
相同（见[结构体](ch05-structs.md)）：

```v
struct Counter {
mut:
    n int
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{}
    c.inc()
    println(c.n)
}
```
```output
1
```

## 生命周期：引用不得比它的值活得更久

引用只在它指向的值存活期间有效。返回局部变量的
地址是一个 bug——调用者读取时帧已经消失了：

```v ignore
fn bad() &int {
    x := 42
    return &x // the frame dies: this address is stale
}
```

V 没有 Rust 风格的生命周期标注；它在编译期检查能检查的部分，
其余由你负责。

## 深入

- 局部变量的地址是栈地址。`&x` 在安全代码中是允许的，但
  把它存到变量的生命周期之外并不安全。
- 指针算术（`p + 1`）只能在 `unsafe` 中使用——见
  [第 12 章：高级特性](ch12-advanced-features.md)。
- C 互操作会在边界上传递裸指针（`voidptr`）；让它们保持
  存活的规则在 [C 互操作](ch15-c-interop.md)中。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| `fn f(mut x int)` | 编译错误：可变参数只允许用于数组、接口、映射、指针、结构体或其别名 | 返回新值 |
| 对 `fn bump(mut c Counter)` 调用 `bump(c)` | 编译错误：实参不是可变的 | 调用 `bump(mut c)` |
| 通过失效指针读取 | 未定义行为 | 让所有者保持存活 |
| 以为 `&` 会复制 | 它只是指向；并不克隆 | 要副本请用 `.clone()` |

## 参考

| 形式 | 含义 |
|---|---|
| `&x` | `x` 的地址 |
| `p := &T{}` | 指向新结构体值的指针 |
| `*p` | `p` 指向的值 |
| `p.field` | 通过指针访问字段（自动解引用） |
| `fn f(x &T)` | 通过指针读取 |
| `fn f(mut x &T)` + `f(mut &x)` | 通过指针修改 |
| `fn f(mut x T)` + `f(mut x)` | 修改结构体实参的常用方式 |

## 练习

1. 写 `fn swap(mut a int, mut b int)`——然后解释为什么它无法编译，并改写为 `swap(a int, b int) (int, int)`。
2. 做一个带 `inc()` 和 `reset()` 方法的 `Counter` 结构体，并调用两者。
3. 预测 `println(*q)` 对 `&Point` 打印什么——然后验证。

## 下一步

[Memory Internals](ch04-05-memory-internals.md)
