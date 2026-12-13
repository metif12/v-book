# 使用 v fmt 格式化

一旦有工具强制实施，格式就不再是风格问题。`v fmt` 会把 V 文件重写为规范形态，而 V 工具链期望每个文件都处于该形态：编译器、`v vet` 和标准库对此的看法完全一致。

## 运行它

`v fmt` 读取一个文件或目录，并把格式化后的源码写到标准输出。要修改文件，传入 `-w`：

```bash
cat main.v | v fmt          # from stdin, to stdout
v fmt main.v                # the formatted source on stdout
v fmt -w main.v             # rewrite the file
v fmt -w .                  # every V file in this directory and below
v fmt -diff main.v          # show what would change
```

若只想检查而不改动任何东西——CI 任务需要的形式——请使用 `-verify`，或更快的 `-c`：

```bash
v fmt -verify .
```

文档建议把编辑器配置为每次保存时运行 `v fmt -w`。一次运行很便宜，通常不到 30 毫秒，所以没什么好等的。

## 它修复什么

用制表符缩进、二元运算符两侧加空格、逗号后加一个空格、声明之间空一行。通不过检查的文件，是别人读不了的文件：

```v
struct Config {
mut:
	debug bool
	path  string
}

fn describe(c Config) string {
	return 'debug=${c.debug} path=${c.path}'
}

fn main() {
	c := Config{
		debug: true
		path:  '/tmp/app'
	}
	println(describe(c))
	assert describe(c) == 'debug=true path=/tmp/app'
}
```
```output
debug=true path=/tmp/app
```

## V 强制的风格

- 缩进使用制表符。
- 字段对齐交给 `v fmt`：同一结构体的连续行会对齐。
- 短函数可以把大括号留在同一行，只要整个函数体是一条能放进 100 列的语句：
  `fn add(a int, b int) int { return a + b }`。
- 字符串字面量可以用单引号或双引号；内部含有单引号的字符串使用双引号。
- 导入会分组：先标准库，再第三方。

```v
fn shout(s string) string {
	return s.to_upper()
}

fn main() {
	println(shout('hello formats'))
}
```
```output
HELLO FORMATS
```

绝不应被触碰的代码块——手工排版的表格、带刻意空白的字符串——用注释包起来：

```v ignore
// vfmt off

some code   that keeps   its shape

// vfmt on
```

`v vet` 是另一个命令：它报告可疑的构造——被遮蔽的变量、未使用的结果——关注的是正确性而不是形态。

## v vet

`v vet` 对文件或目录运行编译器自带的静态检查：

```bash
v vet .
```

`v vet` 是在 `v test` 之前要运行的检查，因为它能抓住编译器允许忽略的那类错误。

## 编辑器集成

大多数编辑器只需一个设置就能在保存时格式化；要找的设置是 `v fmt -w`。真正重要的规则在哪里都一样：绝不手工排版，并在提交拉取请求之前运行 `v fmt -verify .`。

## 练习

1. 拿一个混用制表符和空格的文件，对它运行 `v fmt -w`，然后对结果执行 `git diff`。
2. 在你自己的项目中运行 `v fmt -verify .`，并记下输出。
3. 用 `// vfmt off` 和 `// vfmt on` 包住一个代码块，运行 `v fmt -w`，确认该块保持了原样。
4. 对一个含有未使用变量的文件运行 `v vet`，读一读它说了什么。
