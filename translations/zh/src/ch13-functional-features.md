# 第 13 章：函数式特性

V 不是函数式语言，但它借来了那些让代码更短的特性：
函数是值，可以传给其他函数，并且可以携带它们被书写时所在作用域中的变量。

## 函数是值

函数类型按它的签名书写——`fn (int) int` 表示“一个接受 `int`
并返回 `int` 的函数”：

```v
fn double(x int) int {
    return x * 2
}

fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn main() {
    println(apply(double, 21))
}
```
```output
42
```

## 匿名函数

函数字面量没有名字：

```v
fn main() {
    add := fn (a int, b int) int {
        return a + b
    }
    println(add(2, 3))
}
```
```output
5
```

## 闭包捕获的是副本

闭包是使用外部变量的函数。V 要求它们在
`fn` 之后的方括号中列出：

```v
fn main() {
    mut count := 0
    inc := fn [mut count] () int {
        count++
        return count
    }
    println(inc())
    println(inc())
    println(count)
}
```
```output
1
2
0
```

捕获的是一个**副本**。`inc` 拥有自己的 `count` 并递增它，这就是
为什么它打印 1 和 2——而 `main` 中的 `count` 仍然是 0。捕获
不会把状态共享回去。

被返回的闭包会让它捕获的副本保持存活：

```v
fn make(start int) fn () int {
    mut n := start
    return fn [mut n] () int {
        n++
        return n
    }
}

fn main() {
    c := make(10)
    println(c())
    println(c())
}
```
```output
11
12
```

## 数组方法

数组接受函数，这覆盖了你原本要用循环写的大部分内容：

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    doubled := nums.map(fn (x int) int {
        return x * 2
    })
    println(doubled)
    evens := nums.filter(fn (x int) bool {
        return x % 2 == 0
    })
    println(evens)
    println(nums.any(fn (x int) bool {
        return x > 4
    }))
    println(nums.all(fn (x int) bool {
        return x > 0
    }))
}
```
```output
[2, 4, 6, 8, 10]
[2, 4]
true
true
```

## 用比较器排序

`sort()` 对可比较的元素排序；`sort_with_compare` 让你决定顺序。比较器接收指针并返回负数、零或正数：

```v
fn main() {
    mut nums := [3, 1, 2]
    nums.sort()
    println(nums)
    nums.sort_with_compare(fn (a &int, b &int) int {
        return *b - *a
    })
    println(nums)
}
```
```output
[1, 2, 3]
[3, 2, 1]
```

## 深入

- 数组上没有 `reduce`——请使用循环或你自己的辅助函数。
- 捕获列表是必需的：使用外部变量却不列出它，是编译错误。
- 捕获是副本，所以要共享状态，请捕获类引用的东西（数组或映射），或使用带方法的结构体。
- 函数类型可以用作参数、结构体字段和返回类型——回调就是这样构建的。
- 闭包捕获的值与闭包本身活得一样久，即使创建它的函数已经返回。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 使用外部变量却不列出它 | 编译错误：必须显式列为继承变量 | 写成 `fn [x] () { ... }` |
| 期望捕获能写回 | 外部变量不变 | 返回值，或捕获一个共享容器 |
| 调用 `nums.reduce(...)` | 未知函数 | 使用循环 |
| 比较器接受 `int` 而不是 `&int` | 类型不匹配 | 使用 `fn (a &int, b &int) int` |

## 参考

| 形式 | 含义 |
|---|---|
| `fn (int) int` | 函数类型 |
| `fn (x int) int { ... }` | 匿名函数 |
| `fn [x, mut y] () { ... }` | 带捕获的闭包 |
| `arr.map(fn (x T) U { ... })` | 转换每个元素 |
| `arr.filter(fn (x T) bool { ... })` | 保留匹配的元素 |
| `arr.any(...)` / `arr.all(...)` | 是否有一个 / 是否全部匹配 |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | 自定义排序 |

## 练习

1. 写 `fn apply_all(xs []int, f fn (int) int) []int`，把 `f` 映射到数组上。
2. 构建一个计数器闭包，并解释为什么外部变量不变。
3. 用 `sort_with_compare` 按长度对字符串数组排序。

## 下一步

[第 14 章：并发](ch14-concurrency.md)
