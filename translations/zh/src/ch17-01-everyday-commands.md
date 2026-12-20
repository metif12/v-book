# 日常命令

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

## v vet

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

## v test

运行目录或文件的 `_test.v` 文件：

```bash
v test .
v test mymodule/mymodule_test.v
```

`test_` 函数会被自动调用，其中的 `assert` 会连同位置
记录失败。

### 运行特定测试

`-run-only` 接受一个 glob 模式，只有匹配的 `test_` 函数会运行。
没有匹配函数的文件会被跳过：

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

Glob 支持 `*` 和 `?`——它们不是正则表达式。模式中的拼写错误
什么也匹配不到，而 V 仍会报告成功，所以请检查总数。

### 更多测试选项

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

#### 保持更新：v up 与 v clean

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

默认情况下，构建按模块缓存：未变化的模块复用其解析后的
声明和原生对象，这就是项目的第二次构建快得多的原因。
`-nocache` 对单次构建禁用该行为，当你怀疑缓存陈旧时，
`v wipe-cache` 会移除它。（旧的 `-usecache` 标志已被移除：
缓存就是默认开启的。）

## v doc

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
## 通过编译器阅读代码

三个命令不必读取每个文件就能回答关于代码库的问题：

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`v ast` 不带 `-p` 时会写出 `site/main.json` 而不是打印。`v where`
接受一个种类（`fn`、`struct`、`method`、`enum`、`const`……）和一个名字；
除非 `-mod main` 把它限制在项目内，否则它也会搜索 vlib。`v mod why`
每行打印一个模块，从项目一直到你问的那个；
对于没有任何东西导入的模块，它会如实说明，而这正是值得采取行动的情形。

## 项目卫生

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

## 嵌入文件

`v bin2v` 把任意文件变成 V 常量，这样程序可以携带它的
图片和字体，而不是从磁盘读取：

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

生成的文件持有 `logo_png` 和 `logo_png_len`（私有常量，所以
请把它生成到使用它们的模块中）。不带 `-w` 时源码输出到
stdout。对于单个文件，`$embed_file('logo.png')` 在编译期做同样的事。

## 检查构建

`-check` 是一个构建标志：它扫描、解析并检查每个函数，而不
产生二进制文件。

```bash
v -check .          # the whole project
v -check main.v     # one file
```

它是“这还能编译吗”的快速答案，也是编辑器
保存时运行的东西。它抓不到只在 C 编译或链接阶段出现的错误
——那需要一次真正的构建。

## 交叉编译

V 可以从一台机器为其他操作系统和架构编译代码：

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[交叉编译与部署](ch18-cross-compilation-and-deployment.md)
涵盖生产构建和发布流水线。

