# 附录 B：运算符

V 拥有你在 C 系语言中期望的运算符集合，但有自己的几条规则：运算不会隐式转换类型，`&&`/`||` 会短路。

## 算术

```v
fn main() {
    println(1 + 2 * 3)
    println(7 / 2)
    println(7 % 2)
    println(2 ** 10)
}
```
```output
7
3
1
1024
```

| 运算符 | 含义 |
|---|---|
| `+` | 加法（也用于字符串拼接） |
| `-` | 减法 |
| `*` | 乘法 |
| `/` | 除法——对整数截断 |
| `%` | 取余（模） |
| `**` | 幂（0.5.x 新增） |

操作数必须类型相同：`1 + 2.0` 无法编译。请显式转换（`f64(1) + 2.0`）。

## 字符串

```v
fn main() {
    name := 'V'
    mut s := 'Hello, ' + name
    s += '!'
    println(s)
}
```
```output
Hello, V!
```

`+` 拼接字符串；`+=` 追加。没有字符串重复运算符。

## 比较

| 运算符 | 含义 |
|---|---|
| `==` | 等于 |
| `!=` | 不等于 |
| `<` | 小于 |
| `>` | 大于 |
| `<=` | 小于或等于 |
| `>=` | 大于或等于 |

比较返回 `bool`，并要求同类型的可比较操作数。

## 逻辑

```v
fn boom() bool {
    println('boom')
    return true
}

fn main() {
    println(1 < 2)
    println(1 == 2)
    println(false && boom())
    println(true || boom())
}
```
```output
true
false
false
true
```

| 运算符 | 含义 |
|---|---|
| `&&` | 逻辑与 |
| `\|\|` | 逻辑或 |
| `!` | 逻辑非 |

`boom()` 从不运行：左侧操作数已经决定了结果。这就是短路。

## 位运算

```v
fn main() {
    println(10 & 6)
    println(10 | 6)
    println(10 ^ 6)
    println(~10)
    println(1 << 4)
    println(16 >> 2)
}
```
```output
2
14
12
-11
16
4
```

| 运算符 | 含义 |
|---|---|
| `&` | 按位与 |
| `\|` | 按位或 |
| `^` | 按位异或 |
| `~` | 按位取反 |
| `<<` | 左移 |
| `>>` | 右移 |

这些作用于整数类型。

## 赋值

```v
fn main() {
    mut x := 10
    x += 5
    x -= 3
    x *= 2
    x /= 4
    x %= 4
    println(x)
    mut bits := 12
    bits &= 10
    bits |= 1
    bits ^= 15
    bits <<= 2
    bits >>= 1
    println(bits)
}
```
```output
2
12
```

| 运算符 | 含义 |
|---|---|
| `=` | 赋给已存在的变量 |
| `:=` | 声明并初始化 |
| `+=` `-=` `*=` `/=` `%=` | 算术并赋值 |
| `&=` `\|=` `^=` `<<=` `>>=` | 位运算并赋值 |

## 自增与自减

`++` 和 `--` 是语句，不是表达式：

```v
fn main() {
    mut i := 0
    i++
    i++
    i--
    println(i)
}
```
```output
1
```

## 成员判断与区间

```v
fn main() {
    println(3 in [1, 2, 3])
    println('a' in {'a': 1})
    for i in 0 .. 3 {
        println(i)
    }
}
```
```output
true
true
0
1
2
```

| 运算符 | 含义 |
|---|---|
| `in` | 数组成员关系或映射键 |
| `is` | 类型测试（接口和和类型） |
| `..` | 区间，不含上界 |

## 实践中的优先级

拿不准时就加括号。这些表达式展示 V 实际如何分组——打印出的值就是答案：

```v
fn main() {
    println(1 + 2 * 3)
    println(1 << 2 + 1)
    println(1 & 3 == 3)
    println(true || false && false)
}
```
```output
7
5
false
true
```

## 不是运算符

V 没有三元 `? :`——请改用 `if` 表达式：

```v
fn main() {
    n := 5
    println(if n % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
odd
```

`&`（取地址）和 `*`（解引用）在[引用](ch04-04-references.md)中讲解。

## 下一步

[附录 C：V 语法参考](appendix-c-syntax-reference.md)
