# Hello, World!

每本书都从第一个程序开始：

```v
fn main() {
    println('Hello, World!')
}
```
```output
Hello, World!
```

把它保存为 `hello.v`，然后运行：

```bash
v run hello.v
```

## 这个程序由什么组成

- `fn main()` - 入口点。每个可执行程序都恰好有一个 `main`
  函数；V 从这里开始，并在它返回时结束。
- `println(...)` - 一个内置函数，打印它的参数和一个换行符。
- `'Hello, World!'` - 字符串字面量。V 的字符串用单引号书写。

## 用不同方式运行

| 命令 | 作用 |
|---|---|
| `v run hello.v` | 在内存中编译并立即运行 |
| `v hello.v` | 构建 `hello.exe`（Windows）或 `hello` |
| `v -o hello.exe hello.v` | 用指定的名称构建 |
| `v -o hello.c hello.v` | 停在 C 阶段，写出生成的源码 |

最后一个值得看一次：V 通过 C 编译。`hello.v` 变成 C，再由 C 编译器构建出可执行文件。这就是 V 编译快、同时又能产出小型原生二进制文件的原因。

## 打印到 stderr

`println` 写入标准输出；`eprintln` 写入标准错误，诊断信息应当写在那里：

```v
fn main() {
    println('Hello, World!')
    eprintln('and this goes to stderr')
}
```
```output
Hello, World!
and this goes to stderr
```

两行都会出现在终端里，但 shell 可以把它们分别重定向
（`program > out.txt 2> err.txt`）。

## 注释

```v
fn main() {
    // a single-line comment
    /*
    a block comment
       /* it can nest */
    */
    println('Hello, World!') // at the end of a line
}
```
```output
Hello, World!
```

## 一个小变体

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
}
```
```output
Hello, V!
```

`${...}` 可以把任意表达式插值到字符串中。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 缺少 `fn main()` | 链接器找不到入口点 | 加上它 |
| 写了 `main()` 却没有 `fn` | 解析错误 | `fn main() { ... }` |
| 括号不匹配 | 指向该行的解析错误 | 数一数 `(` 和 `)` |
| 在别的文件夹里运行 `v run` | 找不到文件 | 传入路径，或先 `cd` |

## 练习

1. 修改问候语，用 `v run` 运行它。
2. 用 `v` 构建它，并运行生成的可执行文件。
3. 写一个程序，把你的名字打印到 stdout，把一条警告打印到 stderr。

## 下一步

[Hello, V!](ch01-03-hello-v.md)
