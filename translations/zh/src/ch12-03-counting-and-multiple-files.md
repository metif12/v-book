# Counting and Multiple Files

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

## 第 4 步：多个文件，以及不中断运行的错误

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

## 第 5 步：stdin 与退出码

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
