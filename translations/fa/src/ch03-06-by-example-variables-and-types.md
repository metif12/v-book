# متغیرها و انواع

`:=` اعلام می‌کند، `mut` اجازه تغییر می‌دهد، و نوع استنتاج می‌شود. متن توضیحی در [متغیرها و تغییرپذیری](ch03-01-variables.md) و [انواع داده](ch03-02-data-types.md) است.

## اعلام و تغییر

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

انتساب به متغیری که با `mut` اعلام نشده باشد یک خطای کامپایل است، نه خطای زمان اجرا.

## انواع استنتاج می‌شوند، و می‌توان آن‌ها را پرسید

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

## تبدیل‌ها صریح‌اند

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

## ثابت‌ها

```v
const max_retries = 3

fn main() {
	println(max_retries)
}
```
```output
3
```

## اعداد صحیح با عرض ثابت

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

## بعدی

[کنترل جریان](ch03-07-by-example-flow-of-control.md).
