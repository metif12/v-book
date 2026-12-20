# 泛型与编译期

写一次类型，或者让编译器为你展开。参见[泛型](ch10-generics.md)和[高级特性](ch12-advanced-features.md)。

## 泛型函数

```v
fn first[T](items []T) T {
	return items[0]
}

fn main() {
	println(first([1, 2, 3]))
	println(first(['a', 'b']))
}
```
```output
1
a
```

## 泛型结构体

```v
struct Box[T] {
	value T
}

fn (b Box[T]) get() T {
	return b.value
}

fn main() {
	b := Box[int]{ value: 42 }
	println(b.get())
}
```
```output
42
```

## 编译期的字段循环

`$for field in T.fields` 会为每个字段展开一次循环体，而 `value := u.$(field.name)` 读取一个名字只在编译期才知道的字段：

```v
struct User {
	name  string
	admin bool
}

fn describe(u User) {
	$for field in User.fields {
		value := u.$(field.name)
		println('${field.name} = ${value}')
	}
}

fn main() {
	describe(User{ name: 'Ada', admin: true })
}
```
```output
name = Ada
admin = true
```

## 编译期条件

`$if` 保留一个分支，并在生成 C 之前移除另一个分支：

```v
fn main() {
	$if debug {
		println('debug build')
	} $else {
		println('release build')
	}
}
```
```output
release build
```

## 下一步

[第 11 章：函数式特性](ch11-functional-features.md)。
