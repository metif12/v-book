# 控制流

程序会做决定并重复。V 为此提供了三种工具：`if`、`for` 和
`match`（它在
[枚举与和类型](ch06-enums-and-sum-types.md)中有自己的一页）。

## If

条件必须是 `bool`，大括号总是必需的，而类 C 语言中的
圆括号是可选的：

```v
fn main() {
    age := 25
    if age >= 18 {
        println('Adult')
    } else if age >= 13 {
        println('Teenager')
    } else {
        println('Minor')
    }
}
```
```output
Adult
```

没有真值判断：`if 1 {` 或 `if 'text' {` 都无法编译。请显式
比较——用 `if items.len > 0 {` 而不是 `if items.len {`。

## If 作为表达式

`if` 会产生一个值，因此它可以初始化变量，或嵌入另一个
表达式：

```v
fn main() {
    age := 25
    category := if age >= 18 { 'adult' } else { 'minor' }
    println(category)
    println(if age % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
adult
odd
```

两个分支必须产生相同的类型。

## For

V 只有一个循环关键字 `for`，它有几种形态：

| 形态 | 迭代对象 |
|---|---|
| `for {}` | 永远循环——用 `break` 离开 |
| `for i := 0; i < n; i++ {}` | C 风格计数器 |
| `for i in 0 .. n {}` | 一个区间，不包含 `n` |
| `for x in arr {}` | 数组元素 |
| `for i, x in arr {}` | 数组索引和元素 |
| `for k, v in m {}` | 映射的键和值 |

```v
fn main() {
    for i in 0 .. 3 {
        println(i)
    }
    fruits := ['apple', 'banana']
    for i, fruit in fruits {
        println('${i}: ${fruit}')
    }
    m := {'a': 1}
    for k, v in m {
        println('${k}=${v}')
    }
}
```
```output
0
1
2
0: apple
1: banana
a=1
```

`0 .. 3` 是 `0, 1, 2`：上界不包含在内。

当你需要自己控制的计数器时，可以使用 C 风格形式：

```v
fn main() {
    for i := 0; i < 3; i++ {
        println(i)
    }
}
```
```output
0
1
2
```

## Break 与 continue

`break` 离开循环，`continue` 跳到下一次迭代：

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    mut total := 0
    for n in nums {
        if n == 4 {
            break
        }
        if n % 2 == 0 {
            continue
        }
        total += n
    }
    println(total)
}
```
```output
4
```

它加上 1 和 3，然后在 4 处停止：总和是 4。

带 `break` 的无限循环是编写“重复直到”的正常方式：

```v
fn main() {
    mut guard := 0
    for {
        guard++
        if guard == 2 {
            break
        }
    }
    println(guard)
}
```
```output
2
```

## Match

`match` 按值选择分支，并会对枚举检查穷尽性：

```v
fn main() {
    color := 'blue'
    match color {
        'red' { println('Red!') }
        'blue' { println('Blue!') }
        else { println('Other color') }
    }
}
```
```output
Blue!
```

关于模式中的区间、类型和和类型，请参见[模式匹配](ch06-03-pattern-matching.md)。

## `in` 运算符

`in` 测试数组成员关系或映射键是否存在：

```v
fn main() {
    x := 3
    println(x in [1, 2, 3])
    ages := {'ada': 36}
    println('ada' in ages)
    println('bob' in ages)
}
```
```output
true
true
false
```

## 深入

- 区间 `a .. b` 在 `a > b` 时运行零次，这让 `for i in 0 .. n` 在
  `n == 0` 时也是安全的。
- 映射的迭代顺序没有保证。如果顺序重要，请对键排序。
- `for x in arr` 会把每个元素复制到 `x`。要修改数组本身，
  请按索引访问（`for i in 0 .. arr.len { ... arr[i] ... }`）或使用 `mut` 元素
  形式——细节在[集合](ch08-collections.md)中。

## 常见错误

| 错误 | 原因 | 修复方法 |
|---|---|---|
| 用数字写 `if x {` | V 没有真值判断 | `if x != 0 {` |
| `if x = 1 {` | `=` 是赋值；条件需要 bool | `if x == 1 {` |
| 以为 `0 .. 5` 包含 5 | 末端是排他的 | 使用 `0 .. 6` |
| 依赖映射顺序 | 迭代顺序可能变化 | 对键排序 |

## 练习

1. 用区间循环打印 0 到 20 的偶数。
2. 用 `break` 找出数组中第一个能被 7 整除的数。
3. 把一个 C 风格循环改写成区间循环，并解释什么时候仍然需要 C 风格形式。

## 下一步

[变量与类型](ch03-06-by-example-variables-and-types.md)
