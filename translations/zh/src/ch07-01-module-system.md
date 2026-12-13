# 模块系统

一个 V 程序是一组模块。模块是共享同一命名空间的 `.v` 文件目录：
该目录中的每个声明都能看到其他所有声明，
无论它们住在哪个文件。导入连接模块，而模块名就是你在
点号之前写的东西。

这种设计就是 V 项目在增长时仍然可读的原因。你按职责把代码拆进
文件夹，每个文件夹获得一个命名空间，而文件只能
通过显式的 `import` 触达另一个文件夹。

## 基础

### 程序就是一个模块

每个 `.v` 文件都属于某个模块。入口点是 `main` 模块中的
`fn main()`，而没有模块声明的文件属于 `main`：

```v
fn main() {
    println('hello from module main')
}
```
```output
hello from module main
```

把声明写出来也是允许的，当一个文件不
明显是入口点时很有用：

```v
module main

fn main() {
    println('explicit module main')
}
```
```output
explicit module main
```

### 导入模块

`import` 把另一个模块带入文件。然后你通过模块名调用它的公开
声明：

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.max(2, 7))
}
```
```output
4.0
7
```

导入是按文件的，不是按项目的。同一模块中的另一个文件如果也想
使用 `math`，必须写自己的 `import`。

### 你自己的模块

模块就是代码旁边的一个目录：

```
my_project/
├── v.mod
├── main.v
└── calc/
    ├── calc.v
    └── extra.v
```

`calc/calc.v` 声明模块，并用 `pub` 标记外部可以使用什么：

```v ignore
module calc

pub const version = '1.0'

pub fn add(a int, b int) int {
    return a + b
}

fn secret() int {
    return 42
}
```

`calc/extra.v` 是同一模块中的第二个文件。它共享命名空间，所以
它无需导入任何东西就能调用 `add` 和 `secret`：

```v ignore
module calc

pub fn double(x int) int {
    return add(x, x)
}

pub fn answer() int {
    return secret()
}
```

`main.v` 通过模块名导入该目录：

```v ignore
import calc

fn main() {
    println(calc.add(2, 3))
    println(calc.double(4))
    println(calc.answer())
    println(calc.version)
}
```

### 运行项目

有两种不同的命令，差别很重要：

```bash
v run .          # compile every .v file in the main module directory
v run main.v     # compile just this file
```

`v run .` 是项目命令。如果 `main.v` 调用住在
`util.v` 中的辅助函数，只有 `v run .` 看得到它；`v run main.v` 会报告 `unknown function:
helper`。开发多文件程序时使用 `v run .`。

### 选择性导入与别名

完整导入不是唯一的形式。花括号把特定的名字带入
作用域，而 `as` 重命名模块：

```v
import math as m

fn main() {
    println(m.abs(-3))
}
```
```output
3
```

```v
import math { max, min }

fn main() {
    println(max(2, 7))
    println(min(2, 7))
}
```
```output
7
2
```

选择性导入仍然是模块导入——编译器会检查你列出的每个
名字都存在且是公开的。

### 子模块

模块目录内部的目录是子模块。它的模块名就是它自己的
目录名，而导入路径用点号连接它们：

```
shapes/
├── shapes.v          module shapes
└── circle/
    └── circle.v      module circle
```

```v ignore
// shapes/circle/circle.v
module circle

import math

pub fn area(r f64) f64 {
    return math.pi * r * r
}

pub fn name() string {
    return 'circle'
}
```

```v ignore
// main.v
import shapes.circle

fn main() {
    println(circle.area(2))
    println(circle.name())
}
```

导入路径是 `shapes.circle`，但你调用的名字是最后一段：
`circle.area`，而不是 `shapes.circle.area`。

### v.mod

`v.mod` 标记项目的根并描述它：

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

普通构建不需要它——`v run .` 没有它也能编译文件夹——
但 VPM、`v link` 和依赖解析会读取它，所以每个将要
共享或安装的项目都应该有它。`dependencies` 列表就是
不带参数运行 `v install` 时安装的东西。

### 模块初始化

模块可以声明 `fn init()`。它在模块被导入时运行一次，
在 `main` 之前：

```v ignore
// db/db.v
module db

fn init() {
    println('db ready')
}

pub fn connect() string {
    return 'connected'
}
```

让 `init` 保持小。它作为导入的副作用运行，这使它成为
调用者可能并不期望的工作的糟糕场所。

## 深入

- **每个模块一个命名空间。** 目录中的所有文件共享它。文件顺序
  无关紧要，`calc.v` 中的私有辅助函数可以从
  `extra.v` 调用。
- **模块名必须与目录名一致。** 一个 `calc` 目录中的
  文件写着 `module maths`，会失败并报 `bad module definition: main.v imports
  module "calc" but calc/calc.v is defined as module 'maths'`。
- **搜索路径**是项目文件夹、`vlib`（标准库）以及
  全局模块文件夹（VMODULES）。这就是为什么 `import math` 找到
  标准库，而 `import calc` 找到你的文件夹。
- **编译期位置常量。** `@MOD` 是当前模块名，`@FILE` 是当前文件路径：

  ```v
  fn main() {
      println(@MOD)
  }
  ```
```output
main
```

  在库模块中 `@MOD` 打印该模块名；在程序中它打印
  `main`。
- **文档遵循可见性。** `v doc calc` 打印模块的
  公开 API——`pub` 的常量、函数、类型和方法——这
  使它成为快速审阅模块实际暴露内容的方式。
- **不要复用标准库名字。** 一个名为 `math` 的本地模块
  会在 C 层面与 `vlib/math` 冲突（`conflicting types for 'math__abs'`）。
  选一个项目专属的名字。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 在名为 `calc` 的目录中写 `module maths` | `bad module definition: main.v imports module "calc" but calc/calc.v is defined as module 'maths'` | 让模块名等于目录名 |
| 辅助函数在 `util.v` 时运行 `v run main.v` | `unknown function: helper` | 使用 `v run .` |
| 导入模块却从不使用 | 警告：`module 'os' is imported but never used` | 移除导入，或写 `import os as _` |
| 用标准库的名字命名模块 | 构建时的 C 层面类型冲突 | 选择一个唯一的模块名 |
| 对 `import shapes.circle` 调用 `shapes.circle.area()` | 关于 `shapes` 的 `unknown function` | 调用 `circle.area()` |
| 忘记给要导入的函数加 `pub` | `function ... is private` | 把声明标记为 `pub` |

## 参考

| 形式 | 含义 |
|---|---|
| `module name` | 声明此文件的模块（`main` 可省略） |
| `import m` | 导入模块 `m`，以 `m.fn()` 调用 |
| `import m { a, b }` | 导入模块 `m`，把 `a` 和 `b` 带入作用域 |
| `import m as x` | 导入模块 `m`，以 `x.fn()` 调用 |
| `import parent.child` | 导入子模块，以 `child.fn()` 调用 |
| `pub fn f()` | 向其他模块导出函数 |
| `pub const c = 1` | 导出常量 |
| `pub struct S {}` | 导出类型 |
| `fn init()` | 模块被导入时运行一次 |
| `@MOD` / `@FILE` | 当前模块名 / 文件路径 |
| `v run .` | 构建并运行当前目录中的主模块 |
| `v run file.v` | 构建并运行单个文件 |
| `v doc m` | 打印模块 `m` 的公开 API |

## 练习

1. 创建一个带 `pub fn hello(name string) string` 的 `greet` 模块，从
   `main.v` 导入它，并用 `v run .` 运行项目。
2. 把一个程序拆成同一模块中的两个文件：`util.v` 中的私有辅助函数
   被 `main.v` 使用。确认 `v run main.v` 失败而 `v run .`
   成功。
3. 添加一个 `shapes/circle` 子模块，并以 `shapes.circle` 导入它。解释
   为什么调用是 `circle.area(2)` 而不是 `shapes.circle.area(2)`。

## 下一步

[可见性](ch07-02-visibility.md)
