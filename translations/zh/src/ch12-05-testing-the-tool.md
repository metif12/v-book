# Testing the Tool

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
