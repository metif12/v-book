# 数组

数组是 V 的主力集合。数组是同一类型值的连续、可增长
序列，写作 `[]T`——它是程序中几乎每个列表都会用到的类型。
本页讲动态数组、定长数组、切片，以及让它们用起来愉快的
方法。

## 基础

数组字面量用方括号列出元素。`<<` 追加，`.len`
计数，`[i]` 读取一个元素：

```v
fn main() {
    mut names := []string{}
    names << 'Ada'
    names << 'Grace'
    println(names)
    println(names.len)
    println(names[0])
}
```
```output
['Ada', 'Grace']
2
Ada
```

类型总是可以写出来：`[]int`、`[]string`、`[][]f64`（数组的
数组）。元素类型从字面量或你追加的值中推断。

### 按大小创建

`[]T{len: n}` 创建 `n` 个零值，`init:` 填充它们，`cap:` 预留
空间而不改变长度：

```v
fn main() {
    zeros := []int{len: 3}
    sevens := []int{len: 3, init: 7}
    roomy := []int{cap: 10}
    println(zeros)
    println(sevens)
    println(roomy.len)
    println(roomy.cap)
}
```
```output
[0, 0, 0]
[7, 7, 7]
0
10
```

### 边界检查

索引是受检查的。越界读写会 panic，而不是碰到内存中
恰好存在的任何东西：

```v ignore
fn main() {
    a := [1, 2, 3]
    println(a[3]) // V panic: array.get: index out of range (i,a.len):3, 3
}
```

这个 panic 正是重点：越界索引是一个响亮的 bug，而不是无声的。

### 迭代

`for v in a` 产出值，`for i, v in a` 也产出索引，
`for mut v in a` 产出每个元素的可变引用：

```v
fn main() {
    mut nums := [10, 20, 30]
    for n in nums {
        println(n)
    }
    for i, n in nums {
        println('${i}: ${n}')
    }
    for mut n in nums {
        n *= 2
    }
    println(nums)
}
```
```output
10
20
30
0: 10
1: 20
2: 30
[20, 40, 60]
```

## 切片

切片是数组元素上的一个视图，用区间书写：

```v
fn main() {
    data := [1, 2, 3, 4, 5]
    println(data[1..4])
    println(data[..2])
    println(data[3..])
    println(data[..])
}
```
```output
[2, 3, 4]
[1, 2]
[4, 5]
[1, 2, 3, 4, 5]
```

起点包含在内，终点不包含，所以 `data[1..4]` 包含
元素 1、2 和 3。`a[n]` 去掉前 `n` 个，`..n` 停在 `n`。

### 负索引与 `#` 门

普通索引拒绝负数（`error: negative index -1`）。数组和
方括号之间的 `#` 启用从末尾开始的形式：

```v
fn main() {
    a := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
    println(a#[-1])
    println(a#[-3..])
    println(a#[..-3])
    println(a#[20..30])
}
```
```output
9
[7, 8, 9]
[0, 1, 2, 3, 4, 5, 6]
[]
```

`a#[-1]` 是最后一个元素，`a#[-3..]` 是最后三个，`a#[..-3]`
去掉最后三个。在切片上，`#` 形式还会做钳制：对 10 个元素的数组
`a#[20..30]` 得到空数组，而不是 panic。

### 切片共享内存

切片指向父级数组的缓冲区。通过切片写入就是写入父级：

```v
fn main() {
    mut a := [1, 2, 3, 4, 5]
    mut s := unsafe { a[1..4] }
    s[0] = 99
    println(a)
    s << 6
    println(a)
    println(s)
}
```
```output
[1, 99, 3, 4, 5]
[1, 99, 3, 4, 5]
[99, 3, 4, 6]
```

`s[0] = 99` 改变了 `a[1]`。追加则不同：`s << 6` 会增长切片，
而增长会先克隆底层存储，所以 `a` 不受影响。`unsafe` 块
只是为了不让示例发出提示——当从可变数组取得切片（或切片成为
可变变量）时，V 会打印一条通知，因为之后的追加会克隆。从一开始就
想要独立副本时，请使用 `.clone()`：

```v
fn main() {
    a := [1, 2, 3]
    b := a.clone()
    println(b)
}
```
```output
[1, 2, 3]
```

## 定长数组

`[N]T` 是长度属于其类型的数组。它不会增长，而且是
值：赋值会复制整个数组。

```v
fn main() {
    mut f := [3]int{init: 1}
    mut g := f
    g[0] = 9
    println(f)
    println(g)
}
```
```output
[1, 1, 1]
[9, 1, 1]
```

`f` 保持 `[1, 1, 1]`，而 `g` 变成 `[9, 1, 1]`。对于大小是规格一部分的
缓冲区——一个 4 字节头部、一个颜色三元组——使用定长数组，
其余会增长的东西用 `[]T`。

有两个细节容易踩坑：定长数组用 `{}` 或
`{init: value}` 初始化，而不是用列表（`[3]int{1, 2, 3}` 是错误：
`array initializer elements must use square brackets`），而对它切片
得到的是普通的动态数组：`f[1..]` 是 `[]int`。

## 值得记住的方法

数组方法覆盖了程序对列表做的大部分事情：

```v
fn main() {
    mut nums := [5, 3, 9, 1]
    nums.sort()
    println(nums)
    nums.sort(a > b)
    println(nums)
    println(nums.index(9))
    println(nums.index(42))
    println(nums.contains(3))
    println(nums.filter(it % 2 == 0))
    println(nums.map(it * 2))
    println(nums.any(it == 3))
    println(nums.all(it > 0))
    println(nums.count(it > 3))
    println(['a', 'b'].join('-'))
}
```
```output
[1, 3, 5, 9]
[9, 5, 3, 1]
0
-1
true
[]
[18, 10, 6, 2]
true
true
2
a-b
```

`it` 是 `filter`、`map`、`any`、`all` 和 `count` 中的当前元素。
`sort()` 升序排序，`sort(a > b)` 降序。值为缺失时 `index` 返回 `-1`。

插入和删除会移动元素：

```v
fn main() {
    mut a := [3, 1, 2]
    a.insert(1, 9)
    a.prepend(0)
    println(a)
    println(a.pop())
    a.pop_left()
    a.delete(0)
    println(a)
}
```
```output
[0, 3, 9, 1, 2]
2
[9, 1]
```

`pop` 移除最后一个元素，`pop_left` 移除第一个，`delete(i)` 移除位置
`i` 的元素。`reverse()` 返回反转后的副本，`reverse_in_place()` 就地
反转数组。

## arrays 模块

标准库的 `arrays` 模块存放那些不属于每个数组的算法：
搜索、折叠、分块、类集合操作。

```v
import arrays

fn main() {
    println(arrays.sum([1, 2, 3])!)
    println(arrays.max([3, 1, 2])!)
    println(arrays.binary_search([1, 3, 5, 7], 5)!)
}
```
```output
6
3
2
```

可能失败的函数返回结果，所以用 `!` 解包；完整列表在 `v doc arrays` 中。

## 深入

- **数组变量是头部，不是数据。** 它持有指针、长度和
  容量。`mut b := a` 复制头部，所以 `b[0] = 99` 通过 `a` 也
  可见。`.clone()` 复制缓冲区。
- **V 的所有权检查会阻止不安全的别名。** 把数组从
  不可变变量复制到 `mut` 变量会被拒绝：
  `` `c` aliases mutable data from an immutable value, clone it first (or use `unsafe`) ``。
- **容量按几何级数增长。** 数组满时追加会使容量翻倍
  （2、4、8、16……），这就是 `<<` 平均而言很便宜的原因：

  ```v
  fn main() {
      mut a := []int{}
      for i in 0 .. 5 {
          a << i
      }
      println(a.len)
      println(a.cap)
  }
  ```
```output
5
8
```

- **追加数组会追加它的元素。** 当两者都是 `[]int` 时，`a << b`
  用 `b` 的全部元素扩展 `a`，而 `[0, ...a, 5]` 在字面量中
  展开一个数组：

  ```v
  fn main() {
      mut a := [1, 2]
      b := [3, 4]
      a << b
      println(a)
      println([0, ...a, 5])
  }
  ```
```output
[1, 2, 3, 4]
[0, 1, 2, 3, 4, 5]
```

- **`join` 是给字符串用的。** `['a', 'b'].join('-')` 能工作是因为元素
  类型是 `string`；`[1, 2].join('-')` 会报 `unknown function: join`。先用
  `.map(it.str())` 转换。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 读取 `a[a.len]` | `V panic: array.get: index out of range` | 只索引 `0 .. a.len - 1` |
| `a[-1]` | `error: negative index -1` | 使用 `a#[-1]` |
| `[1, 2].join('-')` | `unknown function: join` | 先映射为字符串 |
| 向不可变数组追加 | `a` 是不可变的，请用 `mut` 声明它 | `mut a := ...` |
| 以为 `b := a` 会复制 | 两个名字共享缓冲区 | 使用 `a.clone()` |
| 向切片追加并期望父级增长 | 切片会克隆自己的缓冲区 | 保留父级，或使用切片的结果 |
| `[3]int{1, 2, 3}` | `array initializer elements must use square brackets` | 先 `[3]int{}` 再赋值，或 `{init: 7}` |

## 参考

| 形式 | 含义 |
|---|---|
| `[]T{}` / `[]T{len: n}` / `[]T{len: n, init: v}` / `[]T{cap: n}` | 创建动态数组 |
| `[N]T{}` / `[N]T{init: v}` | 创建定长数组 |
| `a << v` | 追加一个元素（或一个数组的所有元素） |
| `a[i]`、`a[i] = v` | 受检查的索引 |
| `a#[-1]` | 从末尾索引 |
| `a[1..3]`、`a[..3]`、`a[1..]`、`a[..]` | 切片 |
| `a#[..-3]`、`a#[-3..]` | 从末尾切片（会钳制） |
| `a.len`、`a.cap` | 长度和容量 |
| `a.clone()` | 独立副本 |
| `for v in a`、`for i, v in a`、`for mut v in a` | 迭代 |
| `a.sort()`、`a.sort(a > b)` | 升序排序 / 用比较器排序 |
| `a.filter(it > 0)`、`a.map(it * 2)`、`a.any(...)`、`a.all(...)`、`a.count(...)` | 函数式辅助方法 |
| `a.contains(v)`、`a.index(v)` | 搜索（缺失时 `index` 为 `-1`） |
| `a.insert(i, v)`、`a.delete(i)`、`a.prepend(v)`、`a.pop()`、`a.pop_left()` | 按位置修改 |

## 练习

1. 写一个返回 `[]int` 最大元素的函数，不使用
   `sort`。
2. 构建一个 `[][]int` 矩阵，并写一个转置它的函数。
3. 只使用 `filter` 和 `map`，把 `[1, 2, 3, 4, 5]` 变成 `[4, 8]`。

## 下一步

[映射](ch08-02-maps.md)
