# 定义结构体

结构体把相关的值归在一个名字之下。这是 V 创造携带数据的
新类型的方式，也是程序数据最常见的形态。
本页讲声明本身：字段、字面量、默认值、更新
语法，以及改变结构体构建或布局方式的属性。

## 基础

声明以 `name type` 列出字段：

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    println(p)
    println('${p.x}, ${p.y}')
}
```
```output
Point{
    x: 1
    y: 2
}
1, 2
```

字面量也可以是位置的——值遵循声明顺序——而空的
字面量会用默认值填充每个省略的字段：

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    q := Point{3, 4}
    empty := Point{}
    println(p)
    println(q)
    println(empty)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 3
    y: 4
}
Point{
    x: 0
    y: 0
}
```

位置字面量很紧凑，但字段被重排或插入时它们会悄悄失效。
超过一对的东西请使用命名字段。

字段默认不可变，即使通过 `mut` 变量也是如此。要给
字段赋值，字段本身必须声明在 `mut:` 下（或使用内联
`mut`），并且变量必须是 `mut`：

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

## 默认值

字段默认值写在声明中，只要字面量
没有设置该字段就会生效：

```v
struct Options {
mut:
    verbose bool   = true
    retries int    = 3
    label   string = 'default'
}

fn main() {
    o := Options{}
    println('${o.verbose} ${o.retries} ${o.label}')
    custom := Options{
        retries: 0
        label:   'custom'
    }
    println('${custom.verbose} ${custom.retries} ${custom.label}')
}
```
```output
true 3 default
true 0 custom
```

没有默认值时，字段得到其类型的零值：`0`、`false`、`''`、
`[]int{}` 等等。这就是为什么 `Point{}` 虽然没有指定任何
字段也能编译。

## 必填字段

`@[required]` 去掉了这种便利：该字段必须在每个字面量中设置。

```v ignore
struct Request {
    id int @[required]
}

fn main() {
    r := Request{} // error: field `Request.id` must be initialized
}
```

```v
struct Request {
    id int @[required]
}

fn main() {
    r := Request{id: 1}
    println(r)
}
```
```output
Request{
    id: 1
}
```

## 嵌套字面量

类型为另一个结构体的字段用另一个字面量填充。内部
字段名写在左边，值写在右边：

```v
struct Notes {
    count int
}

struct User {
    name  string
    notes Notes
}

fn main() {
    u := User{
        name:  'Ada'
        notes: Notes{
            count: 12
        }
    }
    println('${u.name} has ${u.notes.count} notes')
}
```
```output
Ada has 12 notes
```

`v fmt` 会对齐字面量的字段名，这就是示例中的
冒号排成一列的原因。

## 结构体更新语法

`...u` 把 `u` 的每个字段复制到新字面量中，然后在它之后列出的
字段会覆盖你想改变的部分：

```v
struct User {
    name string
    age  int
}

fn birthday(u User) User {
    return User{
        ...u
        age: u.age + 1
    }
}

fn main() {
    u := User{name: 'Ada', age: 36}
    older := birthday(u)
    println(older)
}
```
```output
User{
    name: 'Ada'
    age: 37
}
```

这是 V 对可选构造参数的替代：源结构体
提供那些无聊的字段，调用处只写出变化的部分。

## 末尾结构体参数

标记为 `@[params]` 的结构体可以作为末尾字面量传递，省略其名字和
大括号：

```v
@[params]
struct ButtonConfig {
    text  string
    width int = 70
}

fn make_button(c ButtonConfig) string {
    return '${c.text}:${c.width}'
}

fn main() {
    println(make_button(text: 'OK', width: 100))
    println(make_button())
}
```
```output
OK:100
:70
```

没有 `@[params]`，最后一次调用至少需要一个字段：
`make_button(text: '')`。V 就是这样在不给语言增加
具名和可选参数的情况下获得它们。

## 引用字面量与匿名结构体

`&T{...}` 构建一个结构体值并给出对它的引用；字段访问
看起来一样：

```v
struct Point {
    x int
    y int
}

fn main() {
    p := &Point{x: 10, y: 20}
    println(p.x)
    println(typeof(p).name)
}
```
```output
10
&Point
```

结构体只使用一次时不需要名字，例如作为
参数或字段类型：

```v
fn describe(p struct {
    x int
    y int
}) string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := struct {
        x int
        y int
    }{
        x: 3
        y: 4
    }
    println(describe(p))
}
```
```output
(3, 4)
```

它们对一次性形状很方便；一旦形状被复用，就给它
一个名字。

## 打印与比较

`println` 逐字段打印结构体，同一类型的两个结构体
可以用 `==` 比较：

```v
struct Point {
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    b := Point{x: 1, y: 2}
    println(a)
    println(a == b)
    println(a == Point{x: 1, y: 3})
}
```
```output
Point{
    x: 1
    y: 2
}
true
false
```

带 `str()` 方法的结构体会通过它打印——见
[方法](ch05-02-methods.md)。

## 深入

### 结构体赋值复制字段，而不是字段背后的数据

结构体是值类型：`b := a` 复制每个字段。对标量字段来说
这是完整的复制，但数组、映射和字符串字段是指向共享数据的
头部，所以副本会别名同一个缓冲区：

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
    println(h2.inner.n)
    println(h2.items)
}
```
```output
1
[99, 2]
99
[99, 2]
```

`h.inner.n` 保持 `1`，但 `h.items` 也改变了。当副本必须独立时，
克隆数组字段：`h2.items = h.items.clone()`。

### 布局与属性

结构体字段会为对齐而填充，这通常是你想要的，
而当结构体跨入 C 时，偶尔又是必须避免的：

```v
@[packed]
struct Packed {
    a u8
    b u32
}

struct Unpacked {
    a u8
    b u32
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Unpacked))
}
```
```output
5
8
```

`@[packed]` 移除填充（这里是 `5` 字节而不是 `8`）。将它用于
二进制格式和 C 互操作，因为那里布局是契约的一部分。

一字节字段写作 `u8`：`byte` 在当前 V 中不是类型，所以
`b byte` 会报未知类型错误。

字段名可以是像 `type` 这样的关键字——它在字段
位置是被接受的：

```v
struct Employee {
    type string
    name string
}

fn main() {
    e := Employee{
        type: 'FTE'
        name: 'John'
    }
    println(e.type)
}
```
```output
FTE
```

### `@[noinit]`

结构体上的 `@[noinit]` 会阻止其模块外的一切字面量，因此
获得值的唯一方式是工厂函数。库就是这样在构造时
强制不变量的：

```v ignore
// in module sample
@[noinit]
pub struct Info {
pub:
    data string
}

pub fn new_info(data string) Info {
    return Info{data: data}
}

// in another module
import sample

fn main() {
    // info := sample.Info{data: 'x'} // error: declared with @[noinit]
    info := sample.new_info('x')
    println(info.data)
}
```

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 对声明为 `x int` 的字段写 `p.x = 5` | `` field `x` of struct `Point` is immutable `` | 把字段声明在 `mut:` 下，并把变量声明为 `mut` |
| 缺少标记 `@[required]` 的字段 | `` field `Request.id` must be initialized `` | 在字面量中设置它 |
| 字段重排后仍用位置字面量 | 值落入错误的字段，或类型错误 | 使用命名字段 |
| 以为结构体复制会深拷贝数组 | 两个副本共享数组缓冲区 | 显式克隆字段 |
| 无字段调用 `@[params]` 函数 | 只有 `@[params]` 才行；否则 `` expected 1 argument, but got 0 `` | 加上属性或传一个字段 |
| 以为 `@[packed]` 没有代价 | 布局恰好等于字段大小，没有对齐填充 | 只对布局敏感的数据使用它 |

## 参考

| 形式 | 含义 |
|---|---|
| `T{field: value}` | 命名字面量 |
| `T{value1, value2}` | 位置字面量，按声明顺序 |
| `T{}` | 每个字段都设为默认值或零值 |
| `&T{...}` | 对结构体值的引用；表达式类型为 `&T` |
| `...other` | 复制 `other` 的每个字段，然后覆盖 |
| `@[required]` | 每个字面量都必须设置该字段 |
| `@[params]` | 末尾结构体参数可以省略 |
| `@[noinit]` | 声明模块外不能使用字面量 |
| `@[packed]` | 字段间无填充 |
| `struct { ... }` | 匿名结构体类型 |

## 练习

1. 用 `width` 和 `height` 建模一个矩形，给它默认值 `1`，并打印两个只在一个字段上不同的实例。
2. 用更新语法写 `fn birthday(u User) User`，然后打印旧用户和新用户。
3. 把一个字段标记为 `@[required]`，确认空字面量会失败，然后构建一个有效的字面量。

## 下一步

[方法](ch05-02-methods.md)
