# Struct Internals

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

## Next

[第 6 章：枚举与和类型](ch06-enums-and-sum-types.md)
