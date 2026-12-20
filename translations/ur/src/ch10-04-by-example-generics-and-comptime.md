# جنرکس اور کمپ ٹائم

قسم ایک بار لکھیں، یا کمپائلر سے اسے اپنے لیے کھولنے دیں۔
[جنرکس](ch10-generics.md) اور [جدید خصوصیات](ch12-advanced-features.md) دیکھیں۔

## جنرک فنکشن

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

## جنرک struct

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

## فیلڈز پر کمپائل ٹائم لوپس

`$for field in T.fields` جسم کو ہر فیلڈ کے لیے ایک بار کھولتا ہے، اور
`value := u.$(field.name)` ایسی فیلڈ پڑھتا ہے جس کا نام صرف کمپائل
ٹائم پر معلوم ہوتا ہے:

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

## کمپائل ٹائم شرائط

`$if` ایک برانچ رکھتا ہے اور دوسری کو C بننے سے پہلے ہٹا دیتا ہے:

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

## اگلا

[باب ۱۱: فنکشنل خصوصیات](ch11-functional-features.md)۔
