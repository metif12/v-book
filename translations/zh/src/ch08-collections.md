# 第 8 章：集合

大多数程序主要就是集合：一列行、一张查找表、一段
文本。V 有三种你每天都会用到的集合——数组、映射和字符串——再加上
扩展它们的标准库模块。本章是概览；接下来的三页是参考。

## 基础

### 数组

```v
fn main() {
    mut nums := [1, 2, 3]
    nums << 4
    println(nums)
    println(nums.len)
    println(nums#[-1])
}
```
```output
[1, 2, 3, 4]
4
4
```

数组有序且可索引。`<<` 追加，`.len` 计数，`#[-1]` 从末尾
读取。见[数组](ch08-01-arrays.md)。

### 映射

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Ada']++
    println(ages['Ada'])
    println(ages.len)
    println('Ada' in ages)
}
```
```output
37
1
true
```

映射是带键的查找表。缺失的键读作值类型的零
值，`in` 测试成员关系，迭代顺序不是可以依赖的东西。
见[映射](ch08-02-maps.md)。

### 字符串

```v
fn main() {
    s := 'Hello, World!'
    println(s.len)
    println(s.contains('World'))
    println(s.to_upper())
    println(s.split(', '))
}
```
```output
13
true
HELLO, WORLD!
['Hello', 'World!']
```

字符串是不可变的 UTF-8 文本。`.len` 数的是字节，索引得到的是字节，
而方法返回新字符串而不是修改原字符串。见
[字符串](ch08-03-strings.md)。

## 三个页面

| 页面 | 类型 | 用于 |
|---|---|---|
| [数组](ch08-01-arrays.md) | `[]T`、`[N]T` | 有序序列、栈、缓冲区 |
| [映射](ch08-02-maps.md) | `map[K]V` | 按键查找、计数、分组 |
| [字符串](ch08-03-strings.md) | `string` | 文本、解析、构建输出 |
| [集合](ch08-04-by-example-collections.md) | |

## 深入

- **三者都用 `.len`。** 它是值上的字段，不是方法调用。
- **数组和映射是类引用；字符串不可变。** 数组或
  映射变量指向共享数据，所以复制要小心（需要独立时用 `.clone()`）。
  字符串可以自由共享，因为没人能就地修改它。
- **索引失败的方式不同。** 数组索引越界会 panic；映射
  中缺失的键返回零值（或用 `!` 时 panic）；字符串
  索引得到的是字节。
- **`or` 是“可能缺失”的惯用法。** 映射用 `m[k] or { default }`，
  返回可选值的字符串方法用 `s.index(x) or { -1 }`。
- **较新的 V：`byte` 已被移除。** 使用 `u8`——它就是字符串索引返回的类型。
- **较新的 V：负索引写作 `a#[-1]`。** 普通的 `a[-1]` 是编译
  错误。
- **永远不要依赖映射顺序。** 输出必须稳定时，对键排序。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| `a[-1]` | `negative index -1` | `a#[-1]` |
| 以为 `b := a` 会复制数组 | 两个名字共享缓冲区 | `a.clone()` |
| 对映射写 `for v in m` | 编译错误 | `for k, v in m` |
| 打印映射并期待顺序 | 顺序未指定 | 对键排序 |
| 把 `s[0]` 当成字符 | 它是 `u8` 字节 | 要 rune 用 `s.runes()[0]` |
| 把 `s.len` 当成字符数 | 数的是字节，不是 rune | `s.runes().len` |
| `byte(...)` | `unknown function: byte` | `u8(...)` |

## 参考

| 操作 | 数组 | 映射 | 字符串 |
|---|---|---|---|
| 长度 | `a.len` | `m.len` | `s.len`（字节） |
| 读取 | `a[i]` | `m[k]`（缺失时为 0 值） | `s[i]`（`u8`） |
| 写入 | `a[i] = v` | `m[k] = v` | 不允许 |
| 追加 | `a << v` | - | `s += t` |
| 成员关系 | `a.contains(v)` | `k in m` | `s.contains(t)` |
| 迭代 | `for v in a` | `for k, v in m` | `for r in s.runes()` |
| 复制 | `a.clone()` | `m.clone()` | 共享是安全的 |

## 练习

1. 用映射统计一个句子中每个单词出现的次数。
2. 不使用 `reverse_in_place`，就地反转一个数组。
3. 取一个字符串，拆成单词，再把每个单词首字母大写后重新拼接。

## 下一步

[第 9 章：错误处理](ch09-error-handling.md)
