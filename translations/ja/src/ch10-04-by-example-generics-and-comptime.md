# ジェネリクスとコンパイル時

型を1回書くか、コンパイラにあなたの代わりに展開させるか。詳細は[ジェネリクス](ch10-generics.md)と[高度な機能](ch12-advanced-features.md)を参照してください。

## ジェネリック関数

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

## ジェネリックstruct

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

## フィールドに対するコンパイル時のループ

`$for field in T.fields`はフィールドごとに本体を1回展開し、`value := u.$(field.name)`は名前がコンパイル時にしか分からないフィールドを読みます：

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

## コンパイル時の条件

`$if`は一方の分岐を残し、もう一方をCが生成される前に取り除きます：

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

## 次へ

[第11章：関数型機能](ch11-functional-features.md)。
