# 字符串

V 字符串是不可变的字节序列，预期保存 UTF-8
文本。不可变意味着你从不就地编辑字符串：你切片、构建
新字符串，或使用 builder。UTF-8 意味着字节数与字符数
不是同一回事——本页会反复回到这个区别。

## 基础

```v
fn main() {
    s := 'Hello'
    println(s.len)
    b := s[0]
    println(b)
    println(typeof(b).name)
    println(s[1..4])
    println(s#[-3..])
    println(s#[..-3])
}
```
```output
5
72
u8
ell
llo
He
```

有三点值得注意：

- `.len` 是**字节**数，不是字符数。
- `s[0]` 是一个 `u8` 字节，而不是单字符字符串。
- 切片使用与数组相同的区间语法，`#` 启用从末尾开始的索引：
  `s#[-3..]` 是最后三个字节，`s#[..-3]` 去掉最后三个。

字符串用 `+` 拼接，用常见运算符比较，用 `${}` 插值：

```v
fn main() {
    mut s := 'abc'
    s += 'def'
    println('joined: ${s}')
    println('abc' < 'abd')
    name := 'V'
    n := 3
    println('hello ${name} ${n + 1}')
}
```
```output
joined: abcdef
true
hello V 4
```

`${...}` 接受任何表达式，包括另一个字符串字面量，它是用 `+`
拼接片段的可读替代方案。

### 字节与 rune

`'héllo'` 看起来是五个字符，但 `é` 在 UTF-8 中占两个字节：

```v
fn main() {
    s := 'héllo'
    println(s.len)
    println(s.runes().len)
    println(s.runes())
    println(s.to_upper())
}
```
```output
6
5
[`h`, `é`, `l`, `l`, `o`]
HÉLLO
```

`runes()` 把文本解码为 `[]rune`，所以它的长度就是字符数。
`to_upper()` 也是 rune 感知的。索引和切片则不是：它们作用于原始
字节，如果你给了错误的边界，它们会毫不犹豫地把多字节字符切开。

### 常用方法

```v
fn main() {
    s := 'a,b,c'
    println(s.split(','))
    println(s.split_nth(',', 2))
    println(s.index('b') or { -1 })
    println(s.index('z') or { -1 })
    println(s.contains('b'))
    println(s.count(','))
    println(s.replace(',', '-'))
    println(s.repeat(2))
    println('  hi  '.trim_space())
    println('abc'.reverse())
    println(['a', 'b'].join('-'))
}
```
```output
['a', 'b', 'c']
['a', 'b,c']
2
-1
true
2
a-b-c
a,b,ca,b,c
hi
cba
a-b
```

`index` 返回可选值，所以要用 `or` 使用（或用 `if` 检查）。
`join` 是 `[]string` 上的方法，不是字符串上的。`reverse()` 反转字节——
对 ASCII 没问题，对含多字节字符的文本则是错的。

### 转义、原始字符串、多行

```v
fn main() {
    println('a\tb')
    println('line1\nline2')
    println(r'raw\n stays')
    println('\x41')
    s := 'multi
line'
    println(s.len)
}
```
```output
a	b
line1
line2
raw\n stays
A
10
```

单引号字符串会处理转义（`\n`、`\t`、`\\`、`\'`、`\xNN`、
`\uNNNN`）。开头的 `r` 使其成为原始字符串，反斜杠保持字面意义。字符串字面量可以跨行；换行符是字符串的一部分。

### 转换

```v
fn main() {
    println('42'.int())
    println('3.5'.f64())
    println('true'.bool())
    println('nope'.int())
}
```
```output
42
3.5
true
0
```

转换是字符串上的方法，无法解析的字符串会得到
零值（`0`、`false`、`0.0`），而不是错误。当坏值必须被拒绝时，
请先检查输入。

## 构建字符串

反复 `s += piece` 可以工作，但在循环中组装字符串，
builder 才是预期的工具：

```v
import strings

fn main() {
    mut b := strings.new_builder(10)
    b.write_string('Hello')
    b.write_u8(` `)
    b.write_string('builder')
    println(b.str())
}
```
```output
Hello builder
```

`strings.Builder` 是一个可增长的字节缓冲区，带有 `write_string`、`write_u8`、
`write_rune` 等；`str()` 产生最终字符串。初始大小
只是一个提示。

## 深入

- **字符串是不可变的。** `s[0] = \`x\`` 会被拒绝两次：`s` 不可变，
  以及 `cannot assign to s[i] since V strings are immutable`。要修改文本，
  请构建新字符串——切片、`replace` 或 builder。
- **切片是同一文本的视图。** `s[1..3]` 不会修改 `s`，而且
  两个值都保持有效：因为没有任何东西能就地修改字符串，在变量之间
  共享一个字符串总是安全的。
- **切片不验证 UTF-8。** `'é'[0..1]` 是一个两字节字符的一个字节：
  它能编译、打印乱码，并留下一个无效的
  字符串。文本重要时，请在 rune 边界上切片。
- **`#` 对字符串切片也会钳制。** 在短字符串上 `s#[..-3]` 返回空
  字符串而不是 panic，就像数组一样。
- **Rune 字面量使用反引号。** `` `a` `` 是 `rune`；`'a'` 是字符串。
  像 `for c in s.runes() { if c == `x` { ... } }` 这样的比较会混用两者。
- **`byte` 已被移除。** 较旧的 V 代码写作 `byte`；当前 V 使用 `u8`，也就是
  `s[i]` 返回的类型。
- **`split` 保留空字段。** `'a,,b'.split(',')` 有三个元素，
  包括空的那个。当你意思是“跳过空项”时，请使用 `split_any` 或过滤。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 把 `s.len` 当作字符数 | 非 ASCII 文本计数错误 | `s.runes().len` |
| 把 `s[i]` 当作字符 | 你得到的是 `u8` | 使用 `s.runes()` 或按 rune 的字节切片 |
| `s[0] = \`x\`` | `V strings are immutable` | 构建新字符串 |
| 对 Unicode 文本用 `.reverse()` | UTF-8 输出被破坏 | 反转 `s.runes()` 再拼接 |
| 在 rune 中间切片 | 无效 UTF-8，输出乱码 | 在 rune 边界切片 |
| 把 `index()` 当作 int | 它是可选值 | `s.index(x) or { -1 }` |
| 把数字加到字符串上 | `cannot use int literal as string` | 插值：`'${n}'` |
| 不检查就解析 | 无效输入变成 `0` / `false` | 先验证，或使用 `strconv` |

## 参考

| 形式 | 含义 |
|---|---|
| `'text'`、`r'raw'` | 解释型 / 原始字面量 |
| `\n`、`\t`、`\\`、`\'`、`\xNN`、`\uNNNN` | 转义 |
| `` `a` `` | Rune 字面量 |
| `s.len` | 字节长度 |
| `s[i]` | 位置 `i` 的字节（`u8`） |
| `s[a..b]`、`s#[-3..]` | 字节切片，含从末尾形式 |
| `s + t`、`s += t` | 拼接 |
| `'${expr}'` | 插值 |
| `s.runes()`、`s.bytes()` | `[]rune` / `[]u8` 视图 |
| `s.contains(t)`、`s.starts_with(t)`、`s.ends_with(t)` | 测试 |
| `s.index(t)`、`s.last_index(t)` | 可选的位置 |
| `s.split(d)`、`s.split_nth(d, n)`、`s.rsplit(d)` | 拆分 |
| `s.trim_space()`、`s.trim(cutset)` | 修剪 |
| `s.to_upper()`、`s.to_lower()`、`s.capitalize()` | 大小写 |
| `s.replace(a, b)`、`s.replace_once(a, b)` | 替换 |
| `s.repeat(n)`、`s.reverse()` | 重复 / 字节反转 |
| `s.int()`、`s.f64()`、`s.bool()` | 失败时转换为零值 |
| `[]string.join(sep)` | 拼接字符串数组 |

## 练习

1. 打印你名字的字符数和字节数，并解释差别。
2. 写一个对 Unicode 文本正确反转字符串的函数。
3. 用 `strings.Builder` 在循环中构建逗号分隔的字符串 `1,2,3,4,5`。

## 下一步

[集合](ch08-04-by-example-collections.md)
