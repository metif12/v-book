# 第 17 章：工具链

`v` 命令是一个工具链，而不只是编译器。本章讲你实际会用到的
命令、每个命令做什么，以及它打印什么。


## 本章内容

- [日常命令](ch17-01-everyday-commands.md)
- [调试与脚本](ch17-02-debugging-and-scripts.md)
- [转储表达式](ch17-03-dumping-an-expression.md)
- [GPU 着色器](ch17-04-gpu-shaders.md)
- [Working with Coding Agents](ch17-05-working-with-coding-agents.md)

## 包与工具

模块从 [VPM](https://vpm.url4e.com) 安装到 `~/.vmodules`：

```bash
v install mymodule
v install --local mymodule              # into the project instead
v list                                  # what is installed
v outdated                              # what has an update
v update mymodule                       # update one
v upgrade                               # update everything
v remove mymodule                       # uninstall
v search mymodule                       # search the registry
v show mymodule                         # details of a published module
v mod why mymodule                      # why a module is in the build graph
```

为项目解析的依赖记录在 `v.mod.lock` 中，而
`v install --locked` 拒绝以不同方式解析它们。

`v link` 把当前项目符号链接到 `~/.vmodules`，这就是你
同时开发和使用一个模块的方式。`v unlink` 撤销它。

`v tool NAME` 按名字构建并运行工具模块，就像导入会
解析它一样——无需记住路径：

```bash
v tool greet        # run ~/.vmodules/greet, or a checkout beside the project
v tool              # list the tool modules V can see
```

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 运行 `v fmt` 并期望文件改变 | 格式化后的源码被打印出来 | 使用 `v fmt -w` |
| 把 `v fmt -c` 当作唯一的 CI 关卡 | 它比 `-verify` 更快但不那么精确 | 在 CI 中使用 `-verify` |
| `-run-only` 中拼写错误 | 没有匹配项，V 仍以 0 个测试报告成功 | 检查模式和总数 |
| 期望 `v -check` 抓住 C 错误 | 只解析和检查 V 代码 | 也做一次真正的构建 |
| 在 CI 流水线中运行 `v up` | 它会在构建过程中改变编译器 | 固定版本 |
| 把 `v doctor` 当作 bug 报告中的可选内容 | 它携带 vlib/编译器不匹配的警告 | 整段粘贴 |
| 在脚本中运行 `v watch` | 它会持续运行并在每次变化时重跑 | 在终端中运行它 |
| 复用覆盖率目录 | 计数器会追加，所以报告是陈旧的 | 两次运行之间删除它 |
| 在脚本中解析带颜色的诊断信息 | ANSI 转义序列会污染文本 | 用 `-nocolor`，或用 `-json-errors` 获得结构 |
| 以为 `v mcp install` 需要令牌 | 条目只写明编译器，仅此而已 | 无需配置 |

## 参考

| 命令 | 它回答什么 |
|---|---|
| `v fmt` | 源码格式化了吗？（`-w`、`-diff`、`-l`、`-verify`、`-c`） |
| `v vet` | 有什么看起来可疑吗？（`-W`、`-F`、`-I`、`-r`、`-p`） |
| `v test` | 测试通过了吗？（`-run-only`、`-stats`、`VTEST_ONLY`） |
| `v doc` | 这个模块记录了什么？（`-all`、`-f`、`-o`、`-os cross`） |
| `v ast` | 这个文件的形状是什么？（`-p` 把 JSON 输出到 stdout） |
| `v where` | 这个符号在哪里声明？（`-mod`、`-dir`、`-vis`） |
| `v mod why` | 什么导入这个模块？ |
| `v reduce` | 仍然失败的最小源码是什么？ |
| `v cover` | 测试运行执行了什么？（`-H`、`--uncovered`、`--lcov`） |
| `v missdoc` | 哪些公开函数缺少文档注释？（`-p`、`--verify`） |
| `v check-md` | 这个 Markdown 中的 V 代码块能编译吗？ |
| `v bump` | 把 `v.mod` 中的版本向前推进（`--patch`、`--minor`、`--major`） |
| `v bin2v` | 把这些文件嵌入为 V 常量 |
| `v time`、`v repeat`、`v retry` | 它要多久，是否不稳定？ |
| `v mcp` | 编程代理如何与这个编译器对话？（`serve`、`tools`、`install`） |
| `v skills` | 这个编译器附带哪些代理技能？（`list`、`add`、`update`、`remove`、`path`） |
| `v -check` | V 代码还能编译吗？ |
| `v -json-errors`、`v -agent-errors` | 工具能把诊断信息读成 JSON 吗？（agent 形式隐含 JSON 形式） |
| `v -color`、`v -nocolor` | 诊断信息应保留 ANSI 颜色吗？ |
| `v -profile` | 程序把时间花在哪里？ |
| `v doctor`、`v env` | 这个安装正在做什么？ |
| `v up`、`v clean` | 更新编译器、移除构建残留 |
| `v install`、`v list`、`v outdated`、`v update`、`v upgrade`、`v remove` | 包管理 |
| `v link`、`v unlink` | 把本地检出当作已安装模块使用 |
| `v tool` | 按名字运行工具模块 |

## 练习

1. 在一个项目中运行 `v fmt -l .`，用 `-w` 格式化其中一个列出的文件，确认它从列表中消失。
2. 添加两个 `test_` 函数，让其中一个失败，并用 `-run-only` 只运行另一个。
3. 用 `-profile profile.txt` 编译一个小程序，然后按独占时间对报告排序，说出最慢的函数。

## 下一步

[第 18 章：交叉编译与部署](ch18-cross-compilation-and-deployment.md)
