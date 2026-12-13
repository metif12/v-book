# 第 12 章：I/O 项目：构建 CLI 工具

命令行工具是真实程序最小而有用的形态：它读取
参数、打开文件、处理错误、写出输出，并返回 shell 可以据此行动的
退出码。本章构建一个这样的工具——`wordcount`，`wc` 的小型
克隆——并用它一次练习前面各章的所有内容。

完成的工具会统计文件或标准输入中的行数、单词数和字符数，
接受 `-l`、`-w` 和 `-c` 标志，在某个文件缺失时继续运行，
并在有失败时以非零码退出。每一部分都作为完整程序展示，
所以你可以在阅读时逐个运行。

## 我们要构建什么

```
wordcount/
  v.mod
  main.v
```

对这种规模的工具来说，一个文件就够了。`main.v` 包含计数逻辑、
参数解析器和 `fn main`；稍后会在旁边放一个测试文件。

## 项目设置

`v init` 创建模块文件和 hello-world 版的 `main.v`：

```bash
mkdir wordcount
cd wordcount
v init
```

它会写一个带项目名的 `v.mod`，以及一个打印
`Hello World!` 的 `main.v`。从这里开始，我们用自己写的代码替换 `main.v`，
并用 `v run .` 运行它。

## 基础

### 第 1 步：读取参数

`os.args` 是进程参数列表。索引 `0` 是可执行文件本身，
所以用户的参数从 `1` 开始：

```v
import os

fn main() {
	if os.args.len < 2 {
		println('usage: wordcount <file>')
		return
	}
	println('counting ${os.args[1]}')
}
```
```output
usage: wordcount <file>
```

不带参数运行，你会得到用法提示行。以
`wordcount notes.txt` 运行，`os.args[1]` 就是 `notes.txt`。

### 第 2 步：读取文件

`os.read_file` 返回 `!string`：文件内容或一个错误。
你必须处理结果——V 拒绝编译忽略错误的调用：

```v
import os

fn main() {
	path := 'sample.txt'
	os.write_file(path, 'the quick brown fox\njumps over the lazy dog\n') or { panic(err) }
	text := os.read_file(path) or { panic(err) }
	println(text)
}
```
```output
the quick brown fox
jumps over the lazy dog
```

`or { ... }` 块只在失败时运行，`err` 是其中的错误值。
`panic(err)` 停止程序并打印消息；真正的 CLI
会打印一行友好的信息然后退出，第 5 步就是这样做的。

### 第 3 步：统计行、单词和字符

朴素版本在两个有意思的地方出错。对一个以换行结尾的文件，
`split('\n')` 会多算一行，而 `split(' ')` 会把每段连续两个空格
当成一个空单词：

```v
fn main() {
	text := 'the quick brown fox\njumps over the lazy dog\n'
	println(text.split('\n').len)
	println(text.split_into_lines().len)
	println(text.split(' ').len)
	println(text.fields().len)
	println(text.len)
}
```
```output
3
2
8
9
44
```

`split_into_lines()` 按行结束符拆分，不会凭空造出一个空的最后
行。`fields()` 按任意连续空白拆分——空格、制表符、换行。
字符串上的 `len` 是字段：字节数。

把计数器包进结构体，让程序其余部分可以把它们当作一个值
传递：

```v
struct Stats {
mut:
	lines int
	words int
	chars int
}

fn count(text string) Stats {
	normalized := text.replace('\r\n', '\n')
	return Stats{
		lines: normalized.split_into_lines().len
		words: normalized.fields().len
		chars: text.len
	}
}

fn main() {
	s := count('one two\nthree\n')
	println('${s.lines} ${s.words} ${s.chars}')
}
```
```output
2 3 14
```

`replace` 在计数前规范化 Windows 行结束符。这不是
装饰：`split_into_lines()` 会去掉 `\r`，但 `fields()` 不会，所以
CRLF 文件会让每个单词末尾都粘上一个 `\r`。

### 第 4 步：多个文件，以及不中断运行的错误

`for` 循环加上 `or` 块中的 `continue`，给出了 CLI 的常见行为：
报告坏文件，保留好文件：

```v
import os

fn main() {
	os.write_file('a.txt', 'one two\nthree\n') or { panic(err) }
	for path in ['a.txt', 'missing.txt'] {
		text := os.read_file(path) or {
			println('cannot read ${path}')
			continue
		}
		println('${path}: ${text.len} bytes')
	}
}
```
```output
a.txt: 14 bytes
cannot read missing.txt
```

对于错误，生产环境的选择会是 `exit(1)`，但在中途退出会跳过
其余文件，所以工具会记录失败并在最后退出。

### 第 5 步：stdin 与退出码

没有文件参数时，Unix 过滤器会读取标准输入。
`os.get_raw_stdin()` 返回原始字节；`bytestr()` 把它们变成
字符串。该块是 `v no_run`，因为它等待输入结束——请用管道运行它，
而不是交互式运行：

```v no_run
import os

fn main() {
	data := os.get_raw_stdin()
	text := data.bytestr()
	println(text.fields().len)
}
```

`echo 'one two' | wordcount` 这样的管道输入会喂给它。注意
`get_raw_stdin` 等待输入结束——它是为管道和
重定向设计的，而不是提示符。对于交互式问题，可以改用
`os.input('name? ')`。

退出码是 CLI 向 shell 报告成功的方式。`exit(0)` 表示
成功，任何非零值表示失败，shell 会看到这个数字：
V 程序中的 `exit(3)` 会让 `$LASTEXITCODE`（PowerShell）或 `$?`（sh）为 3。
`exit` 之后的代码不可达，编译器会对此发出警告。

### 第 6 步：标志

真正的工具既读取路径，也读取选项。对每个参数做一次 `match`
对小工具来说就够了：

```v
struct Options {
mut:
	lines bool
	words bool
	chars bool
	files []string
}

fn parse(args []string) Options {
	mut o := Options{}
	for a in args {
		match a {
			'-l' { o.lines = true }
			'-w' { o.words = true }
			'-c' { o.chars = true }
			else { o.files << a }
		}
	}
	return o
}

fn main() {
	o := parse(['-l', 'a.txt', '-c'])
	println('${o.lines} ${o.words} ${o.chars} ${o.files}')
}
```
```output
true false true ['a.txt']
```

标准库还自带一个用于 GNU 风格解析器的 `flag` 模块；当选项列表
超过几个时，值得使用它。

### 第 7 步：完整的工具

把各部分拼起来——参数、文件或 stdin、错误报告以及
退出码：

```v no_run
import os

struct Stats {
mut:
	lines int
	words int
	chars int
}

fn (mut s Stats) add(text string) {
	normalized := text.replace('\r\n', '\n')
	s.lines += normalized.split_into_lines().len
	s.words += normalized.fields().len
	s.chars += text.len
}

fn count_file(path string, mut total Stats) ! {
	text := os.read_file(path)!
	total.add(text)
}

fn main() {
	paths := os.args[1..]
	mut total := Stats{}
	if paths.len == 0 {
		total.add(os.get_raw_stdin().bytestr())
	} else {
		mut failed := false
		for path in paths {
			count_file(path, mut total) or {
				eprintln('wordcount: ${err}')
				failed = true
				continue
			}
		}
		if failed {
			exit(1)
		}
	}
	println('${total.lines} ${total.words} ${total.chars}')
}
```

这个块被标记为 `v no_run`，因为它在没有参数启动时会读取 stdin
——在测试框架中运行它会永远等待输入。它仍会被 CI 编译，
你也可以自己运行它：

```bash
v run . notes.txt
echo 'one two' | v run .
```

`eprintln` 写入标准错误，所以错误行永远不会与标准输出上的计数
混在一起——计数仍然可以被管道传递。

## 测试计数代码

对于一个小函数，`assert` 就是整个测试框架：

```v
fn word_count(text string) int {
	return text.fields().len
}

fn main() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
	println('assertions passed')
}
```
```output
assertions passed
```

在项目中，每个 `test_` 函数放在 `_test.v` 文件中，由 `v test .`
运行它们：

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

这里有两个细节很重要。在这个 V 版本中，测试文件必须声明 `module main`
才能看到同目录文件中的函数——没有该声明，
`v test .` 会报告 `unknown function: word_count`。而且测试文件没有
`fn main`；`v test` 提供运行器。

```bash
v test .
```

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
