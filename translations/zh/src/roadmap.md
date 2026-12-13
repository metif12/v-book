# V 学习路线图

一条贯穿本书的路径，从第一个 `println` 到可以交给别人使用的程序。每一步都标出了讲授它的章节，因此路线图和本书可以对照着读。

## V 开发者构建什么

V 是一门静态类型的编译型语言，用于构建可维护的软件，其标准库覆盖了程序所需的大部分内容。它编译为 C，因此二进制文件与 C 一样快，且无需安装运行时。开发者用它编写命令行工具、Web 服务、跨平台实用程序，以及必须与 C 交互的软件——驱动程序、内核、图形、嵌入式。

这份工作大体上就是任何编译型语言的工作：编写代码、保持结构简单、测试、做性能分析、交付一个二进制文件。V 的不同之处在于，从意图到机器码之间几乎没有中间层。

## 路径

按顺序完成各个阶段。每个阶段都以一个可以运行的东西结束。


```roadmap
Stage 1 — The language
  Install V and run your first program | ch01-01-installation
  Read a program out loud | ch01-02-hello-world
  Set up the workflow: v fmt and v test | ch02-building-a-project
  Learn the core concepts | ch03-common-concepts
  Model data with structs, enums and match | ch05-structs
  Split a program into modules | ch07-modules-and-packages
Stage 2 — Data and errors
  Arrays, maps and the methods that replace loops | ch08-collections
  ?T for a value that may not exist, !T for one that can fail | ch09-error-handling
  Stack, heap and the GC modes | ch04-ownership-and-memory
Stage 3 — Build something a stranger can use
  Tests first: _test.v and assert | ch11-testing
  Ship a command-line tool | ch12-io-project
  Closures, map, filter and sort with a comparator | ch13-functional-features
  Goroutines, channels and shared state | ch14-concurrency
  Routes, JSON, templates, middleware, static files | ch15-veb-web-framework
  Call C, and let C call you | ch16-c-interop
  Store data in SQL with the ORM | ch23-orm
Stage 4 — Go deeper
  Generics and comptime | ch17-advanced-features
  What the compiler checks, and what it cannot prove | ch24-formal-verification
  GC modes, autofree and what a profile says | ch18-memory-management
  Measure: stopwatches and v -profile | ch22-performance-and-benchmarking
  The toolchain: v -check, v clean, v doctor | ch19-tooling
  Cross-compile and ship one binary | ch21-cross-compilation-and-deployment
  A whole application | ch20-final-project
```


## 选择一条路线

上面的阶段对每个 V 程序都是共通的。接下来构建什么，取决于你想用 V 做什么，每条路线会用到本书的不同部分。

| 路线 | 所需知识 | 本书中的位置 |
|-------|---------------|--------------------|
| CLI 工具 | `os` 模块、参数、退出码、测试 | [I/O 项目](ch12-io-project.md)、[测试](ch11-testing.md) |
| Web 服务 | veb、JSON、SQL | [Veb](ch15-veb-web-framework.md)、[ORM](ch23-orm.md) |
| 系统与底层 | 内存、unsafe、C 互操作 | [C 互操作](ch16-c-interop.md)、[内存管理](ch18-memory-management.md) |
| 图形与游戏 | `gg`、`sokol`、UI 模块 | [高级特性](ch17-advanced-features.md) |
| 脚本与自动化 | `.vsh`、`os.exec`、`os.system` | [工具链](ch19-tooling.md) |
| 编译器与元编程 | 编译期 `$for`、`$if`、反射 | [高级特性](ch17-advanced-features.md)、[泛型](ch10-generics.md) |

## 项目，按难度排序

1. **一个单词计数器**——输入文件，输出表格。阶段 3。
2. **一个使用 veb 和 SQLite 的 JSON API**——路由、持久化、错误处理。阶段 3。
3. **一个静态站点生成器**——输入 Markdown，输出 HTML，外加一个 CLI。本书本身就是这样一个项目。
4. **一个聊天服务器**——goroutine、channel、一个端口。
5. **一个基准测试框架**——秒表、`v -profile`，以及一份可以拿给别人看的报告。阶段 4。

## 常见问题

**V 已经用于生产环境了吗？** V 尚未到 1.0，语言已经稳定，但在 1.0 冻结之前仍会有破坏性变更，而标准库在冻结之后会以不破坏兼容的方式增长。如果你依赖某个版本，请固定版本，并做好阅读变更日志的准备。

**V 到底擅长什么？** 快速且二进制文件小的程序、保持可读的代码，以及调用 C。如果一个项目是命令行工具、服务，或者必须与现有 C 库交互的机器部件，那就是 V 最擅长的场景。

**我能用 V 做 <thing> 吗？** 有使用 V 编写的 veb 应用、终端 UI、图形程序和操作系统组件。目前尚缺的是深入的包生态系统：标准库覆盖面很大，而 VPM 还很小，所以请为你原本打算安装的代码预留时间。

**读完这本书要多久？** V 的文档被设计成在一个周末内读完；本书更进一步，提供了更多示例和它们背后的推理。阅读并运行每一章需要几个晚上的时间，而不是几个小时。
