# Types and Exhaustiveness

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
