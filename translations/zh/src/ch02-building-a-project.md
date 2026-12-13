# 第 2 章：构建项目

程序不只是一个文件。一个 V 项目有目录布局、清单文件、格式化工具和测试——而 `v` 把这四样都给了你。本章会搭建你之后每个项目都会用到的工作流。

## 你将学到什么

- [项目结构](ch02-01-project-structure.md) - 文件夹、模块和入口点。
- [v.mod](ch02-02-vmod.md) - 项目清单及其依赖。
- [使用 v fmt 格式化](ch02-03-formatting.md) - 由工具写出的唯一规范风格。
- [使用 v test 测试](ch02-04-testing.md) - 一条命令即可运行的测试。

## 先尝一口

`v init` 在当前目录中搭建一个项目。它的 `main.v` 就是你已熟悉的程序：

```v
module main

fn main() {
    println('Hello World!')
}
```
```output
Hello World!
```

然后是本章的四条命令：

```bash
v run .        # run the project
v fmt -w .     # format it
v test .       # run its tests
v mod graph    # inspect its dependencies
```

## 如何阅读本章

- **初次接触 V：** 按顺序阅读这四页——它们层层递进。
- **来自其他语言：** 有意思的差异在于 V 的“一个目录一个模块”规则，以及除了 `v.mod` 之外没有包管理器文件。
- **正在新建项目：** [项目结构](ch02-01-project-structure.md)和 [v.mod](ch02-02-vmod.md)中的参考表格就够了。

## 小结

现在你有了一个能运行、能格式化、能自测的项目。下一章是语言本身。

## 下一步

[第 3 章：基本概念](ch03-common-concepts.md)
