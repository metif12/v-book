# متغیرات اور اقسام

`:=` اعلان کرتا ہے، `mut` تبدیلی کی اجازت دیتا ہے، اور قسم خود اخذ ہو جاتی ہے۔ نثر
[متغیرات اور تبدیلی پذیری](ch03-01-variables.md) اور [ڈیٹا کی اقسام](ch03-02-data-types.md) میں ہے۔

## اعلان اور تبدیلی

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

ایسے متغیر کو قدر دینا جو `mut` کے ساتھ اعلان نہیں ہوا، کمپائل خرابی ہے، رن ٹائم خرابی نہیں۔

## اقسام خود اخذ ہوتی ہیں، اور مانگی بھی جا سکتی ہیں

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

## تبدیلیاں واضح ہوتی ہیں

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

## مستقل

```v
const max_retries = 3

fn main() {
	println(max_retries)
}
```
```output
3
```

## مقررہ چوڑائی کے انٹیجرز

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

## اگلا

[کنٹرول فلو](ch03-07-by-example-flow-of-control.md)۔
