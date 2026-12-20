# Generics ve Comptime

Tipi bir kez yazın ya da derleyicinin onu sizin için açmasına izin verin. [Generics](ch10-generics.md) ve [Gelişmiş Özellikler](ch12-advanced-features.md) sayfalarına bakın.

## Generic bir fonksiyon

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

## Generic bir struct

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

## Alanlar üzerinde derleme zamanı döngüleri

`$for field in T.fields` gövdeyi her alan için bir kez açar ve `value := u.$(field.name)` adı yalnızca derleme zamanında bilinen bir alanı okur:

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

## Derleme zamanı koşulları

`$if` bir dalı tutar ve diğerini C üretilmeden önce kaldırır:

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

## Sonraki

[Bölüm 11: Fonksiyonel Özellikler](ch11-functional-features.md).
