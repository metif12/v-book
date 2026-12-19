# 第 12 章：I/O 项目：构建 CLI 工具

命令行工具是真实程序最小而有用的形态：它读取
参数、打开文件、处理错误、写出输出，并返回 shell 可以据此行动的
退出码。本章构建一个这样的工具——`wordcount`，`wc` 的小型
克隆——并用它一次练习前面各章的所有内容。

完成的工具会统计文件或标准输入中的行数、单词数和字符数，
接受 `-l`、`-w` 和 `-c` 标志，在某个文件缺失时继续运行，
并在有失败时以非零码退出。每一部分都作为完整程序展示，
所以你可以在阅读时逐个运行。

## In this chapter

- [The Project](ch12-01-the-project.md)
- [Reading Input](ch12-02-reading-input.md)
- [Counting and Multiple Files](ch12-03-counting-and-multiple-files.md)
- [Flags and the Complete Tool](ch12-04-flags-and-the-complete-tool.md)
- [Testing the Tool](ch12-05-testing-the-tool.md)

## 深入

**字节不是字符。** `text.len` 数的是 UTF-8 字节，所以 `'héllo'` 是
6 字节但 5 个字符。`len_utf8()` 数码点：

```v
fn main() {
	s := 'héllo'
	println(s.len)
	println(s.len_utf8())
}
```
```output
6
5
```

对于 `wc -c` 的克隆，字节是对的；对于 UI 中的“字符”，请使用
`len_utf8()`。两者都不数字形簇——带肤色
修饰符的 emoji 是多个码点——这就是 `graphemes()` 存在的原因。

**行结束符。** `split_into_lines()` 接受 `\n`、`\r\n` 和 `\r`，并
丢弃终止符。`fields()` 只把空格、制表符和换行当作
空白，所以一个多出来的 `\r` 会粘在单词上。尽早规范化。

**流式读取大文件。** `os.read_file` 把整个文件加载到内存。
对于数 GB 的日志，请一次读一个缓冲区：

```v
import os

fn main() {
	path := 'data.txt'
	os.write_file(path, 'abcdefghij') or { panic(err) }
	mut f := os.open(path) or { panic(err) }
	mut total := 0
	mut buf := []u8{len: 4}
	for {
		n := f.read(mut buf) or { break }
		if n == 0 {
			break
		}
		total += n
	}
	f.close()
	println(total)
}
```
```output
10
```

`read` 填充缓冲区并返回它读取的字节数；`0` 表示文件
结束。同一个程序可以扫描缓冲区中的 `\n` 来统计行数，
而无需持有整个文件。

**按行读取。** 当行是单位时，`os.read_lines` 是简短
形式——它会去掉行终止符：

```v
import os

fn main() {
	os.write_file('lines.txt', 'alpha\nbeta\n') or { panic(err) }
	lines := os.read_lines('lines.txt') or { panic(err) }
	println(lines.len)
	println(lines[0])
}
```
```output
2
alpha
```

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| `text.split('\n').len` | 文件以换行结尾时会多算一行 | `text.split_into_lines().len` |
| `text.split(' ').len` | 连续空格、制表符和换行会被算成空单词 | `text.fields().len` |
| `os.read_file(path)` 没有处理 | 编译错误：`os.read_file() returns !string, so it should have either an or {} block, or ! at the end` | 加上 `or { ... }` 或 `!` |
| `fn main() !` | 编译错误：`function main cannot return values` | 在 `main` 中处理错误，或把逻辑移进返回 `!` 的辅助函数 |
| `exit()` 之后的代码 | 警告：`@[noreturn]` 调用之后有不可达代码 | 删掉它，或重构 |
| 在 `defer` 中处理错误 | 编译错误：`defer` 块内不允许传播错误 | 在那里处理错误：`os.rm(path) or {}` |
| `_test.v` 文件看不到同目录函数 | `v test` 报告 `unknown function` | 在两个文件中都声明 `module main`，或把代码移进具名模块 |

## 参考

| API | 签名（按用法） | 备注 |
|---|---|---|
| `os.args` | `[]string` | `[0]` 是可执行文件 |
| `os.read_file(path)` | `!string` | 整个文件读入内存 |
| `os.read_lines(path)` | `![]string` | 去掉终止符 |
| `os.write_file(path, text)` | `!` | 创建或截断 |
| `os.open(path)` | `!File` | 用于流式读取 |
| `os.get_raw_stdin()` | `[]u8` | 来自标准输入的字节 |
| `os.input(prompt)` | `string` | 交互式一行 |
| `exit(code)` | noreturn | 进程退出状态 |
| `eprintln(s)` | - | 标准错误 |
| `text.split_into_lines()` | `[]string` | 处理 `\n`、`\r\n`、`\r` |
| `text.fields()` | `[]string` | 按任意空白拆分 |
| `text.len` / `text.len_utf8()` | `int` | 字节 / 码点 |

## 练习

1. 添加一个 `-L` 标志，只打印最长行的长度，使用
   `os.read_lines` 和循环。
2. 让 `wordcount` 在总计之前打印每个文件的一行，像
   `a.txt: 2 5 24` 这样，并把总计保留在最后。
3. 给工具一个 `--help` 标志，打印用法并以代码
   `0` 退出，并让错误的标志以代码 `2` 退出。

接下来，[第 13 章：函数式特性](ch13-functional-features.md)转向
V 的函数式一面。
