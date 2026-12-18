# 附录 G：V 的制作方式

V 是用 V 写的。你运行的编译器是一个能编译自身的 V 程序——这种性质称为*自举*（self-hosting）——整个工具链以可阅读的源码形式发布。

## 流水线

编译器把文本变成另一个程序。V 分阶段完成，每个阶段是 `vlib/v/` 下的一个目录：

| 阶段 | 目录 | 工作 |
|---|---|---|
| 扫描 | `scanner/`、`token/` | 把源码文本拆成 token |
| 解析 | `parser/` | 构建语法树 |
| 检查 | `checker/` | 类型检查并报告错误 |
| 变换 | `transform/`、`markused/` | 重写并裁剪语法树 |
| 生成 | `gen/` | 输出目标语言 |

运行这条流水线的编译器是 **V3**，它自 V 0.5.3 起就是默认编译器。
旧的兼容编译器及其 `-new-compiler` 标志已在该版本中移除。

输出进入 `gen/` 中的某个后端：

- `gen/c/` - 主要的 C 后端：V 源码变成 C，再由 C 编译器构建二进制文件。
- `gen/js/` - `-b js` 的 JavaScript 输出。
- `gen/amd64/`、`gen/arm64/` - 原生机器码后端。
- `gen/wasm/` - WebAssembly。
- `gen/v/` - 一个 V 到 V 的生成器。

默认情况下，V 使用自带的 TCC 通过 C 编译以实现快速构建；`-cc gcc` 或 `-cc clang` 切换 C 编译器，`-b js` 或 `-b native` 切换后端。

你可以自己查看生成的 C：

```bash
v -o program.c program.v    # write the C instead of a binary
```

对编译器自己的源码运行同样的命令，就得到编译器的 C 代码——下面的引导文件就是这样产生的。

## 引导与 v self

`vc/v.c` 是编译器的 C 版本，生成后提交在仓库中。它的存在是为了在任何 V 编译器存在之前，先由一个普通的 C 编译器构建 V：

1. 一个 C 编译器把 `vc/v.c` 构建成可用的 `v`。
2. 这个 `v` 编译真正的 V 源码。
3. `./v self` 用它自己的源码重建编译器。

## 命令行工具

| 目录 | 它是什么 |
|---|---|
| `cmd/v/` | `v` 前端：参数解析与分派 |
| `cmd/tools/` | 子命令背后的工具：`vpm`、`vcreate`（`v new`/`v init`）、`vdoc` 等 |
| `vlib/v/driver/` | 编译器驱动程序：运行流水线和各后端 |

这些工具是普通的 V 程序：`v install` 运行 `vpm` 工具，就像本书自己的 `tools/` 脚本一样。

## 测试套件就是规范

V 还没有正式的语言规范。参考是 `doc/docs.md` 加上编译器的测试：

- `vlib/v/tests/` - 语言行为，每个特性一个小程序。
- `vlib/v/parser/tests/`、`vlib/v/checker/tests/` - 期望的诊断信息。
- `vlib/v/slow_tests/` - 更大、更慢的用例。

当文档与实现不一致时，以编译器及其测试为准——这就是本书中每个说法都对照编译器核对过的原因。

## 阅读源码

编译器足够小，可以浏览：

1. 从 `cmd/v/v.v` 开始——入口点。
2. 跟踪一条命令，例如 `v run file.v`，进入 `vlib/v/driver/`。
3. 按 `scanner` → `parser` → `checker` → `gen/c` 的顺序阅读。

`vlib/` 下的每个模块都遵循本书所教的同一规则：一个目录就是一个模块，且 `module <name>` 与它一致。

## 下一步

[附录 H：练习](appendix-h-exercises.md)
