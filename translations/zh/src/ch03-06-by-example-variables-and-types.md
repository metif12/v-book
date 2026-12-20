# 变量与类型

`:=` 声明变量，`mut` 允许修改，类型会被推断。文字讲解见[变量与可变性](ch03-01-variables.md)和[数据类型](ch03-02-data-types.md)。

## 声明与修改

```v
fn main() {
	language := 'V'
	mut year := 2019
	year = 2026
	println('${language} ${year}')
}
```
```output
V 2026
```

给未声明为 `mut` 的变量赋值是编译错误，而不是运行时错误。

## 类型会被推断，也可以显式询问

```v
fn main() {
	n := 42
	pi := 3.14
	ok := true
	letter := `V`
	println(typeof(n))
	println(typeof(pi))
	println(typeof(ok))
	println(typeof(letter))
}
```
```output
int
f64
bool
rune
```

## 转换是显式的

```v
fn main() {
	n := 42
	wide := i64(n)
	small := u8(n)
	as_float := f64(n)
	println(wide)
	println(small)
	println(as_float)
}
```
```output
42
42
42.0
```

## 常量

```v
const max_retries = 3

fn main() {
	println(max_retries)
}
```
```output
3
```

## 定宽整数

```v
fn main() {
	a := i8(127)
	b := u16(65535)
	c := i64(9_000_000_000)
	println('${a} ${b} ${c}')
}
```
```output
127 65535 9000000000
```

## 下一步

[控制流](ch03-07-by-example-flow-of-control.md)。
