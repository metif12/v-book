# 第 19 章：工具链

`v` 命令是一个工具链，而不只是编译器。本章讲你实际会用到的
命令、每个命令做什么，以及它打印什么。

## 基础

### v fmt

格式化 V 源码。`v fmt` 把格式化后的源码写到标准输出，
所以真正改动文件的是 `-w`：

```bash
v fmt -w .                  # every V file here and below
v fmt -w main.v             # one file
cat main.v | v fmt          # from stdin, to stdout
v fmt -diff main.v          # show what would change
v fmt -l .                  # list the files that need formatting
v fmt -verify .             # check without writing: the CI form
```

`-verify` 和 `-c` 都会检查，`-c` 更快，`-verify` 更精确。保存时你想要的是 `-w`。
要让一段代码保持原样，用 `// vfmt off` 和 `// vfmt on` 包住它。

默认情况下 `v fmt` 还会把已移除的 `json` 模块迁移到 `json2`；传入
`-no-migrate-json2` 则不动导入。

### v vet

报告可疑的代码构造。它关注正确性和形态，而不是
编译，所以在 `v test` 之前运行它：

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

它也会标记空格缩进之类的风格疏漏，这使它成为尚未经过
`v fmt` 的文件的廉价第二双眼睛。

### v test

运行目录或文件的 `_test.v` 文件：

```bash
v test .
v test mymodule/mymodule_test.v
```

`test_` 函数会被自动调用，其中的 `assert` 会连同位置
记录失败。

#### 运行特定测试

`-run-only` 接受一个 glob 模式，只有匹配的 `test_` 函数会运行。
没有匹配函数的文件会被跳过：

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

Glob 支持 `*` 和 `?`——它们不是正则表达式。模式中的拼写错误
什么也匹配不到，而 V 仍会报告成功，所以请检查总数。

#### 更多测试选项

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

### v doc

根据文档注释生成模块的文档。模块是按名字指定的，
而不是指向路径：

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` 一次性渲染每个标准库模块的文档。
`-all` 包含私有声明，`-os cross` 记录每个平台的符号，
`-check-examples` 编译文档注释中的示例但不运行它们。

## 深入

### 通过编译器阅读代码

三个命令不必读取每个文件就能回答关于代码库的问题：

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`v ast` 不带 `-p` 时会写出 `site/main.json` 而不是打印。`v where`
接受一个种类（`fn`、`struct`、`method`、`enum`、`const`……）和一个名字，并
在 `-mod main` 把它限制在项目内时也会搜索 vlib。`v mod why`
每行打印一个模块，从项目一直到你问的那个；
对于没有任何东西导入的模块，它会如实说明，而这正是值得采取行动的情形。

### 覆盖率

覆盖率分两步：用 `-coverage` 编译、运行，然后读取
计数器。

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

两次运行之间删除覆盖率目录：计数器是追加写入的，所以
残留的旧目录会报告已经不存在的覆盖率。有时需要
`-no-skip-unused`，让只能通过反射到达的函数被编译进来并计入。

### 缩小编译器错误

`v reduce` 把一个失败的程序最小化为仍能
复现错误的最小源码：

```bash
v reduce -m 'unknown function' bad.v
```

不带 `-m` 时，它只寻找 C 编译错误，所以检查器错误需要
把文本传进去。结果落在当前文件夹的 `rpdc_<file>.v` 中。
把它与 `v bug` 搭配使用，后者会在 GitHub 上打开一个预填的 issue，
这样报告携带的是最小复现器，而不是你碰巧在编辑的文件。

### 项目卫生

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify` 在文档缺失时以非零码退出，这就是 CI 形式。
`v check-md` 编译 markdown 文件中的 V 示例——与本书自己的
`tools/code_check.vsh` 是同一想法——并报告损坏或未格式化的
代码块。`v bump` 找到 `v.mod`（或你指定的文件）中第一个看起来像版本的行
并递增它。

### 嵌入文件

`v bin2v` 把任意文件变成 V 常量，这样程序可以携带它的
图片和字体，而不是从磁盘读取：

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

生成的文件持有 `logo_png` 和 `logo_png_len`（私有常量，所以
请把它生成到使用它们的模块中）。不带 `-w` 时源码输出到
stdout。对于单个文件，`$embed_file('logo.png')` 在编译期做同样的事。

### 计时与重复

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

当你想知道两条命令哪个实际更便宜时，`v time` 就是答案。
`v repeat` 多次运行一条命令并报告均值和离散度，
`-w` 用于预热运行，`-s` 用于序列，`-m`/`-f` 用于 CI 的回归限制。
`v retry` 用于不稳定的网络调用或被占用的端口；`-r` 和 `-t` 改变其
限制，命令前的 `--` 让它自己的标志不被 V 的解析器处理。

### 与编程代理对话：v mcp

V 附带一个 Model Context Protocol 服务器，把编译器本身暴露为
工具：

```bash
v mcp tools                     # what it offers, and exit
v mcp serve                     # serve over stdio
v mcp install opencode          # write the client configuration
```

这些工具回答只有编译器能回答的问题：文件声明了什么
（`v_symbols`）、符号在哪里被使用（`v_references`）、代码是否通过类型检查
（`v_check`）、某个 stdlib 函数的签名是什么（`v_stdlib_doc`），以及
格式化器、重命名和受保护编辑工具。`v mcp serve --read-only` 不注册
任何写入工具，`v mcp install --print` 显示条目而不写入它。
它认识的客户端：opencode、claude-code、cursor、vscode、zed 和
gemini。

### 编译器附带的技能

编译器还携带代理技能——用于常见任务的简短指令集：

```bash
v skills list              # what is bundled and what is installed
v skills add v-tools       # install one for this project
v skills update            # refresh installed skills
v skills remove v-tools    # uninstall one
```

### 检查构建

`-check` 是一个构建标志：它扫描、解析并检查每个函数，而不
产生二进制文件。

```bash
v -check .          # the whole project
v -check main.v     # one file
```

它是“这还能编译吗”的快速答案，也是编辑器
保存时运行的东西。它抓不到只在 C 编译或链接阶段出现的错误
——那需要一次真正的构建。

### 交叉编译

V 可以从一台机器为其他操作系统和架构编译代码：

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[交叉编译与部署](ch21-cross-compilation-and-deployment.md)
涵盖生产构建和发布流水线。

### 性能分析

性能分析是一个构建标志，而不是命令。`-profile` 对
程序插桩，在它退出时写出一份报告，`-prof` 是更短的拼写：

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

报告有五列：调用次数、总时间、独占时间、平均
时间以及函数名。独占时间列展示程序实际把时间花在哪里，
也是应当排序的那一列：

```bash
sort -n -k3 profile.txt | tail
```

有用的搭档：

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

对于快速测量，程序内部的秒表通常就够了——
[性能与基准测试](ch22-performance-and-benchmarking.md)中有这个模式。

### 诊断：v doctor 与 v env

`v doctor` 打印 bug 报告需要的细节：编译器版本、git
状态、环境，以及它找到的 C 工具链。它还会标记不属于
`v` 可执行文件的 `vlib`，或不在 V 构建所用提交上的检出。

```bash
v doctor
```

`v env` 打印编译器使用的设置，每行一项，并附带变量未设置时
V 会回退到的值——`VEXE`、`VROOT`、`VOS`、
`VARCH`、`VMODULES`、`VTMP`。给一个名字就只得到它的值，这正是
shell 替换需要的，而 `-json` 把全部作为一个对象给出：

```bash
v env
v env VMODULES
v env -json
```

### 保持更新：v up 与 v clean

`v up` 从 GitHub 更新 V 编译器，然后检查自带的 TinyCC 是否有
更新，并在有变化时清理陈旧缓存：

```bash
v up
v up -prod      # build the updated compiler with optimizations
```

一次构建会在源码旁边留下以源码命名的可执行文件。`v clean`
精确删除那个名字，别的都不动：

```bash
v clean .                # remove the binary a `v .` build would write
v clean -n .             # show what it would do
```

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
| `v skills` | 这个编译器附带哪些代理技能？（`list`、`add`、`update`） |
| `v -check` | V 代码还能编译吗？ |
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

[第 20 章：最终项目：Web 应用](ch20-final-project.md)
