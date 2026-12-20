# ژنریک‌ها و comptime

نوع را یک بار بنویسید، یا بگذارید کامپایلر آن را برایتان باز کند. [ژنریک‌ها](ch10-generics.md) و [ویژگی‌های پیشرفته](ch12-advanced-features.md) را ببینید.

## یک تابع ژنریک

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

## یک struct ژنریک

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

## حلقه‌های زمان کامپایل روی فیلدها

`$for field in T.fields` بدنه را یک بار برای هر فیلد باز می‌کند، و `value := u.$(field.name)` فیلدی را می‌خواند که نامش فقط در زمان کامپایل معلوم است:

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

## شرط‌های زمان کامپایل

`$if` یک شاخه را نگه می‌دارد و دیگری را پیش از تولید C حذف می‌کند:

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

## بعدی

[فصل ۱۱: ویژگی‌های تابعی](ch11-functional-features.md).
