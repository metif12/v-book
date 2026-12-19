# Guards and Invariants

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
