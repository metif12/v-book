# The Build and the Assertion

单一最大的收益通常是发布构建：

```bash
v -prod -o bench bench.v
```

第二个更小的旋钮是垃圾回收器，用 `-gc` 选择。默认是
标准模式的 Boehm；`v help build-c` 列出各变体：

| 模式 | 帮助文本怎么说 |
|---|---|
| （默认）`-gc boehm` | 默认垃圾回收器 |
| `-gc boehm_full` / `boehm_full_opt` | 完整回收，可选优化 |
| `-gc boehm_incr` / `boehm_incr_opt` | 增量/分代，可选优化 |
| `-gc boehm_leak` | 泄漏检测模式，用于调试 |
| `-gc none` | 完全不使用垃圾回收器 |

在改动一行代码之前，按这个顺序比较你得到的数字：

```bash
v run bench.v
v -prod -o bench bench.v
./bench
```

## 保留一个断言

一个快速算出错误答案的基准测试毫无价值。每个
比较两种实现的示例都以 `assert` 结尾：

```v
import strings

fn main() {
	mut slow := ''
	mut fast := strings.new_builder(64)
	for i in 0 .. 100 {
		slow += '${i},'
		fast.write_string('${i},')
	}
	assert slow == fast.str()
	println('both produce ${slow.len} chars')
}
```
```output
both produce 290 chars
```
