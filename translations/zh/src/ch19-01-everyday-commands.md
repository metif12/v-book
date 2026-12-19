# Everyday Commands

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
