# المتغيرات والأنواع

`:=` يُعلن، و`mut` يسمح بالتغيير، ويُستنتج النوع. والشرح النثري في
[المتغيرات والتغيير](ch03-01-variables.md) و[أنواع البيانات](ch03-02-data-types.md).

## الإعلان والتغيير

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

الإسناد إلى متغير لم يُعلن بـ `mut` خطأ تصريف، لا خطأ وقت تشغيل.

## الأنواع تُستنتج، ويمكن السؤال عنها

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

## التحويلات صريحة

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

## الثوابت

```v
const max_retries = 3

fn main() {
	println(max_retries)
}
```
```output
3
```

## أعداد صحيحة بعرض ثابت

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

## التالي

[التحكم في التدفق](ch03-07-by-example-flow-of-control.md).
