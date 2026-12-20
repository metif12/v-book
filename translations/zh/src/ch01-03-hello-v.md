# Hello, V!

一个稍微更有趣的程序：

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
    println('${name} is a great language.')
}
```
```output
Hello, V!
V is a great language.
```

把它保存为 `hello.v` 并运行：

```bash
v run hello.v
```

```text
Hello, V!
V is a great language.
```

## 字符串插值

单引号字符串中的 `${expr}` 会求值表达式并把结果转换为文本：

```v
fn main() {
    a := 42
    b := 3.14
    println('a = ${a}, b = ${b}')
    println('a + 10 = ${a + 10}')
}
```
```output
a = 42, b = 3.14
a + 10 = 52
```

任何表达式都可以，不只是变量名：算术运算、函数调用、字段访问。

对于普通变量，可以省略花括号：

```v
fn main() {
    name := 'V'
    println('Hello, $name!')
    println('Hello, ${name.to_upper()}!')
}
```
```output
Hello, $name!
Hello, V!
```

`$name` 是 `${name}` 的简写；更复杂的内容需要花括号。

## 插值会转换；`+` 不会

`+` 要求两边是相同的类型，所以数字不能直接与字符串拼接：

```v ignore
fn main() {
    n := 1
    println('n = ' + n) // does not compile: string + int
}
```

插值就是解决办法——它能转换任何类型：

```v
fn main() {
    n := 1
    println('n = ${n}')
}
```
```output
n = 1
```

## 变量

`:=` 声明变量并初始化它。类型会被推断：

```v
fn main() {
    name := 'V'
    version := 0.5
    is_awesome := true
    println('${name} v${version} is awesome: ${is_awesome}')
}
```
```output
V v0.5 is awesome: true
```

变量默认不可变——关于 `mut`，请参见
[变量与可变性](ch03-01-variables.md)。

## 插值会调用 `str()`

对于结构体，当它有 `str()` 方法时，`${value}` 会使用它：

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 1, y: 2}
    println('point: ${p}')
}
```
```output
point: (1, 2)
```

自定义类型就是这样漂亮地打印自己的——请参见
[方法](ch05-02-methods.md)。

## 下一步

[Hello World](ch01-04-by-example-hello-world.md)
