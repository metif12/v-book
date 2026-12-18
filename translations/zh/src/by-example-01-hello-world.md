# Hello World

每个 V 程序都有起点。本页用示例走完整个仪式——文字讲解见 [Hello, World!](ch01-02-hello-world.md)。

## 最小的程序

```v
fn main() {
	println('Hello, World!')
}
```
```output
Hello, World!
```

`main` 是入口点，`println` 向标准输出写一行。

## 一行中的值

字符串插值在单引号内使用 `${...}`：

```v
fn main() {
	name := 'V'
	println('Hello, ${name}!')
	println('2 + 3 = ${2 + 3}')
}
```
```output
Hello, V!
2 + 3 = 5
```

## 注释

```v
// A comment on its own line.
fn main() {
	/* A block comment
	   can span lines. */
	println('still runs') // and one at the end of a line
}
```
```output
still runs
```

## 语句按顺序执行

花括号把语句分组，没有分号，`main` 从上到下执行它们：

```v
fn main() {
	println('first')
	println('second')
}
```
```output
first
second
```

## 下一步

继续阅读 [变量与类型](by-example-02-variables-and-types.md)，或者读 [第 1 章：入门](ch01-getting-started.md) 了解完整的故事。
