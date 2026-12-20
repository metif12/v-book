# ভেরিয়েবল এবং টাইপ

`:=` ডিক্লেয়ার করে, `mut` বদলানোর অনুমতি দেয়, আর টাইপ অনুমান করা হয়। গদ্যের জন্য [ভেরিয়েবল এবং মিউটেবিলিটি](ch03-01-variables.md) আর [ডেটা টাইপ](ch03-02-data-types.md) দেখুন।

## ডিক্লেয়ার এবং মিউটেট করা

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

`mut` দিয়ে ডিক্লেয়ার না করা ভেরিয়েবলে অ্যাসাইন করা কম্পাইল এরর, রানটাইম এরর নয়।

## টাইপ অনুমান করা হয়, আর চাইলে জিজ্ঞাসাও করা যায়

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

## কনভার্সন স্পষ্ট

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

## কনস্ট্যান্ট

```v
const max_retries = 3

fn main() {
	println(max_retries)
}
```
```output
3
```

## নির্দিষ্ট প্রস্থের ইন্টিজার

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

## পরবর্তী

[কন্ট্রোল ফ্লো](ch03-07-by-example-flow-of-control.md)।
