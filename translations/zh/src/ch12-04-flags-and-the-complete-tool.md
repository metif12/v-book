# Flags and the Complete Tool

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

## 第 7 步：完整的工具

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
