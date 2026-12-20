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

## 下一步

[方法](ch05-02-methods.md)
