# 第 10 章：泛型

泛型让你编写适用于任何类型的代码。类型参数——`[T]` 中的
`T`——代表由调用者选择的具体类型，所以一个 `Stack`
定义就能服务于 `Stack[int]`、`Stack[string]` 以及其他每种元素类型，
而无需放弃静态类型。

V 在编译期解析泛型。对于你使用的每个类型，编译器
都会生成代码的具体版本——一个同时调用
`max[int]` 和 `max[f64]` 的程序的 C 输出包含两个独立的函数，每个类型一个。

## 本章内容

- [泛型函数](ch10-01-generic-functions.md)
- [泛型结构体](ch10-02-generic-structs.md)
- [类型参数](ch10-03-type-parameters.md)
- [泛型与编译期](ch10-04-by-example-generics-and-comptime.md)

## 深入

**推断从参数出发，而不是从左侧。** `Stack{}` 会失败，
错误为“could not infer generic type `T` in generic struct `Stack[T]`”；请写
`Stack[int]{}`。

**泛型函数可以组合。** 一个函数可以接受另一个函数，类型参数
会流过去：

```v
fn map_items[T, U](items []T, f fn (T) U) []U {
    mut out := []U{cap: items.len}
    for item in items {
        out << f(item)
    }
    return out
}

fn main() {
    println(map_items([1, 2, 3], fn (x int) string { return 'n${x}' }))
}
```
```output
['n1', 'n2', 'n3']
```

**泛型映射辅助函数需要两个参数。** 键类型和值类型是
独立的：

```v
fn get_or[K, V](m map[K]V, key K, fallback V) V {
    return m[key] or { fallback }
}

fn main() {
    m := {
        'a': 1
        'b': 2
    }
    println(get_or(m, 'a', 0))
    println(get_or(m, 'z', 0))
}
```
```output
1
0
```

**方法可以添加自己的参数。** 接收者的 `T` 和方法的
`U` 是分开的：

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) map[U](f fn (T) U) []U {
    mut out := []U{}
    for item in s.items {
        out << f(item)
    }
    return out
}

fn main() {
    mut s := Stack[int]{}
    s.push(2)
    s.push(3)
    println(s.map(fn (x int) string { return x.str() }))
}
```
```output
['2', '3']
```

**泛型结构体可以持有 option**，容器就是这样表达一个
空槽位的：

```v
struct Box[T] {
    value ?T
}

fn main() {
    b := Box[int]{}
    println(b.value or { -1 })
    c := Box[int]{value: 5}
    println(c.value or { -1 })
}
```
```output
-1
5
```

**还有其他泛型形式**：接口（`interface Speaker[T]`）、和类型
别名（`type Value[T] = Foo | Bar`）以及普通别名（`type List[T] = []T`）：

```v
type List[T] = []T

fn main() {
    x := List[int]([7, 8])
    println(x[0])
}
```
```output
7
```

**对泛型结构体的反射**在编译期可用：

```v
struct User {
    name string
    age  int
}

fn fields[T](x T) {
    $for field in T.fields {
        println(field.name)
    }
}

fn main() {
    fields(User{name: 'V', age: 3})
}
```
```output
name
age
```

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| `Stack{}` | 编译错误：无法推断泛型类型 `T` | `Stack[int]{}` |
| `fn f[T: int]` | 语法错误：意外的 token `:` | V 没有约束；使用你需要的操作 |
| 对结构体 `T` 写 `a > b` | 实例化时编译错误 | 给该类型提供该操作，或换一种类型 |
| 对没有 `hello()` 的 `T` 调用 `x.hello()` | 实例化时编译错误 | 只传入实现了它的类型 |
| 结构体字面量忘记写类型 | 推断错误 | 写成 `Stack[int]{}` |

## 参考

| 形式 | 含义 |
|---|---|
| `fn f[T](x T) T` | 泛型函数 |
| `f[int](x)` | 显式实例化 |
| `struct S[T] { }` | 泛型结构体 |
| `S[int]{}` | 实例化它 |
| `fn (s S[T]) m() T` | 泛型结构体上的方法 |
| `fn (s S[T]) m[U](...)` | 带自己参数的方法 |
| `interface I[T] { }` | 泛型接口 |
| `type L[T] = []T` | 泛型别名 |
| `T(0)`、`sizeof(T)`、`T.name` | 泛型代码内部的操作 |
| `$if T is int { }` | 编译期类型分支 |
| `$for field in T.fields { }` | 编译期字段反射 |

## 练习

1. 写 `min[T]`，并用 `int`、`f64` 和 `string` 值调用它。
2. 写一个带 `push` 和 `pop() ?T` 的泛型 `Queue[T]`，并一直取出直到
   返回 `none`。
3. 用 `==` 写 `contains[T](items []T, x T) bool`。它可以用哪些类型
   调用，为什么？
