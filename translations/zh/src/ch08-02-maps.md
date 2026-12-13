# 映射

映射是键/值对的集合：每个键只出现一次，而且无论映射持有多少条目，
按键查找都很快。类型是
`map[K]V`，其中 `K` 是键类型，`V` 是值类型。

当你需要计数、分组，或按名字记住某个东西时，映射就是正确的工具。
它的迭代顺序是你不应依赖的细节，而这一事实造成的 bug
比映射其他所有特性加起来还多。

## 基础

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Grace'] = 45
    println(ages['Ada'])
    println(ages.len)
    println(ages['Nobody'])
}
```
```output
36
2
0
```

第一行创建一个空映射。赋值会插入或替换，`.len`
统计条目数，读取从未设置过的键会返回 `V` 的零值——这里是 `0`。
最后一种行为是刻意的：它让计数器可以写成 `m[k]++`，而不必先检查。

字面量在一个表达式中填充映射：

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    println(prices['book'])
    println(prices.len)
}
```
```output
12
2
```

### 键存在过吗？

零值使缺失的键与存储的零无法区分。当这很重要时，
用 `in` 测试成员关系，或用 `or` 读取：

```v
fn main() {
    ages := {
        'Ada': 36
    }
    println('Ada' in ages)
    println('Alan' in ages)
    println(ages['Alan'] or { -1 })
    println(ages['Ada']!)
}
```
```output
true
false
-1
36
```

`ages['Alan']!` 会 panic——`V panic: map key does not exist`——因为 `!`
断言键存在。缺失是正常情况时用 `or`，只有当你希望缺失这个 bug
被大声报告时才用 `!`。

### 写入

写入需要 `mut`。给已存在的键赋值会替换它的值：

```v
fn main() {
    mut capitals := map[string]string{}
    capitals['france'] = 'paris'
    capitals['france'] = 'PARIS'
    println(capitals['france'])

    mut counts := map[string]int{}
    counts['a']++
    counts['a']++
    println(counts['a'])
}
```
```output
PARIS
2
```

### 迭代

映射的迭代产出一个键和一个值。你必须声明两者——用 `_` 表示
你不需要的那个：

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut total := 0
    for _, price in prices {
        total += price
    }
    println(total)
}
```
```output
14
```

`for v in m` 是编译错误：`declare a key and a value variable when
ranging a map`。

**不要依赖迭代顺序。** V 的文档目前描述的是插入
顺序，但该保证被明确允许改变，所以永远不要基于
哪个键在前来构建逻辑。输出必须稳定时，收集键并对它们排序：

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut keys := prices.keys()
    keys.sort()
    for key in keys {
        println('${key}: ${prices[key]}')
    }
}
```
```output
book: 12
pencil: 2
```

### 删除与清空

```v
fn main() {
    mut cache := map[string]int{}
    for i in 0 .. 4 {
        cache['k${i}'] = i
    }
    assert cache.len == 4
    cache.delete('k1')
    assert cache.len == 3
    assert 'k1' !in cache
    cache.clear()
    assert cache.len == 0
}
```

## 任意类型的值

映射的值本身可以是集合，分组和计数通常就是这样写的：

```v
fn main() {
    mut words := map[string][]int{}
    words['a'] << 1
    words['a'] << 2
    println(words['a'])
    println(words.len)
}
```
```output
[1, 2]
1
```

对缺失的键，`words['a']` 读作空数组，然后 `<<` 填充它——
条目由写入创建。嵌套映射在写入时行为相同：

```v
fn main() {
    mut m := map[string]map[string]int{}
    m['a']['b'] = 1
    println(m['a']['b'])
    println(m.len)
}
```
```output
1
1
```

读取缺失的嵌套键仍然返回零值，所以
`m['missing']['x']` 是 `0`；只有写入才会创建内部映射。

## 映射是引用

映射变量指向共享数据，而 V 0.5.3 不允许你通过赋值复制该
引用：

```v ignore
fn main() {
    m := {
        'a': 1
    }
    n := m // error: cannot copy map: call `move` or `clone` method (or use a reference)
}
```

使用 `.clone()` 获得独立副本，或把映射传给函数：

```v
fn add(mut m map[string]int) {
    m['x'] = 1
}

fn main() {
    mut m := map[string]int{}
    add(mut m)
    println(m.len)
    mut c := m.clone()
    c['y'] = 2
    println(m.len)
    println(c.len)
}
```
```output
1
1
2
```

存进结构体的映射与读取该字段的任何人共享：

```v
struct Registry {
mut:
    counts map[string]int
}

fn (mut r Registry) add(word string) {
    r.counts[word]++
}

fn main() {
    mut r := Registry{}
    r.add('the')
    r.add('the')
    r.add('cat')
    println(r.counts['the'])
    println(r.counts.len)
}
```
```output
2
2
```

## 键

支持的键类型包括字符串、整数、布尔值、rune、枚举和
浮点数：

```v
enum Color {
    red
    green
}

fn main() {
    mut by_color := map[Color]int{}
    by_color[.red] = 1
    println(by_color[.red])

    mut by_rune := map[rune]int{}
    by_rune[`a`] = 2
    println(by_rune[`a`])

    mut by_bool := map[bool]string{}
    by_bool[true] = 'yes'
    println(by_bool[true])

    mut by_float := map[f64]int{}
    by_float[1.5] = 3
    println(by_float[1.5])
}
```
```output
1
2
yes
3
```

结构体不是受支持的键类型：
`map key type 'Key' not supported`。0.5.3 中数组可以作为键，但
它们按身份而不是内容哈希——用 `[1, 2]` 存储，
再查一个新的 `[1, 2]` 字面量是找不到该条目的。请改用字符串、整数或
枚举键。

## 深入

- **顺序是你不应依赖的细节。** 今天它遵循插入顺序，
  但文档允许它改变；把任何顺序都当作偶然。
- **`keys()` 和 `values()` 遵循映射的迭代顺序**，你不应
  依赖它；在用于输出之前先排序。
- **相等比较的是内容。** 当两个映射的键和值都相同时，`m == n`
  为真，包括嵌套值：

  ```v
  fn main() {
      a := {
          'x': 1
      }
      b := {
          'x': 1
      }
      c := {
          'x': 2
      }
      println(a == b)
      println(a == c)
  }
  ```
```output
true
false
```

- **迭代时删除或插入**很容易出错。先收集
  键，然后再删除或更新。
- **`for k, mut v in m` 就地修改值**，这对
  规范化映射很方便：

  ```v
  fn main() {
      mut m := {
          'a': 1
      }
      for _, mut v in m {
          v += 10
      }
      println(m['a'])
  }
  ```
```output
11
```

- **映射查找就是哈希查找。** 平均成本不随条目数
  增长，这就是为什么做成员判断时映射胜过扫描数组。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| `for v in m` | `declare a key and a value variable when ranging a map` | `for k, v in m` 或 `for _, v in m` |
| `n := m` | `cannot copy map: call move or clone method` | `m.clone()`，或把它传给函数 |
| 依赖映射迭代顺序 | 文档允许顺序改变 | 先对键排序 |
| 把缺失的键当作错误 | 你得到零值，或用 `!` 时 panic | 使用 `in` 或 `or` |
| `m['missing']!` | `V panic: map key does not exist` | 使用 `or { ... }` |
| 用结构体作键 | `map key type 'Key' not supported` | 使用字符串或枚举 |
| 用数组作键并期待内容相等 | 查找按身份；新字面量找不到 | 使用字符串键 |
| 没有 `mut` 就写映射 | `` `m` is immutable, declare it with `mut` to make it mutable `` | `mut m := ...` |

## 参考

| 形式 | 含义 |
|---|---|
| `map[K]V{}` | 空映射 |
| `{'a': 1, 'b': 2}` | 字面量（类型推断） |
| `m[k]` | 读取，缺失时为零值 |
| `m[k] = v` | 插入或替换（需要 `mut`） |
| `m[k]++` | 自增，从零开始 |
| `k in m`、`k !in m` | 成员关系 |
| `m[k] or { default }` | 带默认值的读取 |
| `m[k]!` | 读取，缺失时 panic |
| `m.len` | 条目数 |
| `m.delete(k)`、`m.clear()` | 删除一个 / 全部 |
| `m.keys()`、`m.values()` | 键 / 值（不要依赖顺序） |
| `m.clone()` | 独立副本 |
| `m == n` | 内容相等 |
| `for k, v in m`、`for k, mut v in m` | 迭代（不要依赖顺序） |

## 练习

1. 写 `fn invert(m map[string]int) map[int]string`。
2. 写一个函数，报告字符串切片中最常见的单词。
3. 预测 `map[[]int]bool` 在一个数组下存储、再查一个相等字面量时的行为，
   然后验证并解释结果。

## 下一步

[字符串](ch08-03-strings.md)
