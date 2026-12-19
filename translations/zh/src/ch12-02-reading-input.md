# Reading Input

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
