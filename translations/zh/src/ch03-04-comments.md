# 注释

代码向写它的人解释一次。注释则是在以后，向冷不丁读到它的人再解释一次。V 的注释语法极简，下面的约定是标准库遵循的约定。

## 行注释

`//` 开始一段延续到行尾的注释：

```v
fn main() {
	// The discount applies to orders over the threshold.
	threshold := 100
	order := 120
	if order > threshold {
		println('Discount applies')
	}
}
```
```output
Discount applies
```

V 没有块注释。一段会写四行的注释，是在暗示代码需要改名，或者解释应该放进 README。

## 文档注释

直接放在声明上方的 `//` 注释就是它的文档。`v doc` 和 `v missdoc` 会读取它，编辑器悬停时显示的也是它：

```v
// norm returns the Euclidean length of a point.
fn norm(x f64, y f64) f64 {
	return (x * x + y * y) ** 0.5
}

fn main() {
	println(norm(3, 4))
	assert norm(3, 4) == 5.0
}
```
```output
5.0
```

文档注释以它所记录的事物的名字开头，使用第三人称现在时：“returns”，而不是“Return”。它们描述调用者得到什么，而不是函数内部如何工作。

一个模块有一条文档注释，位于文件顶部、`module` 行之后：

```v
// Package shapes is this chapter's example, and it computes areas.
module main

// area returns the area of a circle of radius r.
fn area(r f64) f64 {
	return 3.14159 * r * r
}

fn main() {
	println('${area(2):.2f}')
}
```
```output
12.57
```

模块注释位于 `module` 行和第一个声明之间，描述整个模块，而不是某个函数。

> **注意**
> 在 `module main` 的文件中，`fn main` 上方的文档注释就是程序自身的描述，所以保持一句话即可。

## 标记未完成的工作

`TODO` 或 `FIXME` 注释是留给下一位读者的便条，编辑器会给它们加下划线：

```v
fn main() {
	// TODO: move this constant into the config module.
	limit := 50
	// FIXME: overflow for very large batches.
	mut total := 0
	for i in 1 .. limit {
		total += i
	}
	println(total)
}
```
```output
1225
```

把它们放在所描述的那一行旁边，并写明原因——“TODO: support negative widths (#42)”是一个任务，而“TODO”只是一种装饰。

## 值得存在的注释

有用的注释说明为什么，因为代码已经说明了是什么：

```v
fn main() {
	// A retry delay that grows with the attempt keeps the service from
	// hammering a dependency that is already struggling.
	for attempt in 1 .. 5 {
		delay_ms := 100 * (1 << (attempt - 1))
		println('attempt ${attempt} waits ${delay_ms} ms')
	}
}
```
```output
attempt 1 waits 100 ms
attempt 2 waits 200 ms
attempt 3 waits 400 ms
attempt 4 waits 800 ms
```

下一位读者能看出延迟在翻倍。但他们看不出这是刻意的。

## 练习

1. 找一条只是复述代码的注释（`i++ // increment i`）并删掉它。重复，直到没有任何注释只是在复述代码。
2. 为你之前写过的函数写一条文档注释，采用 `v doc` 期望的风格。
3. 对你拥有的某个模块运行 `v doc`，检查每个导出的声明都有注释。
