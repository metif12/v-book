# 第 24 章：形式化验证与 V

## 什么是形式化验证

测试表明某个性质在你尝试过的情形中成立。形式化
验证则通过对程序作为数学对象进行推理，表明它对**每一次**执行都成立。
通常的要素是：一份规格说明（前置条件、后置条件、不变量）、一个
程序语义的模型，以及一个证明规格成立的工具——类型
检查器、模型检查器、SMT 求解器或证明助手。

## V 处于什么位置

V **没有形式化验证器**：没有 `requires`/`ensures` 契约，没有循环
不变量，没有 SMT 集成，没有证明助手。它拥有的是在编译期
消除整类 bug 的一组检查——无需写证明就能得到的轻量级
验证：

| 保证 | 机制 |
|---|---|
| 每个值都有类型 | 静态类型，无隐式转换 |
| 不会解引用 null | `?T` 可选值 |
| 失败被处理 | `!T` 结果 |
| 封闭集合被处理 | 和类型与穷尽的 `match` |
| 移动后不再使用（可选） | `-ownership` |
| 类型特定代码有效 | 配合 `$compile_error` 的 `$if` |
| 边界处的不变量 | `assert` 与测试 |

## 穷尽性

枚举加 `match` 让遗漏的情形成为编译错误：

```v
enum Color {
	red
	green
	blue
}

fn label(c Color) string {
	return match c {
		.red { 'red' }
		.green { 'green' }
		.blue { 'blue' }
	}
}

fn main() {
	println(label(.red))
}
```
```output
red
```

添加第四个变体，这个函数就不再编译，直到每个 `match`
都处理它。这是构造性证明：编译器拒绝不完整的程序。

## 用 Option 代替 null

类型系统强迫处理缺失的情形：

```v
fn find(items []int, target int) ?int {
	for i, item in items {
		if item == target {
			return i
		}
	}
	return none
}

fn main() {
	idx := find([10, 20, 30], 20) or { -1 }
	println(idx)
	missing := find([10, 20, 30], 99) or { -1 }
	println(missing)
}
```
```output
1
-1
```

你无法在不决定 `none` 意味着什么的情况下使用这个值。

## 编译期守卫

`$if` 在编译时运行，`$compile_error` 把被违反的条件
变成构建失败——这是泛型代码上一种简单的契约形式：

```v
fn describe[T]() string {
	$if T is int {
		return 'integer'
	} $else $if T is string {
		return 'string'
	} $else {
		$compile_error('describe supports only int and string')
		return ''
	}
}

fn main() {
	println(describe[int]())
	println(describe[string]())
}
```
```output
integer
string
```

## 用 assert 表达不变量

`assert` 声明一个在书写处必须成立的不变量。它在运行时被检查
（并在 `-prod` 构建中被移除），所以它记录并抓住边界处的 bug
——它并不证明不变量。

```v
fn average(xs []int) int {
	assert xs.len > 0
	mut total := 0
	for x in xs {
		total += x
	}
	return total / xs.len
}

fn main() {
	println(average([2, 4, 6]))
}
```
```output
4
```

## 所有权检查

`v -ownership` 是一种可选加入的静态分析，拒绝在值被移动后
继续使用它——在编译期抓住 use-after-free：

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

关于各模式，见[垃圾回收](ch04-02-garbage-collection.md)。

## 为验证而设计

- **让非法状态无法表示。** 优先使用和类型，而不是充满可能互相矛盾的
  标志的结构体。
- **在边界验证，然后信任类型。** 把输入一次性解析成不会出错的
  类型。
- **断言你所相信的东西。** 从不触发的 `assert` 是文档；
  触发的那个是早早发现的 bug。
- **测试性质，而不只是示例。** “对每个列表，排序两次等于
  排序一次”比一个样本能抓住更多问题。
- **打开你拥有的检查器**（`-ownership`，并发测试用 `-race`）。

## V 今天无法证明什么

- 函数契约和循环不变量。
- 整数溢出的不存在——算术会静默回绕。
- 数据竞争的自由——`-race` 在运行时检测竞态，并不证明
  它们不存在。
- 终止性。

## 参考

| 你想要 | V 提供 |
|---|---|
| 对枚举所有值成立的性质 | 穷尽的 `match` |
| 没有 null 崩溃 | `?T` |
| 被处理的错误 | `!T` |
| 编译期前置条件 | `$if` + `$compile_error` |
| 运行时的不变量 | `assert` |
| 静态检查的移动 | `-ownership` |
| 测试时发现的竞态 | `-race` |

## 练习

1. 对三个形状的枚举写一个 `match`，再添加第四个变体——阅读编译器错误。
2. 写一个泛型函数，其 `$else` 分支调用 `$compile_error`，并尝试用 `bool` 实例化它。
3. 给一个计算最大值的函数添加 `assert`，并解释什么输入会破坏它。

## 下一步

[附录 A：关键字](appendix-a-keywords.md)
