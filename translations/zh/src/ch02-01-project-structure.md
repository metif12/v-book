# 项目结构

一个 V 项目就是一个目录。V 编译其中的 `.v` 文件，在子目录中查找模块，并在需要知道项目名称和依赖时读取根目录下的 `v.mod`。

## 最小的项目

```
my_project/
├── v.mod
└── main.v
```

```v
module main

fn main() {
    println('Hello World!')
}
```
```output
Hello World!
```

`module main` 声明此文件属于可执行模块；`fn main()` 是入口点。在文件夹内部，`v run .` 会构建并运行它。

## 模块就是目录

一个子目录就是一个模块，且 `module <name>` 必须与目录名一致：

```
my_project/
├── main.v
├── math/
│   └── vector.v     // module math
└── text/
    └── wrap.v       // module text
```

```v ignore
import math

fn main() {
    println(math.add(2, 3))
}
```

V 自己的标准库也遵循同样的规则：`vlib/os/` 就是 `module os`。模块搜索路径依次是项目文件夹、`vlib`、全局模块文件夹——这就是为什么本地模块会遮蔽同名的已安装包。

## v.mod

根目录下的清单文件。对单个文件来说它是可选的，而对任何要发布或依赖包的项目都很有用——请参见 [v.mod](ch02-02-vmod.md)。

## 测试与代码放在一起

以 `_test.v` 结尾的文件属于同一个模块，由 `v test .` 运行：

```
my_project/
├── math/
│   ├── vector.v
│   └── vector_test.v
```

## 创建项目

```bash
v init
```

`v init` 在当前目录中搭建一个项目（它会问几个问题）：一个包含 Hello World 的 `main.v`、一个以文件夹命名的 `v.mod`，以及一个 `.gitignore`。`v new my_project` 会在新文件夹中做同样的事。如果你还想要供 AI 编程代理使用的 `AGENTS.md`，请加上 `--agents-md`。

## 一个真实的例子：本书

```
v-book/
├── v.mod                # the project manifest
├── src/                 # the book's Markdown pages
├── site/                # the site generator (V)
├── tools/               # CI gates (V scripts)
├── static/              # CSS, JS, images
└── translations/        # 16 translated editions
```

`v run site` 运行 `site/` 中的生成器，它和其他可运行项目一样，是一个带有 `main.v` 的文件夹。

## 深入

- `v run <dir>` 运行某个目录的 `main.v`——当前目录用 `v run .`。
- 只有同一目录中的文件共享一个模块；导入可以跨越目录。
- 平台相关代码放在 `*_windows.v`、`*_linux.v` 文件中——V 会自动选择正确的文件。
- 扩展名为 `.vsh` 的脚本是可运行的工具，而不是项目模块——`tools/code_check.vsh` 就是这样工作的。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 在名为 `bar` 的目录中写 `module foo` | 导入解析不到任何东西 | 重命名目录或模块 |
| 一个模块中有两个 `main` 函数 | 编译错误 | 每个程序只有一个入口点 |
| 在子目录中运行 `v run` | 它只构建该文件夹，没有入口点时会失败 | 从项目根目录运行 |

## 练习

1. 用 `v init` 创建一个项目，添加一个 `greet/` 模块，并从 `main.v` 导入它。
2. 先从根目录运行 `v run .`，再在 `greet/` 内部运行，比较结果。
3. `v test .` 在哪里查找测试？

## 下一步

[v.mod](ch02-02-vmod.md)
