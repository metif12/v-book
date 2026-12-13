# 性能与基准测试

优化你测量过的东西，并在测量说可以停下时停下。本章展示如何测量
V 程序、这些数字通常指向什么，以及哪些改动几乎总是值得做。

贯穿全章有两条规则。第一，更快的程序必须仍然算出相同的
答案——这里的每个基准测试都保留自己的断言。第二，单次运行的
数字只是噪声：耗时随机器、构建和天气变化，所以
本书从不向你承诺具体的加速比，只给你找到自己那个的方法。

## 基础

### 一个微基准测试

一个秒表、一个循环，以及足够多的迭代次数，让计时器的噪声消失：

```v no_run
import time

fn sum_slice(s []int) int {
	mut total := 0
	for v in s {
		total += v
	}
	return total
}

fn bench(iters int) (i64, int) {
	data := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	mut sw := time.new_stopwatch()
	mut last := 0
	for _ in 0 .. iters {
		last = sum_slice(data)
	}
	elapsed := sw.elapsed().nanoseconds()
	return elapsed, last
}

fn main() {
	iters := 200000
	elapsed_ns, last := bench(iters)
	println('${iters} iterations in ${elapsed_ns} ns')
	println('${f64(elapsed_ns) / 200000.0:.1f} ns per call, result ${last}')
}
```

`time.new_stopwatch()` 启动一个时钟，`sw.elapsed()` 返回带
`nanoseconds()`、`microseconds()` 和 `milliseconds()` 访问器的
`time.Duration`。该块是 `v no_run`，因为它的输出是计时数据——
请自己运行它，多运行几次。

多次运行并取最好的数字而不是平均值：噪声只会增加
时间，所以最小值最接近真相。

### 构建比代码更重要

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

### 保留一个断言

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

## 深入

### 时间通常花在哪里

四件事解释了 V 程序中大多数慢路径：

1. **循环中的分配。** 每个 `s += 'x'`、循环中的每个数组字面量，
   以及编译器标记出的字符串插值都会分配。
2. **误传的副本。** 不带 `&` 传入的大结构体
   在每次调用时都被复制。
3. **本可查找却做成了线性搜索。** 映射键是哈希
   查找；切片扫描是 `O(n)`。
4. **每次使用都重建集合。** 同一个切片排序两次，
   同一个文件解析两次。

### 字符串：`+=` 与 `strings.Builder`

`slow += part` 在每次迭代时可能分配新缓冲区并复制旧内容。
`strings.Builder` 则增长单个缓冲区：

```v no_run
import strings
import time

fn main() {
	sw := time.new_stopwatch()
	mut slow := ''
	for i in 0 .. 20000 {
		slow += '${i},'
	}
	slow_time := sw.elapsed().nanoseconds()

	sw2 := time.new_stopwatch()
	mut b := strings.new_builder(64)
	for i in 0 .. 20000 {
		b.write_string('${i},')
	}
	fast := b.str()
	fast_time := sw2.elapsed().nanoseconds()

	println('+=      ${slow_time} ns')
	println('builder ${fast_time} ns')
	assert fast.len == slow.len
}
```

`strings.new_builder(cap)` 接受起始容量，`write_string` 追加，
`str()` 返回完成的字符串。同样的形状也适用于数组。

### 切片与容量

数组在容量耗尽时通过重新分配和复制来增长。
预先预留把许多小的重新分配变成一次：

```v
fn main() {
	mut arr := []int{cap: 4}
	println('${arr.len} ${arr.cap}')
	for i in 0 .. 4 {
		arr << i
	}
	println('${arr.len} ${arr.cap}')
	arr << 4
	println('${arr.len} ${arr.cap}')
}
```
```output
0 4
4 4
5 8
```

`len` 是已存储的元素数；`cap` 是缓冲区必须增长之前能容纳的数量。
`[]T{cap: n}` 预留而不改变 `len`。在最终大小已知时使用它——
构建一万条记录的列表应当预留一万。

### 用引用代替副本

几十字节的结构体复制起来很便宜；持有数组、
映射或长字符串的结构体则不便宜。传递引用让调用保持廉价，
同时不放弃不可变性：

```v
struct Report {
mut:
	lines []string
}

fn (mut r Report) add(line string) {
	r.lines << line
}

fn describe(r &Report) string {
	return '${r.lines.len} lines'
}

fn main() {
	mut r := Report{}
	for i in 0 .. 3 {
		r.add('line ${i}')
	}
	println(describe(&r))
	assert r.lines.len == 3
}
```
```output
3 lines
```

`&Report` 是只读的：被调用者不能修改调用者的值，所以副本
消失了，也没有可变性风险。`mut` 接收者是另一半——它也按引用
传递，这就是 `add` 每次调用时不复制切片的原因。

### 算法优先

集合很大时，映射查找取代线性扫描：

```v
fn find_linear(haystack []int, needle int) bool {
	for v in haystack {
		if v == needle {
			return true
		}
	}
	return false
}

fn find_map(haystack []int, needle int) bool {
	mut set := map[int]bool{}
	for v in haystack {
		set[v] = true
	}
	return needle in set
}

fn main() {
	data := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	println(find_linear(data, 8))
	println(find_map(data, 8))
	println(find_linear(data, 99))
	println(find_map(data, 99))
}
```
```output
true
true
false
false
```

映射版本付出一次构建映射的代价，之后以常数时间回答；
线性版本每次查询都要付费。一次查找时扫描胜出，多次
查找时映射胜出——这正是应当由测量而非直觉
决定的决策。

### 让编译器帮忙

`-warn-about-allocs` 警告源码中没有显示出来的分配：
数组初始化、字符串插值、字符串拼接、转换为
接口，以及因地址逃逸而被移到堆上的局部变量：

```bash
v -warn-about-allocs main.v
```

在发布前读一遍列表；每条警告都指出一行和一个种类
（`allocation (array initialization)`、`allocation (string interpolation)`），
其中许多是无害的。重点是看到循环内部的那些。

`-profile file.txt` 在程序运行后写出逐函数的性能报告。每
行有调用次数、总时间、每次调用的平均值和函数
名，按名字排序：

```bash
v -profile profile.txt main.v
```

按总时间而不是平均值来读：总时间消耗最多的函数
才值得投入。分析器不是线程安全的，所以对并发程序的
报告要持怀疑态度。`-profile -` 写到 stdout，
`-profile-fns a,b` 把报告限制到选定的函数及其被调用者。

### 有帮助的属性——但要小心

两个属性值得了解：

```v
@[inline]
fn add(a int, b int) int {
	return a + b
}

@[direct_array_access]
fn third(arr []int) int {
	return arr[2]
}
```

`@[inline]` 请求编译器内联一个小函数。
`@[direct_array_access]` 关闭该函数内的边界检查，这就是
为什么它只应包含可证明不会越界的代码。编译器的
`-no-bounds-checking` 标志在全局做同样的事，帮助文本指出
边界检查的性能影响通常低于 3%——所以这是分析之后的
最后手段，而不是第一步。

### 诚实地做基准测试

- 先预热，再测量：最初的几次迭代在为缓存和惰性初始化付费。
- 固定输入；在运行之间改变数据的基准测试测量的是数据。
- 计时工作，而不是准备工作：在构建输入之后再启动秒表。
- 比较相同的构建模式和相同的机器。
- 在计时的程序中保留断言。
- 如果一项改动在噪声之外看不到，那它就没有发生。

## 常见错误

| 错误 | 会发生什么 | 修复方法 |
|---|---|---|
| 给调试构建计时 | 数字描述的是错误的二进制文件 | 比较 `-prod` 构建 |
| 一次运行，一个数字 | 噪声决定了“赢家” | 多运行几次，取最好的 |
| 把准备工作算进计时区域 | 解析的开销压倒了被测代码 | 准备之后再启动秒表 |
| 没有断言的基准测试 | 快，但答案是错的 | 对结果 `assert` |
| 把 `arr.len` 当作容量 | 意外的重新分配 | 用 `[]T{cap: n}` 预留 |
| 分析之前就优化 | 把时间花在冷代码上 | 先 `-profile`，再处理排名靠前的 |
| 用 TinyCC 执行 `-prod` | `tcc is not allowed with -prod` | 使用 gcc 或 clang |
| 对不安全的代码用 `@[direct_array_access]` | 越界访问不再被抓住 | 自己验证索引 |

## 参考

| 条目 | 含义 |
|---|---|
| `time.new_stopwatch()` | 启动计时器 |
| `sw.elapsed()` | 一个 `time.Duration` |
| `d.nanoseconds()` / `milliseconds()` | 时长访问器 |
| `strings.new_builder(cap)` | 可增长的字符串缓冲区 |
| `b.write_string(s)` / `b.str()` | 追加 / 完成 |
| `[]T{cap: n}` | 预留容量的数组 |
| `-prod` | 发布构建 |
| `-gc none` | 无垃圾回收器 |
| `-profile file.txt` | 逐函数性能报告 |
| `-profile-fns a,b` | 把分析限制到函数 |
| `-warn-about-allocs` | 在代码分配处警告 |
| `-no-bounds-checking` | 全局禁用边界检查 |
| `@[inline]` | 建议内联 |
| `@[direct_array_access]` | 该函数内不做边界检查 |

## 练习

1. 对一个线性切片搜索做基准测试，再用映射做同样的工作，
   比较——在多大的输入规模下映射胜出？
2. 用 `strings.Builder` 重写一个 `s += part` 循环，并用 `assert` 确认结果
   完全相同。
3. 对你自己的一个程序运行 `v -profile out.txt`，说出总时间最高的三个
   函数。
